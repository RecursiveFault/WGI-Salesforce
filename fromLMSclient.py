"""
This python file handles getting all data from ExceedLMS and updating related records in Salesforce.
It uses the delims in the summary field to find salesforce records:
    Position 0: Unit_ID__c
    Position 1: Division_Class__c
    Position 2: Division_Type__c
    Position 3: Salesforce Account Id

While Unit_ID is the true unique value, if the Salesforce "Id" is present in position 3 it can be
used as a fallback match. Any Intellum group missing a Salesforce Id in the summary is logged.

--- Group sync (sync_groups_to_salesforce) ---
Writes the following fields back to the SF Account (Record Type: Group):
    Intellum_Group_ID__c            — Intellum group id
    Intellum_Active_Member_Count__c — active_member_count
    Intellum_Created_On__c          — created_on
    Intellum_Updated_On__c          — updated_on

--- Staff Member sync (sync_staff_members_to_salesforce) ---
For each Intellum group, finds the matching SF Group_Season__c via Group_Unit_Id__c (formula field).
Users in the Intellum group are matched to SF Staff_Members__c records by email (Email__c).
  Create: Origin_from__c="Intellum Self-Identified", Status__c="sync", Email__c, Name, Group_Season__c
  Update: same fields (email is the match key)

Also syncs per-user learning data from the most recently updated Intellum enrollment:
    Learning_Status__c          — enrollment status
    Most_Recent_Completion__c   — enrollment completed_on
    Learning_Updated_On__c      — enrollment updated_on
"""

import logging
import time
from datetime import datetime, timedelta
from typing import Any, Dict, List, Optional, Tuple
from zoneinfo import ZoneInfo

import requests
from exceedlms_api import BASE_URL, ExceedLMSClient
from simple_salesforce import Salesforce

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger(__name__)

SUMMARY_DELIM = "||"

STAGING_API_UID  = "8a99a0ac115a65cf56513ca4e0b5ce8248f52317fcc61a6c68e2929768a71f2a"
STAGING_BASE_URL = "https://www-wgistudio-org.exceedlms-staging.com"
STAGING_SCOPES   = "admin_read admin_write user_tokens ai_agent"

SF_GROUP_ACCOUNT_QUERY = """
    SELECT Id, Unit_ID__c
    FROM Account
    WHERE RecordType.Name = 'Group'
"""

SF_GROUP_SEASON_QUERY = """
    SELECT Id, Group_Unit_Id__c
    FROM Group_Season__c
    WHERE Group_Unit_Id__c != null
"""

SF_STAFF_MEMBERS_QUERY = """
    SELECT Id, Email__c, Group_Season__c
    FROM Staff_Members__c
    WHERE Group_Season__c != null
"""


# ---------------------------------------------------------------------------
# Scheduler
# ---------------------------------------------------------------------------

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


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _extract_records(resp: Dict[str, Any]) -> List[Any]:
    for key, val in resp.items():
        if isinstance(val, list) and key != "notices":
            return val
    return []


def _request_with_retry(fn, *args, max_retries: int = 5, **kwargs):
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


def _fetch_all_pages(client: ExceedLMSClient, list_fn, label: str = "records", **kwargs) -> List[Dict]:
    records, page_token = [], None
    t0 = time.time()
    while True:
        resp = _request_with_retry(
            list_fn, pagination="cursor", page_token=page_token, records_per_page=50, **kwargs
        )
        page = _extract_records(resp)
        prev = len(records)
        records.extend(page)
        if prev // 500 < len(records) // 500:
            log.info(f"  ...{len(records)} {label} fetched ({time.time() - t0:.0f}s elapsed)")
        page_token = resp.get("pagination", {}).get("next_page_token")
        if not page_token or not page:
            break
    return records


def _parse_summary(summary: Optional[str]) -> Tuple[Optional[str], Optional[str]]:
    """Return (unit_id, sf_account_id) from the delimited summary field."""
    if not summary:
        return None, None
    parts = [p.strip() for p in summary.split(SUMMARY_DELIM)]
    unit_id = parts[0] if len(parts) > 0 and parts[0] else None
    sf_id   = parts[3] if len(parts) > 3 and parts[3] else None
    return unit_id, sf_id


def _sf_bulk(sf: Salesforce, object_name: str):
    """Access SF bulk API for custom objects with __c suffix safely."""
    return getattr(sf.bulk, object_name)


# ---------------------------------------------------------------------------
# Client
# ---------------------------------------------------------------------------

