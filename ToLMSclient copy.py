import logging
import time
from datetime import datetime, timedelta
from typing import Any, Dict, List, Optional
from zoneinfo import ZoneInfo

import requests
from exceedlms_api import BASE_URL, ExceedLMSClient
from simple_salesforce import Salesforce

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger(__name__)

SF_GROUP_QUERY = """
    SELECT Id, Unit_ID__c, Name, Division_Class__c, Division_Type__c
    FROM Account
    WHERE RecordType.Name = 'Group'
    AND Unit_ID__c != null
"""

SUMMARY_DELIM = "||"

_SCHEDULE_HOURS = (0, 6, 12, 18)
_TZ_EASTERN = ZoneInfo("America/New_York")


def _seconds_until_next_run() -> float:
    now = datetime.now(_TZ_EASTERN)
    for h in _SCHEDULE_HOURS:
        candidate = now.replace(hour=h, minute=0, second=0, microsecond=0)
        if candidate > now:
            return (candidate - now).total_seconds()
    tomorrow = (now + timedelta(days=1)).replace(hour=0, minute=0, second=0, microsecond=0)
    return (tomorrow - now).total_seconds()


# OAuth App UID for the staging Intellum instance
STAGING_API_UID = "8a99a0ac115a65cf56513ca4e0b5ce8248f52317fcc61a6c68e2929768a71f2a"
STAGING_BASE_URL = "https://www-wgistudio-org.exceedlms-staging.com"
STAGING_SCOPES = "admin_read admin_write user_tokens ai_agent"


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _extract_records(resp: Dict[str, Any]) -> List[Any]:
    for key, val in resp.items():
        if isinstance(val, list) and key != "notices":
            return val
    return []


def _request_with_retry(fn, *args, max_retries: int = 5, **kwargs):
    """Call fn(*args, **kwargs), retrying on 429 with exponential backoff."""
    delay = 10
    for attempt in range(max_retries):
        try:
            return fn(*args, **kwargs)
        except requests.HTTPError as exc:
            if exc.response is not None and exc.response.status_code == 429:
                wait = int(exc.response.headers.get("Retry-After", delay))
                log.warning(f"Rate limited — retrying in {wait}s (attempt {attempt + 1}/{max_retries})")
                time.sleep(wait)
                delay *= 2
            else:
                raise
    raise RuntimeError("Max retries exceeded on 429")


def _fetch_all_groups(client: ExceedLMSClient) -> List[Dict]:
    records, page_token = [], None
    t0 = time.time()
    while True:
        resp = _request_with_retry(client.list_groups, pagination="cursor", page_token=page_token, records_per_page=50)
        page = _extract_records(resp)
        prev = len(records)
        records.extend(page)
        if prev // 500 < len(records) // 500:
            log.info(f"  ...{len(records)} groups fetched ({time.time() - t0:.0f}s elapsed)")
        page_token = resp.get("pagination", {}).get("next_page_token")
        if not page_token or not page:
            break
    return records


def _parse_unit_id(summary: Optional[str]) -> Optional[str]:
    """Return the Unit_ID__c stored as the first segment of the summary field."""
    if not summary:
        return None
    first = summary.split(SUMMARY_DELIM)[0].strip()
    return first or None


def _build_payload(sf_rec: Dict) -> Dict:
    name_code = (sf_rec['Name'] or '').strip()
    summary = SUMMARY_DELIM.join([
        sf_rec.get("Unit_ID__c") or "",
        sf_rec.get("Division_Class__c") or "",
        sf_rec.get("Division_Type__c") or "",
        sf_rec.get("Id") or "",
    ])
    return {"group": {"name": name_code, "code": name_code, "summary": summary}}


# ---------------------------------------------------------------------------
# Client
# ---------------------------------------------------------------------------

