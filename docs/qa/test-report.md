# Ping My Therapist — QA Test Report (Patient App)

**Date:** 2026-12-06
**Scope:** Flutter patient application at repo root only. Therapist clinical
dashboard, admin dashboard, NLP auto-summary, and the server-side Early Warning
prediction engine live in separate repos (`web/`, `wrapper/`) and are **out of
scope** per `AGENTS.md`. Audit scope confirmed with the product owner:
**patient-app FRs only.**
**Flutter/Dart:** Flutter 3.29.3 (stable), Dart SDK `^3.7.2`. Target: Android 10+.
**Spec:** `docs/ping-my-therapist-srs.pdf` (v1.4). FR IDs below reference SRS §3.2 / features §3.1.

---

## 1. Executive Summary

The patient app implements every patient-facing functional requirement derived
from the SRS, and most carry automated test coverage. A test suite already
existed (20 files); this audit added 5 FR-mapped files (53 tests). **All 115
tests pass.** Overall line coverage is **43.7 %** (1933/4421); the uncovered
remainder is almost entirely UI widget bodies and Firestore I/O that cannot be
unit-tested without adding a mocking dependency (not permitted under the audit
constraints — see §5).

**Release readiness: conditionally ready for a prototype/beta.** No Critical or
Major functional defects were found in the implemented patient features. Key
risks are:

- **R1 (Major, scope):** FR-3.1.4 "Early Warning & Health Tracking" is only
  partially supported in the app — it collects **self-reported mood only**, no
  digital biomarkers (sleep, activity, heart rate). The prediction/alerting is
  server/therapist-side. This is consistent with the SRS "initial prototype"
  scope but means the headline EWS claim is not end-to-end in this repo.
- **R2 (Minor):** Dead code — a legacy RunPod chat path and an unused REST/`dio`
  layer remain in the tree (D-01, D-02). No runtime impact; cleanup recommended.
- **R3 (Minor):** Firestore-backed persistence (profile writes, appointment
  CRUD, chat/mood/journal writes, therapist link) has no automated tests; it is
  covered by the manual guide only.

No application source files were modified during this audit.

---

## 2. FR Traceability Matrix

Legend — **Impl:** Implemented / Partial / Missing / Unclear. **Auto tests:**
Yes (logic) / Partial / No.

| FR / Feature | Description | Impl | Evidence (file:symbol) | Auto tests | Test evidence |
|---|---|---|---|---|---|
| FR-3.2.1 | Registration & Authentication (email/pw, reset, validation) | Implemented | `features/account/email_password_screen.dart:54,77,114`; `login_screen.dart:49,101`; `core/auth/password_policy.dart:validateNewPassword`; `enter_info_screen.dart` | Yes (logic) | `fr_auth_password_test.dart` (7); `functional_requirements_test.dart` UC-01; `registration_keyboard_test.dart`; `onboarding_persistence_test.dart` |
| FR-3.2.2 | Chat with AI Companion (Moody, Groq, crisis/off-topic safety) | Implemented | `features/chat/moody_chatbot_service.dart:sendMessage`; `chatbot_screen.dart:26-27,304`; `chat_session_service.dart` | Yes (logic) | `fr_chat_moody_test.dart` (14); `moody_chatbot_service_test.dart`; `chat_persistence_test.dart` |
| FR-3.2.3 (journal) | Write Your Thoughts — guided diary | Implemented | `features/journal/journal_entry_screen.dart:65`; `journal_scratch_entry_screen.dart:64`; `journal_entry_order.dart` | Yes (logic) | `fr_coping_tools_test.dart` (journal); `journal_entries_test.dart`; `journal_save_persistence_test.dart` |
| FR-3.2.3 (breathing) | Coping tool: guided breathing | Implemented | `features/breathing/guided_breathing_screen.dart:BreathingExercise`; `breathing_exercises_screen.dart` | Yes (logic) | `fr_coping_tools_test.dart` (breathing); `breathing_exercises_test.dart` |
| FR-3.2.3 (mood) | Coping tool: mood check-in + tracker | Implemented | `features/mood/mood_checkin_screen.dart:88-108`; `mood_tracker_screen.dart:MoodCheckinEntry` | Yes (logic) | `fr_coping_tools_test.dart` (mood); `mood_tracker_test.dart`; `mood_checkin_navigation_test.dart` |
| FR-3.2.3 (music) | Coping tool: mood-based music (Spotify + fallback) | Implemented | `features/music/spotify_service.dart:getRecommendations,getFallbackForMoods` | Partial | `fr_music_test.dart` (9); `functional_requirements_test.dart` UC-05 — **fallback only; live Spotify search is manual** |
| FR-3.2.4 | Profile Management (patient + reflects in real time) | Implemented | `features/profile/edit_profile_screen.dart:101,110`; `profile_screen.dart:59,67` | No | Firestore-bound → manual (MT-PROF-*) |
| FR-3.2.6 | Browse Therapist Directory (verified only, specializations, slots) | Implemented | `features/appointments/appointment_service.dart:getVerifiedTherapists,TherapistInfo`; `appointment_screen.dart` | Partial | `fr_appointments_test.dart` (parsing/normalisation); `functional_requirements_test.dart` UC-07 — **Firestore query is manual** |
| FR-3.2.7 | Book Therapist Consultation (Pending status, dup guard) | Implemented | `appointment_service.dart:requestAppointment,hasPendingRequest,containsPendingAppointment,getMyAppointments` | Partial | `fr_appointments_test.dart`; `functional_requirements_test.dart` UC-07 — **write path is manual** |
| FR-3.1.4 | Early Warning & Health Tracking (digital biomarkers) | **Partial** | Mood self-report co-tagged to therapist via `core/data/patient_link_service.dart`; mood/journal payloads carry `therapistUid`. **No biomarker capture** (sleep/activity/HR) anywhere in `lib/` | No | — (see R1 / D-04) |
| — | FR-3.2.5 Auto-summary, 3.2.8 patient sorting/EWS prediction, 3.2.9 accept/reject, 3.2.10 admin approval, clinical dashboard | **Out of scope** | Not present in this repo; belong to therapist/admin portals (`web/`) | n/a | n/a |

