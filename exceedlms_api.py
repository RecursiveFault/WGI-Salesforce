"""
exceedlms_api.py — Exceed LMS API v3.0.1 Python interface declarations.

C-style "headers" module: declares all 130+ endpoint method signatures with
full type annotations. Import and subclass ExceedLMSClient (or use it directly)
to interact with the Exceed LMS REST API.

Dependencies:
    pip install requests pyjwt cryptography

Authentication:
    Uses OAuth 2.0 JWT Bearer flow.
    1. Create an OAuth App in account settings → API.
    2. Generate a public/private key pair on the OAuth App edit page.
    3. Pass the App UID and private key path (or PEM string) to ExceedLMSClient.

Quick-start with a test token (expires in 1 hour):
    client = ExceedLMSClient.from_test_token("your_test_token")

Pagination:
    Most list methods accept `page` / `records_per_page` (max 50) OR
    `pagination="cursor"` with `page_token` for cursor-based pagination.

id_type:
    Pass `id_type="code"` to identify resources by their string code
    instead of the numeric database ID.

If-Unmodified-Since (optimistic locking):
    PUT endpoints accept an `if_unmodified_since` datetime string to prevent
    clobbering concurrent changes.
"""

from __future__ import annotations

import time
from datetime import datetime
from typing import Any, BinaryIO, Dict, List, Literal, Optional, Union
from urllib.parse import urlparse

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

BASE_URL: str = "https://www.wgistudio.org"
API_BASE: str = "/api/v3"
TOKEN_URL: str = f"{BASE_URL}/oauth2/token.json"
TOKEN_GRANT_TYPE: str = "urn:ietf:params:oauth:grant-type:jwt-bearer"
TOKEN_TTL_SECONDS: int = 7200          # access tokens expire after 2 hours
JWT_CLAIM_EXPIRY_SECONDS: int = 60     # JWT assertion validity window

SCOPE_ADMIN_READ: str = "admin_read"
SCOPE_ADMIN_WRITE: str = "admin_write"
SCOPE_USER_TOKENS: str = "user_tokens"
SCOPE_SUPER_ADMIN: str = "super_admin"

DEFAULT_RECORDS_PER_PAGE: int = 50     # API maximum
DEFAULT_PAGINATION: Literal["numeric", "cursor"] = "numeric"

# Supported course type discriminators
COURSE_TYPE_URL: str = "CourseUrl"
COURSE_TYPE_FILE: str = "CourseFile"
COURSE_TYPE_SELF_POST: str = "CourseSelfPost"
COURSE_TYPE_CURRICULUM: str = "CourseCurriculum"
COURSE_TYPE_ASSESSMENT: str = "CourseAssessment"
COURSE_TYPE_COLLECTION: str = "CourseCollection"
COURSE_TYPE_PAGE: str = "CoursePage"
COURSE_TYPE_SCORM: str = "CourseScorm"
COURSE_TYPE_EVOLVE: str = "CourseEvolve"
COURSE_TYPE_AICC: str = "CourseAicc"
COURSE_TYPE_LTI: str = "CourseLti"
COURSE_TYPE_CMI5: str = "CourseCmi5"
COURSE_TYPE_XAPI: str = "CourseXapi"
COURSE_TYPE_VIDEO: str = "CourseVideo"
COURSE_TYPE_LIVE_VIDEO: str = "CourseLiveVideo"

# ---------------------------------------------------------------------------
# Type aliases
# ---------------------------------------------------------------------------

JsonBody = Dict[str, Any]
IdType = Literal["code"]          # pass id_type="code" to use string codes
PaginationMode = Literal["numeric", "cursor"]
Scope = Literal["admin_read", "admin_write", "user_tokens", "super_admin"]

# ---------------------------------------------------------------------------
# ExceedLMSClient
# ---------------------------------------------------------------------------