class Client(ExceedLMSClient):

    def __init__(self, sf: Salesforce, *args, **kwargs) -> None:
        super().__init__(*args, **kwargs)
        self.sf = sf

    @classmethod
    def from_jwt_auth(
        cls,
        sf: Salesforce,
        api_uid: str,
        private_key: str,           # PEM string or path to .pem file
        base_url: str = BASE_URL,
        scopes: str = f"admin_read admin_write",
    ) -> "Client":
        """
        Production constructor — authenticates via JWT Bearer OAuth2 flow.
        Token is fetched automatically on first use and refreshed before expiry.
        private_key can be a PEM string or a file path ending in .pem / .key.
        """
        if private_key.strip().endswith((".pem", ".key")) or not private_key.strip().startswith("-----"):
            with open(private_key, "r") as fh:
                private_key = fh.read()
        instance = cls(sf=sf, api_uid=api_uid, private_key=private_key, base_url=base_url, scopes=scopes)
        instance.authenticate()
        return instance

    @classmethod
    def from_test_token(cls, test_token: str, sf: Salesforce = None, base_url: str = BASE_URL) -> "Client":
        """Dev/testing only — bypasses JWT auth with a manually created token."""
        instance = super().from_test_token(test_token, base_url=base_url)
        instance.sf = sf
        return instance

    # ------------------------------------------------------------------
    # Sync
    # ------------------------------------------------------------------

    def sync_groups_from_salesforce(self, dry_run: bool = False) -> None:
        prefix = "[DRY RUN] " if dry_run else ""
        t0 = time.time()
        log.info(f"{prefix}=== Salesforce → Intellum group sync started ===")

        t1 = time.time()
        sf_records = self.sf.query_all(SF_GROUP_QUERY).get("records", [])
        log.info(f"{prefix}SF: {len(sf_records)} Group accounts queried ({time.time() - t1:.1f}s)")

        t2 = time.time()
        intellum_groups = _fetch_all_groups(self)
        by_unit_id = {
            uid: g
            for g in intellum_groups
            if (uid := _parse_unit_id(g.get("summary")))
        }
        by_code = {g["code"]: g for g in intellum_groups if g.get("code")}
        log.info(
            f"{prefix}Intellum: {len(intellum_groups)} total groups "
            f"({len(by_unit_id)} with Unit_ID, {len(by_code)} with code) — {time.time() - t2:.1f}s"
        )

        created = updated = skipped = 0

        for rec in sf_records:
            unit_id = rec.get("Unit_ID__c")
            if not unit_id:
                skipped += 1
                log.warning(f"{prefix}SF Account {rec.get('Id')} '{rec.get('Name')}' has no Unit_ID__c — skipping")
                continue

            payload = _build_payload(rec)
            name_code = payload["group"]["name"]

            if unit_id in by_unit_id:
                match = by_unit_id[unit_id]
                match_reason = "Unit_ID"
            elif name_code in by_code:
                match = by_code[name_code]
                match_reason = "code"
            else:
                match = None

            if match:
                group_id = match["id"]
                log.info(
                    f"{prefix}UPDATE Intellum group {group_id} (Unit_ID={unit_id}, matched by {match_reason}) — "
                    f"name: '{name_code}' | summary: '{payload['group']['summary']}'"
                )
                if not dry_run:
                    try:
                        _request_with_retry(self.update_group, str(group_id), payload)
                        log.info(f"  ✓ group {group_id} updated successfully")
                    except requests.HTTPError as exc:
                        log.error(f"  Update failed — group {group_id} (Unit_ID={unit_id}): {exc.response.status_code} {exc.response.text[:200]}")
                        continue
                updated += 1
            else:
                log.info(
                    f"{prefix}CREATE Intellum group (Unit_ID={unit_id}) — "
                    f"name: '{name_code}' | summary: '{payload['group']['summary']}'"
                )
                if not dry_run:
                    try:
                        result = _request_with_retry(self.create_group, payload)
                        new_id = result.get("group", {}).get("id") or result.get("id", "?")
                        log.info(f"  ✓ group created with Intellum id {new_id}")
                    except requests.HTTPError as exc:
                        log.error(f"  Create failed — Unit_ID={unit_id}: {exc.response.status_code} {exc.response.text[:200]}")
                        continue
                created += 1

        log.info(
            f"{prefix}=== Group sync done in {time.time() - t0:.1f}s — "
            f"created: {created}, updated: {updated}, skipped (no Unit_ID): {skipped} ==="
        )

    def run_sync_loop(self, dry_run: bool = False) -> None:
        """Run sync immediately at startup, then at 6 AM / Noon / 6 PM / Midnight Eastern."""
        while True:
            t0 = time.time()
            try:
                self.sync_groups_from_salesforce(dry_run=dry_run)
            except Exception as exc:
                log.error(f"Sync cycle error: {exc}", exc_info=True)
            elapsed = time.time() - t0
            log.info(f"Sync cycle completed in {elapsed:.0f}s ({elapsed / 60:.1f}m)")
            wait = _seconds_until_next_run()
            next_run = datetime.now(_TZ_EASTERN) + timedelta(seconds=wait)
            log.info(f"Next sync at {next_run.strftime('%Y-%m-%d %H:%M %Z')}")
            time.sleep(wait)


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

def connect_salesforce(
    username: str,
    password: str,
    security_token: str,
    domain: str = "login",
) -> Salesforce:
    return Salesforce(
        username=username,
        password=password,
        security_token=security_token,
        domain=domain,
    )


if __name__ == "__main__":
    import argparse, os

    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true", help="Log planned changes without writing to Intellum")
    parser.add_argument("--test-token", help="Use a manual test token instead of JWT auth (dev only)")
    args = parser.parse_args()

    sf = connect_salesforce(
        username=os.environ["SF_USERNAME"],
        password=os.environ["SF_PASSWORD"],
        security_token=os.environ["SF_SECURITY_TOKEN"],
        domain=os.environ.get("SF_DOMAIN", "login"),
    )

    if args.test_token:
        client = Client.from_test_token(args.test_token, sf=sf, base_url=STAGING_BASE_URL)
    else:
        client = Client.from_jwt_auth(
            sf=sf,
            api_uid=os.environ.get("INTELLUM_API_UID", STAGING_API_UID),
            private_key=os.environ["INTELLUM_PRIVATE_KEY"],  # path to .pem or PEM string
            base_url=os.environ.get("INTELLUM_BASE_URL", STAGING_BASE_URL),
            scopes=os.environ.get("INTELLUM_SCOPES", STAGING_SCOPES),
        )

    client.run_sync_loop(dry_run=args.dry_run)
