# Shared Firebase contracts

Flutter writes through the Firebase client SDK. Portal writes usually go through FastAPI and Firebase Admin. Review both rule and backend authorization paths for shared changes. Start with `firestore.rules`, `web/backend/app/models.py`, and the owning files below.

## Identity and appointments

- `users/{uid}` uses the mobile Firebase Auth UID. `patients/{id}` uses a portal document ID, with `therapistUid` for ownership and `firebaseUid` for the linked mobile account. Linking resolves the portal patient email through Firebase Auth in `web/backend/app/api/patients.py`. The DAO batches `patients/{id}.firebaseUid` and `users/{uid}.therapistUid`. It conditionally clears the previous mobile assignment on relink or unlink.
- `appointments.patientId` identifies the mobile Firebase Auth UID in current shared records. Portal creation accepts a portal ID, requires it to be linked, and stores that ID as `portalPatientId`. The portal DAO enriches legacy/mobile rows for patient display. Trace `web/backend/app/api/appointments.py`, appointment methods in `web/backend/app/db.py` and `lib/features/appointments/appointment_service.dart`.
- Mobile creates pending requests with `therapistUid` and streams My Bookings by `patientId`. Preserve existing status mapping, date handling for Firestore timestamps and portal ISO values, and availability normalization for canonical and legacy records. Verified therapist discovery reads `therapists`; portal access changes start in `web/backend/app/api/auth.py`.

## Patient activity

| Record | Fields and readers |
| --- | --- |
| `onboarding_responses/{uid}` | `uid`, `answers`, `timestamp`. Onboarding batches this with `users/{uid}.onboarding_complete`. Splash and login check that the response exists. |
| `mood_checkins` | `userId`, `moods`, `timestamp`, optional `therapistUid`. The detailed flow also writes `displayMood`, `moodScale`, `emotions`, `factors`, `source`, and optional `note`. Tracker and music read patient records. The portal’s `moodEntries` stores therapist-entered observations. |
| `journal_entries` | `userId`, `entry`, `prompt`, `timestamp`, optional `therapistUid`. Flutter saved entries and the portal mobile-activity DAO read by patient UID. |
| `chat_sessions` | `userId`, `sessionId`, timestamps and inline `messages` with IDs, timestamps, roles and content. The Flutter service owns serialization and history. Client rules preserve ownership on updates and allow owner deletion. |

Mood and journal writers use `lib/core/data/patient_link_service.dart` for the optional therapist field. The rules for linked therapist reads consult the patient’s current `users/{uid}.therapistUid`. The portal activity endpoint resolves the linked mobile UID and uses backend ownership checks. Preserve compatibility with already stored records and await writes before reporting success.

Regression entry points are `test/functional_requirements_test.dart`, `web/lib/portal-contracts.test.ts`, `web/backend/app/test_appointments.py` and `web/backend/app/test_web_portal_use_cases.py`. See the [persistence audit](../persistence-audit.md) for device and linked portal checks.