class ExceedLMSClient:
    """
    Full-surface client for the Exceed LMS API v3.0.1.

    All endpoint methods map 1-to-1 to the API's operationIds:
        index_*   → GET  (collection)
        show_*    → GET  (single resource)
        create_*  → POST
        update_*  → PUT
        delete_*  → DELETE

    Responses are returned as plain dicts matching the JSON response bodies.
    Raises requests.HTTPError on non-2xx responses.
    """

    def __init__(
        self,
        api_uid: str,
        private_key: str,                        # PEM string or file path
        base_url: str = BASE_URL,
        scopes: str = f"{SCOPE_ADMIN_READ} {SCOPE_ADMIN_WRITE}",
        auto_refresh: bool = True,               # re-fetch token before expiry
        ssl_verify: Union[bool, str] = True,     # False, or path to CA bundle / cert file
    ) -> None:
        self.api_uid = api_uid
        self.private_key = private_key
        self.base_url = base_url.rstrip("/")
        self.scopes = scopes
        self.auto_refresh = auto_refresh
        self.ssl_verify = ssl_verify
        self._access_token: Optional[str] = None
        self._token_expires_at: float = 0.0
        self._session = self._build_session()

    # ------------------------------------------------------------------
    # Alternative constructors
    # ------------------------------------------------------------------

    @classmethod
    def from_test_token(cls, test_token: str, base_url: str = BASE_URL) -> "ExceedLMSClient":
        """
        Bypass JWT auth with a manually created test token (expires in 1 hour).
        Useful for quick exploration; not suitable for production.
        """
        instance = cls.__new__(cls)
        instance.api_uid = ""
        instance.private_key = ""
        instance.base_url = base_url.rstrip("/")
        instance.scopes = ""
        instance.auto_refresh = False
        instance.ssl_verify = True
        instance._access_token = test_token
        instance._token_expires_at = float("inf")
        instance._session = instance._build_session()
        return instance

    @classmethod
    def from_private_key_file(
        cls,
        api_uid: str,
        key_file_path: str,
        base_url: str = BASE_URL,
        scopes: str = f"{SCOPE_ADMIN_READ} {SCOPE_ADMIN_WRITE}",
    ) -> "ExceedLMSClient":
        """Load the RSA private key from a file path."""
        with open(key_file_path, "r") as fh:
            private_key = fh.read()
        return cls(api_uid=api_uid, private_key=private_key, base_url=base_url, scopes=scopes)

    # ------------------------------------------------------------------
    # Authentication
    # ------------------------------------------------------------------

    def authenticate(self) -> str:
        """
        Obtain a Bearer access token via the JWT Bearer OAuth2 flow.
        Caches the token and re-fetches automatically when it expires
        (if auto_refresh=True).

        Returns the raw access token string.
        """
        import jwt       # pyjwt
        import requests  # type: ignore

        uri = urlparse(f"{self.base_url}/oauth2/token.json")
        now = time.time()

        claim_set = {
            "iss": self.api_uid,
            "aud": f"{uri.scheme}://{uri.hostname}",
            "scope": self.scopes,
            "exp": now + JWT_CLAIM_EXPIRY_SECONDS,
            "iat": now,
        }
        encoded_jwt = jwt.encode(claim_set, self.private_key, algorithm="RS256")

        resp = requests.post(
            uri.geturl(),
            data={"grant_type": TOKEN_GRANT_TYPE, "assertion": encoded_jwt},
        )
        resp.raise_for_status()
        data = resp.json()

        self._access_token = data["access_token"]
        self._token_expires_at = now + data.get("expires_in", TOKEN_TTL_SECONDS) - 30
        self._session.headers.update({"Authorization": f"Bearer {self._access_token}"})
        return self._access_token

    def _ensure_auth(self) -> None:
        if self.auto_refresh and time.time() >= self._token_expires_at:
            self.authenticate()
        elif not self._access_token:
            raise RuntimeError("No access token. Call authenticate() first.")

    # ------------------------------------------------------------------
    # HTTP primitives
    # ------------------------------------------------------------------

    def _build_session(self):
        import requests  # type: ignore
        session = requests.Session()
        if self._access_token:
            session.headers["Authorization"] = f"Bearer {self._access_token}"
        session.headers["Accept"] = "application/json"
        session.verify = self.ssl_verify
        return session

    def _url(self, path: str) -> str:
        """Build absolute URL from an API path."""
        return f"{self.base_url}{API_BASE}{path}"

    def _request(
        self,
        method: str,
        path: str,
        *,
        path_params: Optional[Dict[str, Any]] = None,
        params: Optional[Dict[str, Any]] = None,
        json: Optional[Any] = None,
        data: Optional[Any] = None,
        headers: Optional[Dict[str, str]] = None,
    ) -> Dict[str, Any]:
        """
        Execute an authenticated HTTP request against the API.

        path_params replaces :param_name placeholders in the path string,
        e.g. "/users/:id" with {"id": 42} → "/users/42".
        """
        self._ensure_auth()

        # Replace Express-style path parameters (:param_name)
        resolved = path
        if path_params:
            for key, val in path_params.items():
                resolved = resolved.replace(f":{key}", str(val))

        # Strip None values from query params
        clean_params = {k: v for k, v in (params or {}).items() if v is not None}

        response = self._session.request(
            method=method.upper(),
            url=self._url(resolved),
            params=clean_params or None,
            json=json,
            data=data,
            headers=headers,
        )
        response.raise_for_status()
        return response.json()

    # ==================================================================
    # Admin Permissions
    # ==================================================================

    def list_admin_permissions(
        self,
        permissionable_id: int,
        permissionable_type: str,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/admin_permissions — List admin permissions."""
        return self._request("GET", "/admin_permissions", params={
            "permissionable_id": permissionable_id,
            "permissionable_type": permissionable_type,
            "pagination": pagination,
            "page_token": page_token,
            "page": page,
            "records_per_page": records_per_page,
        })

    def create_admin_permission(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/admin_permissions — Create an admin permission."""
        return self._request("POST", "/admin_permissions", json=body)

    def update_admin_permission(
        self,
        id: str,
        body: JsonBody,
        id_type: Optional[IdType] = None,
        if_unmodified_since: Optional[str] = None,
    ) -> Dict[str, Any]:
        """PUT /api/v3/admin_permissions/:id — Update an admin permission."""
        return self._request("PUT", "/admin_permissions/:id",
            path_params={"id": id},
            params={"id_type": id_type},
            json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def delete_admin_permission(
        self, id: str, id_type: Optional[IdType] = None
    ) -> Dict[str, Any]:
        """DELETE /api/v3/admin_permissions/:id — Delete an admin permission."""
        return self._request("DELETE", "/admin_permissions/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Assessment Question Sections
    # ==================================================================

    def create_assessment_question_section(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/assessment_question_sections"""
        return self._request("POST", "/assessment_question_sections", json=body)

    def list_assessment_question_sections(
        self,
        name: Optional[str] = None,
        code: Optional[List[str]] = None,
        version_type: Optional[str] = None,
        created_on: Optional[str] = None,
        created_on_from: Optional[str] = None,
        created_on_to: Optional[str] = None,
        updated_on: Optional[str] = None,
        updated_on_from: Optional[str] = None,
        updated_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/assessment_question_sections"""
        return self._request("GET", "/assessment_question_sections", params=locals())

    def update_assessment_question_section(
        self,
        id: str,
        body: JsonBody,
        id_type: Optional[IdType] = None,
        if_unmodified_since: Optional[str] = None,
    ) -> Dict[str, Any]:
        """PUT /api/v3/assessment_question_sections/:id"""
        return self._request("PUT", "/assessment_question_sections/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_assessment_question_section(
        self, id: str, id_type: Optional[IdType] = None
    ) -> Dict[str, Any]:
        """GET /api/v3/assessment_question_sections/:id"""
        return self._request("GET", "/assessment_question_sections/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_assessment_question_section(
        self, id: str, id_type: Optional[IdType] = None
    ) -> Dict[str, Any]:
        """DELETE /api/v3/assessment_question_sections/:id"""
        return self._request("DELETE", "/assessment_question_sections/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Assessment Responses
    # ==================================================================

    def create_assessment_response(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/assessment_responses"""
        return self._request("POST", "/assessment_responses", json=body)

    def list_assessment_responses(
        self,
        include_question_and_section_codes: Optional[bool] = None,
        assessment_id: Optional[int] = None,
        user_id: Optional[int] = None,
        enrollment_id: Optional[int] = None,
        is_current: Optional[bool] = None,
        started_on: Optional[str] = None,
        started_on_from: Optional[str] = None,
        started_on_to: Optional[str] = None,
        completed_on: Optional[str] = None,
        completed_on_from: Optional[str] = None,
        completed_on_to: Optional[str] = None,
        graded_on: Optional[str] = None,
        graded_on_from: Optional[str] = None,
        graded_on_to: Optional[str] = None,
        created_on: Optional[str] = None,
        created_on_from: Optional[str] = None,
        created_on_to: Optional[str] = None,
        updated_on: Optional[str] = None,
        updated_on_from: Optional[str] = None,
        updated_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/assessment_responses"""
        return self._request("GET", "/assessment_responses", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def show_assessment_response(
        self, id: int, include_question_and_section_codes: Optional[bool] = None
    ) -> Dict[str, Any]:
        """GET /api/v3/assessment_responses/:id"""
        return self._request("GET", "/assessment_responses/:id",
            path_params={"id": id},
            params={"include_question_and_section_codes": include_question_and_section_codes},
        )

    # ==================================================================
    # Categories (Topics)
    # ==================================================================

    def create_category(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/categories"""
        return self._request("POST", "/categories", json=body)

    def update_category(
        self,
        id: str,
        body: JsonBody,
        id_type: Optional[IdType] = None,
        if_unmodified_since: Optional[str] = None,
    ) -> Dict[str, Any]:
        """PUT /api/v3/categories/:id"""
        return self._request("PUT", "/categories/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_category(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/categories/:id"""
        return self._request("GET", "/categories/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_category(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/categories/:id"""
        return self._request("DELETE", "/categories/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Category Follows
    # ==================================================================

    def create_category_follow(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/category_follows"""
        return self._request("POST", "/category_follows", json=body)

    def list_category_follows(
        self,
        code: Optional[List[str]] = None,
        user_id: Optional[int] = None,
        category_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/category_follows"""
        return self._request("GET", "/category_follows", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_category_follow(
        self,
        id: str,
        body: JsonBody,
        id_type: Optional[IdType] = None,
        if_unmodified_since: Optional[str] = None,
    ) -> Dict[str, Any]:
        """PUT /api/v3/category_follows/:id"""
        return self._request("PUT", "/category_follows/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_category_follow(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/category_follows/:id"""
        return self._request("GET", "/category_follows/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_category_follow(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/category_follows/:id"""
        return self._request("DELETE", "/category_follows/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Category Parents
    # ==================================================================

    def list_category_parents(
        self,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/category_parents"""
        return self._request("GET", "/category_parents", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_category_parents(self, body: JsonBody) -> Dict[str, Any]:
        """PUT /api/v3/category_parents — Bulk-update topic parent structure."""
        return self._request("PUT", "/category_parents", json=body)

    # ==================================================================
    # Category Translations (XLIFF)
    # ==================================================================

    def show_category_translation(self, id: str) -> Dict[str, Any]:
        """GET /api/v3/category_translations/:id — Download XLIFF translation."""
        return self._request("GET", "/category_translations/:id", path_params={"id": id})

    def create_category_translation(self, id: str, body: Any) -> Dict[str, Any]:
        """POST /api/v3/category_translations/:id — Upload XLIFF translation."""
        return self._request("POST", "/category_translations/:id",
            path_params={"id": id}, json=body)

    def update_category_translation(self, id: str, body: Any) -> Dict[str, Any]:
        """PUT /api/v3/category_translations/:id — Update XLIFF translation."""
        return self._request("PUT", "/category_translations/:id",
            path_params={"id": id}, json=body)

    # ==================================================================
    # Course Facilitators
    # ==================================================================

    def create_course_facilitator(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_facilitators"""
        return self._request("POST", "/course_facilitators", json=body)

    def list_course_facilitators(
        self,
        course_id: Optional[int] = None,
        user_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/course_facilitators"""
        return self._request("GET", "/course_facilitators", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def delete_course_facilitator(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/course_facilitators/:id"""
        return self._request("DELETE", "/course_facilitators/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Course Sessions
    # ==================================================================

    def create_course_session(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_sessions"""
        return self._request("POST", "/course_sessions", json=body)

    def list_course_sessions(
        self,
        course_id: Optional[int] = None,
        created_on_from: Optional[str] = None,
        created_on_to: Optional[str] = None,
        updated_on_from: Optional[str] = None,
        updated_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/course_sessions"""
        return self._request("GET", "/course_sessions", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_course_session(
        self,
        id: str,
        body: JsonBody,
        id_type: Optional[IdType] = None,
        if_unmodified_since: Optional[str] = None,
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_sessions/:id"""
        return self._request("PUT", "/course_sessions/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_course_session(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/course_sessions/:id"""
        return self._request("GET", "/course_sessions/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_course_session(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/course_sessions/:id"""
        return self._request("DELETE", "/course_sessions/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Course Translations (XLIFF)
    # ==================================================================

    def create_course_translation(self, id: str, body: Any) -> Dict[str, Any]:
        """POST /api/v3/course_translations/:id"""
        return self._request("POST", "/course_translations/:id",
            path_params={"id": id}, json=body)

    def update_course_translation(self, id: str, body: Any) -> Dict[str, Any]:
        """PUT /api/v3/course_translations/:id"""
        return self._request("PUT", "/course_translations/:id",
            path_params={"id": id}, json=body)

    def delete_course_translation(self, id: str) -> Dict[str, Any]:
        """DELETE /api/v3/course_translations/:id"""
        return self._request("DELETE", "/course_translations/:id", path_params={"id": id})

    def evolve_sync_course_translation(self, id: str, body: Optional[JsonBody] = None) -> Dict[str, Any]:
        """POST /api/v3/course_translations/:id/evolve_sync"""
        return self._request("POST", "/course_translations/:id/evolve_sync",
            path_params={"id": id}, json=body)

    # ==================================================================
    # Courses — generic + type-specific creation
    # ==================================================================

    def list_courses(
        self,
        name: Optional[str] = None,
        code: Optional[List[str]] = None,
        type: Optional[str] = None,
        is_active: Optional[bool] = None,
        created_on_from: Optional[str] = None,
        created_on_to: Optional[str] = None,
        updated_on_from: Optional[str] = None,
        updated_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/courses"""
        return self._request("GET", "/courses", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def show_course(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/courses/:id"""
        return self._request("GET", "/courses/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def update_course(
        self,
        id: str,
        body: JsonBody,
        id_type: Optional[IdType] = None,
        if_unmodified_since: Optional[str] = None,
    ) -> Dict[str, Any]:
        """PUT /api/v3/courses/:id — Works for any course type."""
        return self._request("PUT", "/courses/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def delete_course(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/courses/:id"""
        return self._request("DELETE", "/courses/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def list_course_deletions(
        self,
        deleted_on_from: Optional[str] = None,
        deleted_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/courses/deletions"""
        return self._request("GET", "/courses/deletions", params={
            k: v for k, v in locals().items() if k != "self"
        })

    # -- Type-specific creation endpoints --------------------------------

    def create_course(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/courses — Generic course creation."""
        return self._request("POST", "/courses", json=body)

    def create_course_url(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_urls — Create a URL-type course."""
        return self._request("POST", "/course_urls", json=body)

    def create_course_file(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_files — Create a file-type course."""
        return self._request("POST", "/course_files", json=body)

    def create_course_self_post(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_self_posts — Create a self-post course."""
        return self._request("POST", "/course_self_posts", json=body)

    def create_course_curriculum(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_curricula — Create a curriculum course."""
        return self._request("POST", "/course_curricula", json=body)

    def create_course_assessment(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_assessments — Create an assessment course."""
        return self._request("POST", "/course_assessments", json=body)

    def create_course_collection(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_collections — Create a collection course."""
        return self._request("POST", "/course_collections", json=body)

    def create_course_page(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_pages — Create a page course."""
        return self._request("POST", "/course_pages", json=body)

    def create_course_scorm(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_scorms — Create a SCORM course."""
        return self._request("POST", "/course_scorms", json=body)

    def create_course_evolve(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_evolves — Create an Evolve course."""
        return self._request("POST", "/course_evolves", json=body)

    def create_course_aicc(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/course_aiccs — Create an AICC course."""
        return self._request("POST", "/course_aiccs", json=body)

    # -- Type-specific update endpoints ----------------------------------

    def update_course_url(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_urls/:id"""
        return self._request("PUT", "/course_urls/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_file(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_files/:id"""
        return self._request("PUT", "/course_files/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_self_post(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_self_posts/:id"""
        return self._request("PUT", "/course_self_posts/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_curriculum(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_curricula/:id"""
        return self._request("PUT", "/course_curricula/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_assessment(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_assessments/:id"""
        return self._request("PUT", "/course_assessments/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_collection(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_collections/:id"""
        return self._request("PUT", "/course_collections/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_page(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_pages/:id"""
        return self._request("PUT", "/course_pages/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_scorm(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_scorms/:id"""
        return self._request("PUT", "/course_scorms/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_evolve(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_evolves/:id"""
        return self._request("PUT", "/course_evolves/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def update_course_aicc(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/course_aiccs/:id"""
        return self._request("PUT", "/course_aiccs/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    # ==================================================================
    # Credit Training Accounts
    # ==================================================================

    def create_credit_training_account(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/credit_training_accounts"""
        return self._request("POST", "/credit_training_accounts", json=body)

    def list_credit_training_accounts(
        self,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/credit_training_accounts"""
        return self._request("GET", "/credit_training_accounts", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_credit_training_account(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/credit_training_accounts/:id"""
        return self._request("PUT", "/credit_training_accounts/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    # ==================================================================
    # Database Schema
    # ==================================================================

    def get_database_schema(self) -> Dict[str, Any]:
        """GET /api/v3/database_schema — Retrieve API schema metadata."""
        return self._request("GET", "/database_schema")

    # ==================================================================
    # Enrollment Proctoring Results
    # ==================================================================

    def list_enrollment_proctoring_results(
        self,
        enrollment_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/enrollment_proctoring_results"""
        return self._request("GET", "/enrollment_proctoring_results", params={
            k: v for k, v in locals().items() if k != "self"
        })

    # ==================================================================
    # Enrollments
    # ==================================================================

    def create_enrollment(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/enrollments"""
        return self._request("POST", "/enrollments", json=body)

    def list_enrollments(
        self,
        user_id: Optional[int] = None,
        course_id: Optional[int] = None,
        code: Optional[List[str]] = None,
        status: Optional[str] = None,
        is_active: Optional[bool] = None,
        created_on_from: Optional[str] = None,
        created_on_to: Optional[str] = None,
        updated_on_from: Optional[str] = None,
        updated_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/enrollments"""
        return self._request("GET", "/enrollments", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_enrollment(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/enrollments/:id"""
        return self._request("PUT", "/enrollments/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_enrollment(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/enrollments/:id"""
        return self._request("GET", "/enrollments/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_enrollment(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/enrollments/:id"""
        return self._request("DELETE", "/enrollments/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def list_enrollment_deletions(
        self,
        deleted_on_from: Optional[str] = None,
        deleted_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/enrollments/deletions"""
        return self._request("GET", "/enrollments/deletions", params={
            k: v for k, v in locals().items() if k != "self"
        })

    # ==================================================================
    # Entity Status History
    # ==================================================================

    def list_entity_status_history(
        self,
        entity_id: Optional[int] = None,
        entity_type: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/entity_status_history"""
        return self._request("GET", "/entity_status_history", params={
            k: v for k, v in locals().items() if k != "self"
        })

    # ==================================================================
    # Flaggings
    # ==================================================================

    def show_flagging(self, id: str) -> Dict[str, Any]:
        """GET /api/v3/flaggings/:id"""
        return self._request("GET", "/flaggings/:id", path_params={"id": id})

    def list_flaggings(
        self,
        flaggable_id: Optional[int] = None,
        flaggable_type: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/flaggings"""
        return self._request("GET", "/flaggings", params={
            k: v for k, v in locals().items() if k != "self"
        })

    # ==================================================================
    # Gamification Gold
    # ==================================================================

    def credit_gamification_gold(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/gamification_gold/credit — Award gamification gold."""
        return self._request("POST", "/gamification_gold/credit", json=body)

    def debit_gamification_gold(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/gamification_gold/debit — Deduct gamification gold."""
        return self._request("POST", "/gamification_gold/debit", json=body)

    # ==================================================================
    # Level Gold
    # ==================================================================

    def credit_level_gold(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/level_gold/credit — Award level gold."""
        return self._request("POST", "/level_gold/credit", json=body)

    def debit_level_gold(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/level_gold/debit — Deduct level gold."""
        return self._request("POST", "/level_gold/debit", json=body)

    # ==================================================================
    # Group Admins
    # ==================================================================

    def create_group_admin(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/group_admins"""
        return self._request("POST", "/group_admins", json=body)

    def list_group_admins(
        self,
        group_id: Optional[int] = None,
        user_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/group_admins"""
        return self._request("GET", "/group_admins", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_group_admin(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/group_admins/:id"""
        return self._request("PUT", "/group_admins/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_group_admin(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/group_admins/:id"""
        return self._request("GET", "/group_admins/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_group_admin(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/group_admins/:id"""
        return self._request("DELETE", "/group_admins/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Group Members
    # ==================================================================

    def create_group_member(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/group_members"""
        return self._request("POST", "/group_members", json=body)

    def list_group_members(
        self,
        group_id: Optional[int] = None,
        user_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/group_members"""
        return self._request("GET", "/group_members", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def show_group_member(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/group_members/:id"""
        return self._request("GET", "/group_members/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_group_member(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/group_members/:id"""
        return self._request("DELETE", "/group_members/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Groups
    # ==================================================================

    def create_group(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/groups"""
        return self._request("POST", "/groups", json=body)

    def list_groups(
        self,
        name: Optional[str] = None,
        code: Optional[List[str]] = None,
        is_active: Optional[bool] = None,
        created_on_from: Optional[str] = None,
        created_on_to: Optional[str] = None,
        updated_on_from: Optional[str] = None,
        updated_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/groups"""
        return self._request("GET", "/groups", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_group(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/groups/:id"""
        return self._request("PUT", "/groups/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_group(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/groups/:id"""
        return self._request("GET", "/groups/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_group(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/groups/:id"""
        return self._request("DELETE", "/groups/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Learner Permissions
    # ==================================================================

    def list_learner_permissions(
        self,
        permissionable_id: Optional[int] = None,
        permissionable_type: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/learner_permissions"""
        return self._request("GET", "/learner_permissions", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_learner_permissions(self, body: JsonBody) -> Dict[str, Any]:
        """PUT /api/v3/learner_permissions/update_permissions — Bulk update."""
        return self._request("PUT", "/learner_permissions/update_permissions", json=body)

    # ==================================================================
    # Live Videos
    # ==================================================================

    def delete_live_video(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/live_videos/:id"""
        return self._request("DELETE", "/live_videos/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # On Demand Videos
    # ==================================================================

    def create_on_demand_video(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/on_demand_videos"""
        return self._request("POST", "/on_demand_videos", json=body)

    def list_on_demand_videos(
        self,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/on_demand_videos"""
        return self._request("GET", "/on_demand_videos", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_on_demand_video(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/on_demand_videos/:id"""
        return self._request("PUT", "/on_demand_videos/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def delete_on_demand_video(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/on_demand_videos/:id"""
        return self._request("DELETE", "/on_demand_videos/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Organization Video Permissions
    # ==================================================================

    def list_organization_video_permissions(
        self,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/organization_video_permissions"""
        return self._request("GET", "/organization_video_permissions", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def create_organization_video_permission(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/organization_video_permissions"""
        return self._request("POST", "/organization_video_permissions", json=body)

    def update_organization_video_permission(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/organization_video_permissions/:id"""
        return self._request("PUT", "/organization_video_permissions/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    # ==================================================================
    # Purchase Codes
    # ==================================================================

    def create_purchase_code(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/purchase_codes"""
        return self._request("POST", "/purchase_codes", json=body)

    def list_purchase_codes(
        self,
        code: Optional[List[str]] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/purchase_codes"""
        return self._request("GET", "/purchase_codes", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_purchase_code(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/purchase_codes/:id"""
        return self._request("PUT", "/purchase_codes/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_purchase_code(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/purchase_codes/:id"""
        return self._request("GET", "/purchase_codes/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_purchase_code(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/purchase_codes/:id"""
        return self._request("DELETE", "/purchase_codes/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Purchases
    # ==================================================================

    def show_purchase(self, id: str) -> Dict[str, Any]:
        """GET /api/v3/purchases/:id"""
        return self._request("GET", "/purchases/:id", path_params={"id": id})

    def list_purchases(
        self,
        user_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/purchases"""
        return self._request("GET", "/purchases", params={
            k: v for k, v in locals().items() if k != "self"
        })

    # ==================================================================
    # Reputation Earned Events
    # ==================================================================

    def list_reputation_earned_events(
        self,
        user_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/reputation_earned_events"""
        return self._request("GET", "/reputation_earned_events", params={
            k: v for k, v in locals().items() if k != "self"
        })

    # ==================================================================
    # Smart Links
    # ==================================================================

    def create_smart_link(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/smart_links"""
        return self._request("POST", "/smart_links", json=body)

    def list_smart_links(
        self,
        code: Optional[List[str]] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/smart_links"""
        return self._request("GET", "/smart_links", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_smart_link(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/smart_links/:id"""
        return self._request("PUT", "/smart_links/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_smart_link(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/smart_links/:id"""
        return self._request("GET", "/smart_links/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_smart_link(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/smart_links/:id"""
        return self._request("DELETE", "/smart_links/:id",
            path_params={"id": id}, params={"id_type": id_type})

    # ==================================================================
    # Subscription Training Account Licenses
    # ==================================================================

    def create_subscription_training_account_license(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/subscription_training_account_licenses"""
        return self._request("POST", "/subscription_training_account_licenses", json=body)

    def list_subscription_training_account_licenses(
        self,
        subscription_training_account_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/subscription_training_account_licenses"""
        return self._request("GET", "/subscription_training_account_licenses", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_subscription_training_account_license(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/subscription_training_account_licenses/:id"""
        return self._request("PUT", "/subscription_training_account_licenses/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    # ==================================================================
    # Subscription Training Accounts
    # ==================================================================

    def create_subscription_training_account(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/subscription_training_accounts"""
        return self._request("POST", "/subscription_training_accounts", json=body)

    def list_subscription_training_accounts(
        self,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/subscription_training_accounts"""
        return self._request("GET", "/subscription_training_accounts", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_subscription_training_account(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/subscription_training_accounts/:id"""
        return self._request("PUT", "/subscription_training_accounts/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    # ==================================================================
    # Taxonomy Items
    # ==================================================================

    def create_taxonomy_item(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/taxonomy_items"""
        return self._request("POST", "/taxonomy_items", json=body)

    def list_taxonomy_items(
        self,
        name: Optional[str] = None,
        code: Optional[List[str]] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/taxonomy_items"""
        return self._request("GET", "/taxonomy_items", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_taxonomy_item(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/taxonomy_items/:id"""
        return self._request("PUT", "/taxonomy_items/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_taxonomy_item(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/taxonomy_items/:id"""
        return self._request("GET", "/taxonomy_items/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_taxonomy_item(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/taxonomy_items/:id"""
        return self._request("DELETE", "/taxonomy_items/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def order_taxonomy_items(self, body: JsonBody) -> Dict[str, Any]:
        """PUT /api/v3/taxonomy_items/order — Set display order of taxonomy items."""
        return self._request("PUT", "/taxonomy_items/order", json=body)

    # ==================================================================
    # User Certifications
    # ==================================================================

    def list_user_certifications(
        self,
        user_id: Optional[int] = None,
        course_id: Optional[int] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/user_certifications"""
        return self._request("GET", "/user_certifications", params={
            k: v for k, v in locals().items() if k != "self"
        })

    # ==================================================================
    # User Tokens (login-as)
    # ==================================================================

    def create_user_token(self, body: JsonBody) -> Dict[str, Any]:
        """
        POST /api/v3/user_tokens — Generate a login token for a user.
        Requires the user_tokens scope.
        """
        return self._request("POST", "/user_tokens", json=body)

    # ==================================================================
    # Users
    # ==================================================================

    def create_user(self, body: JsonBody) -> Dict[str, Any]:
        """POST /api/v3/users"""
        return self._request("POST", "/users", json=body)

    def list_users(
        self,
        name: Optional[str] = None,
        email: Optional[str] = None,
        code: Optional[List[str]] = None,
        is_active: Optional[bool] = None,
        created_on_from: Optional[str] = None,
        created_on_to: Optional[str] = None,
        updated_on_from: Optional[str] = None,
        updated_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/users"""
        return self._request("GET", "/users", params={
            k: v for k, v in locals().items() if k != "self"
        })

    def update_user(
        self, id: str, body: JsonBody,
        id_type: Optional[IdType] = None, if_unmodified_since: Optional[str] = None
    ) -> Dict[str, Any]:
        """PUT /api/v3/users/:id"""
        return self._request("PUT", "/users/:id",
            path_params={"id": id}, params={"id_type": id_type}, json=body,
            headers={"If-Unmodified-Since": if_unmodified_since} if if_unmodified_since else None,
        )

    def show_user(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """GET /api/v3/users/:id"""
        return self._request("GET", "/users/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def delete_user(self, id: str, id_type: Optional[IdType] = None) -> Dict[str, Any]:
        """DELETE /api/v3/users/:id"""
        return self._request("DELETE", "/users/:id",
            path_params={"id": id}, params={"id_type": id_type})

    def list_user_deletions(
        self,
        deleted_on_from: Optional[str] = None,
        deleted_on_to: Optional[str] = None,
        pagination: Optional[PaginationMode] = None,
        page_token: Optional[str] = None,
        page: Optional[int] = None,
        records_per_page: Optional[int] = None,
    ) -> Dict[str, Any]:
        """GET /api/v3/users/deletions"""
        return self._request("GET", "/users/deletions", params={
            k: v for k, v in locals().items() if k != "self"
        })