### Non-functional (patient-app touchpoints)

| NFR | Status | Evidence / Note |
|---|---|---|
| 3.3.1 User-friendly UI | Implemented | Dedicated UI tests exist (`home_page_responsive_test.dart`, `wellness_ui_test.dart`); UX/device feel → manual |
| 3.3.2 Data security (AES-256 at rest, TLS 1.3, token) | Partial / external | Transport is HTTPS (Groq, Spotify, Firestore). Token store scaffold at `core/storage/secure_storage.dart` (see D-06). At-rest encryption + RBAC enforced by Firebase + `firestore.rules`, not app code → verify manually |
| 3.3.2 30-min session timeout | n/a (scope) | Specified for the **clinical dashboard** only |
| 3.3.4 Privacy / RBAC | External | Enforced by `firestore.rules`; not app logic |
| 3.3.5 Android 10+ compatibility | Unverified | Requires device/emulator run → manual (MT-COMPAT-*) |

---

## 3. Unit / Widget Test Results

Command: `flutter test --no-pub --coverage --concurrency=1`

- **Result: 115 passed, 0 failed.**
- Added by this audit: 5 files, 53 tests, all passing.
- Pre-existing suite: 15 files, remaining tests, all passing.

During development two assertions in `fr_coping_tools_test.dart` initially
failed. **Root cause was the test, not the app:** Firestore `Timestamp.toDate()`
returns a *local-zone* `DateTime`, so comparing it to `DateTime.utc(...)` failed
by the local UTC offset. Fixed the assertions to compare the same instant
(`.toUtc()`); **no app code was changed.**

### Coverage (FR source files)

| Source file | Line coverage |
|---|---|
| `features/journal/journal_entry_order.dart` | 100 % (9/9) |
| `core/auth/password_policy.dart` | 100 % (8/8) |
| `features/chat/moody_chatbot_service.dart` | 96.1 % (124/129) |
| `features/mood/mood_tracker_screen.dart` | 94.2 % (258/274) |
| `features/breathing/guided_breathing_screen.dart` | 93.9 % (371/395) |
| `features/appointments/appointment_service.dart` | 55.4 % (62/112) — Firestore methods untested |
| `core/router/app_router.dart` | 49.0 % (25/51) |
| `features/chat/chat_session_service.dart` | 24.3 % (17/70) — Firestore-bound |
| `features/music/spotify_service.dart` | 16.7 % (15/90) — const playlist data + live network path |
| `core/data/patient_link_service.dart` | 0 % (0/33) — Firestore-bound |
| `features/chat/user_data_service.dart` | 0 % (0/16) — Firestore-bound |

**Overall project line coverage: 43.7 % (1933/4421).**

---

## 4. Defect List