class FromLMSClient(ExceedLMSClient):

    def __init__(self, sf: Salesforce, *args, **kwargs) -> None:
        super().__init__(*args, **kwargs)
        self.sf = sf

    @classmethod
    def from_jwt_auth(
        cls,
        sf: Salesforce,
        api_uid: str,
        private_key: str,
        base_url: str = BASE_URL,
        scopes: str = "admin_read admin_write",
    ) -> "FromLMSClient":
        if not private_key.strip().startswith("-----"):
            with open(private_key, "r") as fh:
                private_key = fh.read()
        instance = cls(sf=sf, api_uid=api_uid, private_key=private_key, base_url=base_url, scopes=scopes)
        instance.authenticate()
        return instance

    @classmethod
    def from_test_token(cls, test_token: str, sf: Salesforce = None, base_url: str = BASE_URL) -> "FromLMSClient":
        instance = super().from_test_token(test_token, base_url=base_url)
        instance.sf = sf
        return instance

    # ------------------------------------------------------------------
    # Group sync: Intellum group fields → SF Account
    # ------------------------------------------------------------------

    def sync_groups_to_salesforce(self, dry_run: bool = False) -> None:
        prefix = "[DRY RUN] " if dry_run else ""
        t0 = time.time()
        log.info(f"{prefix}=== Intellum → Salesforce group sync started ===")

        t1 = time.time()
        sf_result     = self.sf.query_all(SF_GROUP_ACCOUNT_QUERY).get("records", [])
        sf_by_unit_id = {r["Unit_ID__c"]: r["Id"] for r in sf_result if r.get("Unit_ID__c")}
        sf_ids        = {r["Id"] for r in sf_result}
        log.info(f"{prefix}SF: {len(sf_result)} Group accounts queried ({time.time() - t1:.1f}s)")

        t2 = time.time()
        intellum_groups = _fetch_all_pages(self, self.list_groups, label="groups")
        log.info(f"{prefix}Intellum: {len(intellum_groups)} groups fetched ({time.time() - t2:.1f}s)")

        updates, no_id_logged, unmatched_sf_id = [], [], []

        for group in intellum_groups:
            unit_id, sf_id = _parse_summary(group.get("summary"))

            if unit_id and unit_id in sf_by_unit_id:
                target_sf_id, match_reason = sf_by_unit_id[unit_id], "Unit_ID__c"
            elif sf_id and sf_id in sf_ids:
                target_sf_id, match_reason = sf_id, "Salesforce Id"
            else:
                if not sf_id:
                    no_id_logged.append(group)
                else:
                    unmatched_sf_id.append((group, sf_id))
                continue

            updates.append({
                "Id":                               target_sf_id,
                "Intellum_Group_ID__c":             group.get("id"),
                "Intellum_Active_Member_Count__c":  group.get("active_member_count"),
                "Intellum_Created_On__c":           group.get("created_on"),
                "Intellum_Updated_On__c":           group.get("updated_on"),
            })
            log.info(
                f"{prefix}QUEUE UPDATE SF Account {target_sf_id} (matched by {match_reason}) — "
                f"Intellum group {group.get('id')} '{group.get('name')}' | "
                f"members: {group.get('active_member_count')} | "
                f"created: {group.get('created_on')} | updated: {group.get('updated_on')}"
            )

        if no_id_logged:
            log.warning(f"{prefix}{len(no_id_logged)} Intellum groups have no Salesforce Id in summary (cannot match):")
            for g in no_id_logged:
                log.warning(f"  group {g.get('id')} '{g.get('name')}' — summary: {g.get('summary')!r}")

        if unmatched_sf_id:
            log.warning(f"{prefix}{len(unmatched_sf_id)} Intellum groups reference a SF Id not found in SF query results:")
            for g, sf_id in unmatched_sf_id:
                log.warning(f"  group {g.get('id')} '{g.get('name')}' — SF Id: {sf_id}")

        if updates and not dry_run:
            t3 = time.time()
            results = _sf_bulk(self.sf, "Account").update(updates, batch_size=200)
            errors  = [r for r in results if not r.get("success")]
            log.info(f"SF bulk update: {len(updates) - len(errors)} ok, {len(errors)} errors ({time.time() - t3:.1f}s)")
            for e in errors:
                log.error(f"  Group update error: {e}")

        log.info(
            f"{prefix}=== Group sync done in {time.time() - t0:.1f}s — "
            f"queued: {len(updates)}, no SF Id: {len(no_id_logged)}, "
            f"SF Id not found in SF: {len(unmatched_sf_id)} ==="
        )

    # ------------------------------------------------------------------
    # Staff Member sync: Intellum group members → SF Staff_Members__c
    # ------------------------------------------------------------------

    def sync_staff_members_to_salesforce(self, dry_run: bool = False) -> None:
        prefix = "[DRY RUN] " if dry_run else ""
        t0 = time.time()
        log.info(f"{prefix}=== Intellum → Salesforce staff member sync started ===")

        # --- Bulk-fetch everything upfront to avoid N+1 queries ---

        t1 = time.time()
        log.info(f"{prefix}Fetching Intellum users...")
        users_by_id: Dict[int, Dict] = {
            u["id"]: u for u in _fetch_all_pages(self, self.list_users, label="users")
        }
        log.info(f"{prefix}  {len(users_by_id)} users ({time.time() - t1:.1f}s)")

        t2 = time.time()
        log.info(f"{prefix}Fetching Intellum enrollments...")
        all_enrollments = _fetch_all_pages(self, self.list_enrollments, label="enrollments")
        enrollments_by_user: Dict[int, Dict] = {}
        for enr in all_enrollments:
            uid = enr.get("user", {}).get("id")
            if not uid:
                continue
            existing = enrollments_by_user.get(uid)
            if not existing or (enr.get("updated_on") or "") > (existing.get("updated_on") or ""):
                enrollments_by_user[uid] = enr
        log.info(
            f"{prefix}  {len(all_enrollments)} enrollments → "
            f"{len(enrollments_by_user)} unique users with enrollment data ({time.time() - t2:.1f}s)"
        )

        t3 = time.time()
        log.info(f"{prefix}Fetching Intellum group members...")
        all_members = _fetch_all_pages(self, self.list_group_members, label="memberships")
        members_by_group: Dict[int, List[int]] = {}
        for m in all_members:
            gid = m.get("group", {}).get("id")
            uid = m.get("user", {}).get("id")
            if gid and uid:
                members_by_group.setdefault(gid, []).append(uid)
        log.info(f"{prefix}  {len(all_members)} memberships across {len(members_by_group)} groups ({time.time() - t3:.1f}s)")

        t4 = time.time()
        log.info(f"{prefix}Fetching Intellum groups...")
        intellum_groups = _fetch_all_pages(self, self.list_groups, label="groups")
        log.info(f"{prefix}  {len(intellum_groups)} groups ({time.time() - t4:.1f}s)")

        t5 = time.time()
        log.info(f"{prefix}Fetching SF Group_Season__c records...")
        gs_records = self.sf.query_all(SF_GROUP_SEASON_QUERY).get("records", [])
        gs_by_unit_id: Dict[str, str] = {
            str(r["Group_Unit_Id__c"]): r["Id"]
            for r in gs_records if r.get("Group_Unit_Id__c")
        }
        log.info(f"{prefix}  {len(gs_by_unit_id)} Group_Season__c records ({time.time() - t5:.1f}s)")

        t6 = time.time()
        log.info(f"{prefix}Fetching SF Staff_Members__c records...")
        sm_records = self.sf.query_all(SF_STAFF_MEMBERS_QUERY).get("records", [])
        sm_by_key: Dict[Tuple[str, str], str] = {
            (r["Group_Season__c"], (r.get("Email__c") or "").lower()): r["Id"]
            for r in sm_records if r.get("Email__c")
        }
        log.info(f"{prefix}  {len(sm_records)} existing Staff_Members__c records ({time.time() - t6:.1f}s)")

        log.info(
            f"{prefix}--- Data fetch complete in {time.time() - t0:.1f}s — "
            f"processing {len(intellum_groups)} groups ---"
        )

        # --- Process each group ---

        creates, updates = [], []
        no_gs_match, no_user_email, no_enrollment = 0, 0, 0

        for group in intellum_groups:
            unit_id, _ = _parse_summary(group.get("summary"))
            if not unit_id:
                continue

            gs_id = gs_by_unit_id.get(str(unit_id))
            if not gs_id:
                no_gs_match += 1
                log.debug(f"{prefix}No Group_Season__c match for Unit_ID {unit_id} (group '{group.get('name')}') — skipping")
                continue

            member_user_ids = members_by_group.get(group["id"], [])
            log.info(f"{prefix}Group {unit_id} '{group.get('name')}' → GS {gs_id} ({len(member_user_ids)} members)")

            for user_id in member_user_ids:
                user = users_by_id.get(user_id)
                if not user:
                    continue

                email = (user.get("email") or "").strip().lower()
                if not email:
                    no_user_email += 1
                    log.warning(f"{prefix}  Intellum user {user_id} has no email — skipping")
                    continue

                full_name = f"{user.get('first_name') or ''} {user.get('last_name') or ''}".strip() or email
                key = (gs_id, email)
                enr = enrollments_by_user.get(user_id)

                if enr:
                    enr_info = (
                        f"enrollment: {enr.get('status')} | "
                        f"completed: {enr.get('completed_on') or 'N/A'} | "
                        f"updated: {enr.get('updated_on')}"
                    )
                else:
                    no_enrollment += 1
                    enr_info = "no enrollment found"
                enr = enr or {}

                if key in sm_by_key:
                    updates.append({
                        "Id":                        sm_by_key[key],
                        "Email__c":                  user.get("email"),
                        "Name":                      full_name,
                        "Status__c":                 "sync",
                        "Origin_from__c":            "Intellum Self-Identified",
                        "Learning_Status__c":        enr.get("status"),
                        "Most_Recent_Completion__c": enr.get("completed_on"),
                        "Learning_Updated_On__c":    enr.get("updated_on"),
                    })
                    log.info(f"{prefix}  UPDATE {sm_by_key[key]} — {email} '{full_name}' | {enr_info}")
                else:
                    creates.append({
                        "Group_Season__c":           gs_id,
                        "Email__c":                  user.get("email"),
                        "Name":                      full_name,
                        "Status__c":                 "sync",
                        "Origin_from__c":            "Intellum Self-Identified",
                        "Learning_Status__c":        enr.get("status"),
                        "Most_Recent_Completion__c": enr.get("completed_on"),
                        "Learning_Updated_On__c":    enr.get("updated_on"),
                    })
                    log.info(f"{prefix}  CREATE — {email} '{full_name}' | {enr_info}")

        log.info(
            f"{prefix}--- Staff sync prepared in {time.time() - t0:.1f}s — "
            f"creates: {len(creates)}, updates: {len(updates)}, "
            f"no Group_Season match: {no_gs_match}, no email: {no_user_email}, "
            f"no enrollment: {no_enrollment} ---"
        )

        if not dry_run:
            if creates:
                t7 = time.time()
                results = _sf_bulk(self.sf, "Staff_Members__c").insert(creates, batch_size=200)
                errs = [r for r in results if not r.get("success")]
                log.info(f"Staff_Members__c inserts: {len(creates) - len(errs)} ok, {len(errs)} errors ({time.time() - t7:.1f}s)")
                for e in errs:
                    log.error(f"  Insert error: {e}")

            if updates:
                t8 = time.time()
                results = _sf_bulk(self.sf, "Staff_Members__c").update(updates, batch_size=200)
                errs = [r for r in results if not r.get("success")]
                log.info(f"Staff_Members__c updates: {len(updates) - len(errs)} ok, {len(errs)} errors ({time.time() - t8:.1f}s)")
                for e in errs:
                    log.error(f"  Update error: {e}")

        log.info(f"{prefix}=== Staff member sync done in {time.time() - t0:.1f}s ===")

    # ------------------------------------------------------------------
    # Loop
    # ------------------------------------------------------------------

    def run_sync_loop(self, dry_run: bool = False) -> None:
        while True:
            t0 = time.time()
            try:
                self.sync_groups_to_salesforce(dry_run=dry_run)
                self.sync_staff_members_to_salesforce(dry_run=dry_run)
            except Exception as exc:
                log.error(f"Sync cycle error: {exc}", exc_info=True)
            elapsed = time.time() - t0
            log.info(f"Full sync cycle completed in {elapsed:.0f}s ({elapsed / 60:.1f}m)")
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
    parser.add_argument("--dry-run", action="store_true", help="Log planned changes without writing to Salesforce")
    parser.add_argument("--test-token", help="Use a manual test token instead of JWT auth (dev only)")
    args = parser.parse_args()

    sf = connect_salesforce(
        username=os.environ["SF_USERNAME"],
        password=os.environ["SF_PASSWORD"],
        security_token=os.environ["SF_SECURITY_TOKEN"],
        domain=os.environ.get("SF_DOMAIN", "login"),
    )

    if args.test_token:
        client = FromLMSClient.from_test_token(args.test_token, sf=sf, base_url=STAGING_BASE_URL)
    else:
        client = FromLMSClient.from_jwt_auth(
            sf=sf,
            api_uid=os.environ.get("INTELLUM_API_UID", STAGING_API_UID),
            private_key=os.environ["INTELLUM_PRIVATE_KEY"],
            base_url=os.environ.get("INTELLUM_BASE_URL", STAGING_BASE_URL),
            scopes=os.environ.get("INTELLUM_SCOPES", STAGING_SCOPES),
        )

    client.run_sync_loop(dry_run=args.dry_run)
