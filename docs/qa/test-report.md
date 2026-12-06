# Ping My Therapist — QA Unit Test Report (Patient App)

**Date:** 2026-12-07
**Branch:** `ui/ux-polish` (off `main`), with working-tree UI/UX polish changes present (uncommitted).
**Scope:** Flutter patient application at repo root only. Therapist clinical dashboard, admin dashboard, NLP auto-summary, and the server-side Early Warning prediction engine live in separate projects (`web/`, `wrapper/`) and are **out of scope** per `AGENTS.md` — **patient-app FRs only.**
**Flutter/Dart:** Flutter 3.29.3 (stable), framework revision `ea121f8859`. Dart SDK `^3.7.2`.
**Spec:** `docs/ping-my-therapist-srs.pdf` — FR IDs reference SRS §3.2 / features §3.1.

---

## 1. Executive Summary

Complete unit + widget test run against the current `ui/ux-polish` branch state (including the uncommitted UI/UX polish edits to account, appointment, chat, journal, mood, music, profile, onboarding screens and the theme).

- **Static analysis:** `flutter analyze --no-pub` → **No issues found** (ran 9.0s).
- **Tests:** `flutter test --no-pub --concurrency=1 --coverage` → **115 passed, 0 failed, 0 skipped** (`+115: All tests passed`).
- **Coverage:** **43.5 % line coverage (1932 / 4439 lines)** across 43 instrumented files.

The FR-mapped suite (5 files, 53 tests) was pulled from branch `qa/tests-and-dead-code-cleanup` onto this working tree and run against the polished app code. All FR tests pass — the UI/UX copy changes on this branch (friendlier journal/auth error messages, snackbar/toast handling, appointment tab cross-fade) did **not** break any functional-requirement assertion.

**No application source files were modified for this run.** The two `journal_save_persistence_test.dart` assertions already updated on this branch (to match the new friendly copy) were left as-is.

---

## 2. Commands Run (verbatim)

```sh
flutter analyze --no-pub
# → Analyzing Ping My Therapist...
# → No issues found! (ran in 9.0s)

flutter test --no-pub --concurrency=1 --coverage
# → +115: All tests passed
```

Machine: memory-constrained (`--concurrency=1` per `AGENTS.md`). Flutter on PATH at `/Users/saifahmed/development/flutter/bin`.

---

## 3. Results

| Metric | Value |
|---|---|
| Static analysis issues | 0 |
| Test files | 20 (15 pre-existing on branch + 5 FR-mapped pulled from `qa/tests-and-dead-code-cleanup`) |
| Tests passed | **115** |
| Tests failed | **0** |
| Tests skipped | **0** |
| Overall line coverage | **43.5 %** (1932 / 4439) |
| Instrumented files | 43 |

### Test files executed
`app_router_test`, `breathing_exercises_test`, `chat_persistence_test`, `firebase_configuration_test`, `functional_requirements_test`, `home_page_responsive_test`, `journal_entries_test`, `journal_save_persistence_test`, `mood_checkin_navigation_test`, `mood_tracker_test`, `moody_chatbot_service_test`, `onboarding_persistence_test`, `registration_keyboard_test`, `wellness_ui_test`, `widget_test`, and the FR suite: `fr_appointments_test`, `fr_auth_password_test`, `fr_chat_moody_test`, `fr_coping_tools_test`, `fr_music_test`.

### Failures
None.

---

## 4. Coverage Detail (per file, ascending)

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

## 5. Coverage Gaps & Notes

The uncovered remainder is almost entirely **UI widget bodies and Firestore I/O** that cannot be unit-tested without a Firebase/Firestore mocking dependency (not added — no app code or dependency changes were made for this run). The lowest-coverage files are large stateful screens (`appointment_screen`, `chatbot_screen`, `music_recommendation_screen`) and Firestore-backed services (`patient_link_service`, `user_data_service`, `chat_session_service`), consistent with the project's established pattern of local widget state + live Firestore streams. These paths are exercised by the manual testing guide, not by automated unit tests.

Coverage here (43.5 %, 1932/4439) is marginally below the figure recorded on `qa/tests-and-dead-code-cleanup` (43.7 %, 1933/4421); the difference reflects the extra/edited lines in the UI/UX polish screens on this branch, not a regression in test behaviour.

---

## 6. Release Readiness

**No Critical or Major functional defects surfaced by this run.** Static analysis is clean and every automated patient-FR test passes against the polished branch. Outstanding risk remains the untested Firestore persistence layer (manual-guide coverage only) and the large UI screens with near-zero line coverage — both are measurement gaps, not observed defects.