| ID | Sev | FR | Description | Evidence | Fix direction |
|---|---|---|---|---|---|
| D-01 | Minor | FR-3.2.2 | Dead legacy RunPod chat path. `callRunpodEndpoint` and its chain (`_systemPromptTemplate`, `_buildSystemPrompt`, `_formatChatHistory`) are never called; the live path is `MoodyChatbotService` (Groq). | `grep callRunpodEndpoint` → only within `features/chat/chatbot.dart:120`; no external caller | Remove the RunPod path (keep `ChatMessage`/`trimChatHistory`, which the Groq service uses), or wire it intentionally behind a flag |
| D-02 | Minor | — | Dead REST/`dio` infrastructure. `ApiClient`, `apiClientProvider`, `Env.apiBaseUrl` have zero usages. | `grep ApiClient\|apiBaseUrl\|Dio(` → only their own definitions | Delete `core/network/*` and `apiBaseUrl`, or adopt them |
| D-03 | Info | — | `Env.apiBaseUrl` returns placeholder `https://api.example.com` as a fallback — benign only because it is unused (ties to D-02). | `core/config/env.dart:9` | Remove with D-02 |
| D-04 | Major (scope) | FR-3.1.4 | No digital-biomarker collection in the patient app; EWS input is mood self-report only. The "predict a crisis before it happens" claim is not end-to-end in this repo. | No sleep/activity/HR capture anywhere in `lib/` | Confirm MVP scope; document that EWS depends on data not collected by this app (future: wearables, per SRS §2.4) |
| D-05 | Minor | FR-3.2.4/6/7 | Firestore-backed persistence has no automated tests (patient link 0 %, user data 0 %, chat session 24 %, appointment service 55 %). | Coverage table §3 | Add `fake_cloud_firestore` + `firebase_auth_mocks` dev-deps and service tests (a `pubspec.yaml` change, deliberately not made here) |
| D-06 | Unclear | 3.3.2 | `SecureStorage.writeToken/readToken` appears to be unused scaffolding; Firebase Auth manages its own session/token. Not verified end-to-end. | `core/storage/secure_storage.dart` | Verify whether a custom token is ever stored; if not, remove the scaffold |

No Critical defects. No functional (behaviour-breaking) defects in implemented
patient features.

---

## 5. Features Not Covered by Automated Tests (and why)

| Area | Why not automated | Covered by |
|---|---|---|
| Firestore reads/writes (profile, appointments CRUD, chat/mood/journal persistence, therapist link) | Services use `FirebaseFirestore.instance` directly (not injected); unit-testing them needs `fake_cloud_firestore`, a **dev-dependency this audit is not allowed to add** (would modify `pubspec.yaml`, a non-test file) | Manual guide MT-PROF, MT-APPT, MT-CHAT, MT-JOURNAL, MT-MOOD |
| Live Spotify search/auth | Requires real OAuth credentials + network | Manual guide MT-MUSIC; fallback path is unit-tested |
| Live Groq chat completion | Requires `GROQ_API_KEY` + network; deterministic logic (crisis/off-topic/scope/errors) is unit-tested with `MockClient` | Manual guide MT-CHAT |
| Firebase Auth flows (real sign-up/login/reset email) | Requires live Firebase project; password *policy* is unit-tested | Manual guide MT-AUTH |
| UI/UX, navigation feel, permissions, Android 10+ device behaviour, network-loss states | Device/emulator + human judgement | Manual guide (all MT-* with device steps) |
| RBAC / at-rest encryption (NFR 3.3.2/3.3.4) | Enforced by `firestore.rules` + Firebase, not app code | Manual guide MT-SEC + a separate rules audit |

---

## 6. Top Issues & Recommended Next Steps

1. **Decide FR-3.1.4 scope (R1/D-04).** Either descope EWS biomarkers from the
   prototype explicitly, or plan the data-collection work; today the app cannot
   feed the prediction engine beyond self-reported mood.
2. **Add Firestore service tests (D-05).** Introduce `fake_cloud_firestore` +
   `firebase_auth_mocks` as dev-deps and test the persistence layer — the
   largest coverage gap and the riskiest untested surface.
3. **Delete dead code (D-01, D-02, D-03).** Removes two misleading subsystems
   and an unused `RUNPOD_API_KEY`/base-URL.
4. **Run the manual guide on a real Android 10+ device** before release,
   especially MT-AUTH, MT-APPT, MT-CHAT (crisis flow) and MT-SEC.
5. **Commission a `firestore.rules` security review** for NFR 3.3.4 (patient
   can read only own data; therapist only linked patients).
