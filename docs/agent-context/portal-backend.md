# Portal backend

Paths are relative to `web/backend/`. The web repo is independent of the Flutter checkout. See [Firebase contracts](firebase-contracts.md) for shared identities and [Portal AI](portal-ai.md) for the worker.

- `app/main.py` registers FastAPI routers, CORS, health and local uploads. `app/config.py` loads settings. `app/firebase.py` initializes Firebase Admin and supplies Auth, Firestore and Storage clients.
- `app/api/` owns request validation, Firebase bearer token verification, role checks, resource ownership and HTTP errors. `app/api/security.py` provides the portal-user and verified-therapist checks. Review the route’s authorization before changing a DAO call because Firebase Admin SDK operations bypass client Firestore rules.
- `app/models.py` defines Pydantic record types and status enums. `app/db.py` owns Firestore access, legacy date normalization, link batches, appointment identity mapping and mobile-activity reads. Preserve a visible API error when a list query fails so the UI can distinguish it from an empty result.
- `app/api/auth.py` owns claims, registration, approval, access status, admin bootstrap, and profile and credentials updates. Availability normalization is shared with Flutter via stored therapist records.
- `app/api/patients.py` handles patient CRUD and ownership, mobile account linking and mobile activity. `app/field_encryption.py` and the DAO transparently protect `patients.clinicalNotes` with versioned AES-GCM when configured. Legacy plaintext remains readable.
- `app/api/appointments.py` handles listing, creation, update, confirmation and cancellation. Separate routers handle services, therapist-logged mood, clinical notes, risk alerts and notifications.
- `app/api/uploads.py` owns validation, profile-photo normalization and serving, credential documents, private file access, session/audio uploads and deletion. Trace each endpoint’s storage target and ownership checks in code. Several paths use Firebase Storage or a local fallback, and access patterns differ between photos and private documents.

Use Python 3.11 as in web CI. From `web/backend/`, install `requirements.txt` and `requirements-dev.txt` for tests, run `python -m pytest`, or target `app/test_*.py`. `app/conftest.py` and `pytest.ini` define test setup. Local API entry is `uvicorn app.main:app --reload --port 8000`. Compose and Render definitions are one level up.

Match tests to the area: `test_auth_endpoints.py`, `test_list_errors.py`, `test_appointments.py`, `test_uploads.py`, `test_field_encryption.py`, `test_security_and_integrations.py` and portal use-case tests under `app/`. The `scripts/` directory contains bootstrap, seed and migration utilities. Inspect the target Firebase project and flags before running a data-writing script. Use `.env.example` for configuration names.
