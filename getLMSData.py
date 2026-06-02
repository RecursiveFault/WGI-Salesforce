import json
import os
from typing import Any, Callable, Dict, List

import requests

from exceedlms_api import ExceedLMSClient


def _extract_records(resp: Dict[str, Any]) -> List[Any]:
    """Pull the records list out of a list-endpoint response."""
    for key, val in resp.items():
        if isinstance(val, list) and key != "notices":
            return val
    return []


def fetch_all(list_fn: Callable, **kwargs) -> List[Any]:
    """Exhaust all pages and return a flat list of records.

    Tries cursor pagination first; falls back to numeric if the endpoint
    returns 422 (unsupported).
    """
    # --- cursor pagination ---
    try:
        records = []
        page_token = None
        while True:
            resp = list_fn(
                pagination="cursor",
                page_token=page_token,
                records_per_page=50,
                **kwargs,
            )
            page = _extract_records(resp)
            records.extend(page)
            page_token = resp.get("pagination", {}).get("next_page_token")
            if not page_token or not page:
                break
        return records
    except requests.HTTPError as exc:
        if exc.response is None or exc.response.status_code != 422:
            raise

    # --- numeric pagination fallback ---
    records = []
    page = 1
    while True:
        resp = list_fn(page=page, records_per_page=50, **kwargs)
        batch = _extract_records(resp)
        records.extend(batch)
        pagination = resp.get("pagination", {})
        if page >= (pagination.get("total_pages") or 1) or not batch:
            break
        page += 1
    return records


_RESOURCES = {
    "users":                                  lambda c: fetch_all(c.list_users),
    "courses":                                lambda c: fetch_all(c.list_courses),
    "enrollments":                            lambda c: fetch_all(c.list_enrollments),
    "groups":                                 lambda c: fetch_all(c.list_groups),
    "group_members":                          lambda c: fetch_all(c.list_group_members),
    "group_admins":                           lambda c: fetch_all(c.list_group_admins),
    "taxonomy_items":                         lambda c: fetch_all(c.list_taxonomy_items),
    "category_follows":                       lambda c: fetch_all(c.list_category_follows),
    "course_sessions":                        lambda c: fetch_all(c.list_course_sessions),
    "course_facilitators":                    lambda c: fetch_all(c.list_course_facilitators),
    "assessment_question_sections":           lambda c: fetch_all(c.list_assessment_question_sections),
    "assessment_responses":                   lambda c: fetch_all(c.list_assessment_responses),
    "enrollment_proctoring_results":          lambda c: fetch_all(c.list_enrollment_proctoring_results),
    "entity_status_history":                  lambda c: fetch_all(c.list_entity_status_history),
    "flaggings":                              lambda c: fetch_all(c.list_flaggings),
    "learner_permissions":                    lambda c: fetch_all(c.list_learner_permissions),
    "on_demand_videos":                       lambda c: fetch_all(c.list_on_demand_videos),
    "organization_video_permissions":         lambda c: fetch_all(c.list_organization_video_permissions),
    "purchase_codes":                         lambda c: fetch_all(c.list_purchase_codes),
    "purchases":                              lambda c: fetch_all(c.list_purchases),
    "reputation_earned_events":               lambda c: fetch_all(c.list_reputation_earned_events),
    "smart_links":                            lambda c: fetch_all(c.list_smart_links),
    "credit_training_accounts":               lambda c: fetch_all(c.list_credit_training_accounts),
    "subscription_training_accounts":         lambda c: fetch_all(c.list_subscription_training_accounts),
    "subscription_training_account_licenses": lambda c: fetch_all(c.list_subscription_training_account_licenses),
    "user_certifications":                    lambda c: fetch_all(c.list_user_certifications),
    "course_deletions":                       lambda c: fetch_all(c.list_course_deletions),
    "enrollment_deletions":                   lambda c: fetch_all(c.list_enrollment_deletions),
    "user_deletions":                         lambda c: fetch_all(c.list_user_deletions),
}


def get_all_lms_data(client: ExceedLMSClient) -> Dict[str, Any]:
    """Fetch every listable object in the org and return as a keyed dict."""
    data = {}
    for resource, fn in _RESOURCES.items():
        try:
            data[resource] = fn(client)
        except requests.HTTPError as exc:
            status = exc.response.status_code if exc.response is not None else "?"
            print(f"  SKIP {resource}: HTTP {status}")
            data[resource] = []
    return data


if __name__ == "__main__":
    client = ExceedLMSClient.from_test_token(
        os.environ["EXCEED_TEST_TOKEN"]
    )

    data = get_all_lms_data(client)

    for resource, records in data.items():
        print(f"{resource}: {len(records)} records")

    with open("lms_data.json", "w") as f:
        json.dump(data, f, indent=2)
    print("Saved to lms_data.json")
