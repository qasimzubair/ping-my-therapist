# Ping My Therapist — Testing Report (Patient App)

**Date:** 2026-12-07
**Branch:** `ui/ux-polish` (merged up to `main` at `5c6745a`; PR #2).
**Scope:** Flutter patient application at repo root only. The therapist clinical dashboard, admin dashboard, NLP auto-summary, and the server-side Early Warning prediction engine live in separate projects (`web/`, `wrapper/`) and are **out of scope** per `AGENTS.md` — **patient-app functional requirements (FRs) only.**
**Flutter/Dart:** Flutter 3.29.3 (stable), framework revision `ea121f8859`. Dart SDK `^3.7.2`. Target: Android 10+.
**Spec:** `docs/ping-my-therapist-srs.pdf` — FR IDs reference SRS §3.2 / features §3.1.

This is the consolidated testing report. It folds together the automated unit/widget run, coverage, the FR-to-test mapping, and a summary of the manual test plan. Detailed companion docs: [`docs/qa/test-report.md`](docs/qa/test-report.md) (automated run) and [`docs/qa/manual-testing-guide.md`](docs/qa/manual-testing-guide.md) (step-by-step manual cases).

---

## 1. Executive Summary

| Metric | Result |
|---|---|
| Static analysis (`flutter analyze --no-pub`) | **No issues found** (9.0–9.2s) |
| Automated tests (`flutter test --no-pub --concurrency=1`) | **115 passed, 0 failed, 0 skipped** |
| Test files | 20 (15 pre-existing + 5 FR-mapped) |
| Overall line coverage | **43.5 %** (1932 / 4439 lines, 43 files) |
| Manual test cases defined | 24 (groups A–F) |

No Critical or Major functional defects were surfaced by the automated run. Static analysis is clean and every patient-FR test passes. Outstanding risk is the untested Firestore persistence layer (manual-guide coverage only) and large UI screens with near-zero line coverage — both are measurement gaps, not observed defects. **No application source files were modified to make tests pass.**

---

## 2. Environment & Commands

Machine is memory-constrained, so `--concurrency=1` is used per `AGENTS.md`. Flutter on PATH at `/Users/saifahmed/development/flutter/bin`.

```sh
flutter analyze --no-pub
# → Analyzing Ping My Therapist...
# → No issues found! (ran in 9.0s)

flutter test --no-pub --concurrency=1 --coverage
# → +115: All tests passed
```

Coverage is read from `coverage/lcov.info` (`LH` / `LF` sums).

---

## 3. Automated Test Results

**`+115: All tests passed`** — 0 failures, 0 skips.

### Tests per file

| Tests | File | Area |
|---|---|---|
| 14 | `test/fr_chat_moody_test.dart` | FR — Moody AI companion |
| 13 | `test/fr_coping_tools_test.dart` | FR — journal / mood / breathing |
| 10 | `test/fr_appointments_test.dart` | FR — directory & booking |
| 9 | `test/wellness_ui_test.dart` | Wellness UI widgets |
| 9 | `test/moody_chatbot_service_test.dart` | Moody service / safety |
| 9 | `test/fr_music_test.dart` | FR — music & Spotify fallback |
| 8 | `test/functional_requirements_test.dart` | Cross-FR smoke |
| 7 | `test/fr_auth_password_test.dart` | FR — auth & password policy |
| 7 | `test/breathing_exercises_test.dart` | Breathing exercise timing |
| 4 | `test/mood_tracker_test.dart` | Mood tracker |
| 4 | `test/mood_checkin_navigation_test.dart` | Mood check-in navigation |
| 3 | `test/registration_keyboard_test.dart` | Registration keyboard handling |
| 3 | `test/home_page_responsive_test.dart` | Home tabs / responsiveness |
| 3 | `test/app_router_test.dart` | Router / signed-out redirect |
| 2 | `test/journal_save_persistence_test.dart` | Journal save copy / persistence |
| 2 | `test/journal_entries_test.dart` | Journal entry ordering |
| 2 | `test/firebase_configuration_test.dart` | Firebase options wiring |
| 2 | `test/chat_persistence_test.dart` | Chat session persistence |
| 1 | `test/widget_test.dart` | App smoke |
| 1 | `test/onboarding_persistence_test.dart` | Onboarding progress |

The FR-mapped suite is the 5 `fr_*` files (53 tests): chat 14 + coping 13 + appointments 10 + music 9 + auth 7 = **53**.

---

## 4. FR → Test Mapping

| FR (SRS §3.2) | Feature | Automated coverage |
|---|---|---|
| FR-3.2.1 | Registration & Authentication | `fr_auth_password_test`, `registration_keyboard_test`, `app_router_test`, `functional_requirements_test` |
| FR-3.2.2 | Chat with AI companion (Moody) | `fr_chat_moody_test`, `moody_chatbot_service_test`, `chat_persistence_test` |
| FR-3.2.3 | Write thoughts & coping tools (journal, mood, breathing) | `fr_coping_tools_test`, `journal_*_test`, `mood_*_test`, `breathing_exercises_test` |
| FR-3.2.3 | Mood-based music | `fr_music_test` |
| FR-3.2.4 | Profile management | `functional_requirements_test`, `wellness_ui_test` (Firestore writes: manual only) |
| FR-3.2.6 / 3.2.7 | Browse directory & book consultation | `fr_appointments_test` (Firestore CRUD: manual only) |

---

## 5. Coverage

**Overall: 43.5 % line coverage (1932 / 4439), 43 instrumented files.**

The uncovered remainder is almost entirely **UI widget bodies and Firestore I/O** that cannot be unit-tested without a Firebase/Firestore mocking dependency (not added — no dependency or app-code changes were made for this run). Lowest-coverage files are large stateful screens and Firestore-backed services; highest coverage is on pure logic, layout helpers, and well-isolated widgets.

### Per file (ascending)

| Coverage | Lines | File |
|---|---|---|
| 0.0 % | 0/16 | `lib/features/chat/user_data_service.dart` |
| 0.0 % | 0/33 | `lib/core/data/patient_link_service.dart` |
| 0.0 % | 0/49 | `lib/features/onboarding/onboarding_q3_screen.dart` |
| 0.0 % | 0/57 | `lib/features/onboarding/onboarding_q2_screen.dart` |
| 0.0 % | 0/62 | `lib/features/chat/chat_sidebar.dart` |
| 0.0 % | 0/9 | `lib/firebase_options.dart` |
| 0.5 % | 3/556 | `lib/features/appointments/appointment_screen.dart` |
| 0.7 % | 2/270 | `lib/features/chat/chatbot_screen.dart` |
| 0.7 % | 2/287 | `lib/features/music/music_recommendation_screen.dart` |
| 0.8 % | 1/118 | `lib/features/profile/edit_profile_screen.dart` |
| 0.8 % | 1/122 | `lib/features/account/login_screen.dart` |
| 1.0 % | 1/102 | `lib/features/profile/profile_screen.dart` |
| 1.8 % | 1/56 | `lib/features/onboarding/onboarding_q1_screen.dart` |
| 2.3 % | 2/86 | `lib/features/journal/saved_prompts_screen.dart` |
| 7.9 % | 5/63 | `lib/features/chat/chatbot.dart` |
| 16.7 % | 15/90 | `lib/features/music/spotify_service.dart` |
| 24.3 % | 17/70 | `lib/features/chat/chat_session_service.dart` |
| 33.8 % | 118/349 | `lib/features/mood/name_what_you_feel_screen.dart` |
| 36.7 % | 11/30 | `lib/theme/app_text_styles.dart` |
| 49.0 % | 25/51 | `lib/core/router/app_router.dart` |
| 55.4 % | 62/112 | `lib/features/appointments/appointment_service.dart` |
| 56.8 % | 21/37 | `lib/features/account/splash_screen.dart` |
| 67.7 % | 90/133 | `lib/features/account/email_password_screen.dart` |
| 67.9 % | 36/53 | `lib/features/onboarding/onboarding_success_screen.dart` |
| 70.5 % | 31/44 | `lib/features/journal/journal_entry_screen.dart` |
| 72.1 % | 31/43 | `lib/features/journal/journal_scratch_entry_screen.dart` |
| 80.0 % | 8/10 | `lib/widgets/custom_back_button.dart` |
| 85.2 % | 69/81 | `lib/features/mood/mood_checkin_screen.dart` |
| 88.8 % | 151/170 | `lib/features/home/home_page.dart` |
| 93.2 % | 68/73 | `lib/features/journal/journaling_screen.dart` |
| 93.9 % | 371/395 | `lib/features/breathing/guided_breathing_screen.dart` |
| 94.2 % | 258/274 | `lib/features/mood/mood_tracker_screen.dart` |
| 96.1 % | 124/129 | `lib/features/chat/moody_chatbot_service.dart` |
| 98.7 % | 75/76 | `lib/features/account/enter_info_screen.dart` |
| 100.0 % | — | `app.dart`, `password_policy.dart`, `journal_entry_order.dart`, `signup_login_screen.dart`, `app_theme.dart`, `journal_editor_layout.dart`, `pullable_section_header.dart`, `stretchy_section_page.dart`, `breathing_exercises_screen.dart` |

---

## 6. Manual Testing Plan

24 manual cases cover the paths that need live services (Firebase Auth, Cloud Firestore, Groq, Spotify) and therefore sit outside the automated unit scope. Full steps are in [`docs/qa/manual-testing-guide.md`](docs/qa/manual-testing-guide.md).

| Group | FR | Cases |
|---|---|---|
| A | FR-3.2.1 Registration & Auth | MT-AUTH-01…06 (happy path, password policy, duplicate email, invalid login, forgot password, signed-out redirect) |
| B | FR-3.2.2 Chat with Moody | MT-CHAT-01…05 (supportive chat, **crisis safety — critical**, off-topic refusal, missing key/offline, history & sessions) |
| C | FR-3.2.3 Coping tools | MT-JOURNAL-01, MT-MOOD-01, MT-BREATHE-01, MT-MUSIC-01/02 (journal persist, mood tracker, breathing timing, Spotify + fallback) |
| D | FR-3.2.4 Profile | MT-PROF-01/02 (edit & persist, validation) |
| E | FR-3.2.6 / 3.2.7 Directory & booking | MT-APPT-01…04 (verified-only directory, book, duplicate-request guard, mixed-source availability) |
| F | Non-functional | MT-SEC-01, MT-COMPAT-01, MT-NET-01, MT-UX-01 (transport/access, Android 10+, degraded network, navigation & back) |

---

## 7. Release Readiness

**Conditionally ready for prototype/beta.** Static analysis is clean and every automated patient-FR test passes. Residual risk:

- **Firestore persistence** (profile writes, appointment CRUD, chat/mood/journal writes, patient–therapist link) has no automated tests; covered by the manual guide only.
- **Large UI screens** (`appointment_screen`, `chatbot_screen`, `music_recommendation_screen`) have near-zero line coverage — a measurement gap, exercised by manual cases.
- **Moody crisis safety** (MT-CHAT-02) is marked critical and must be verified manually against live Groq before any wider release.
