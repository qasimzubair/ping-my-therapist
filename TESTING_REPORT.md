# Ping My Therapist — Testing Report (Patient App)

**Date:** 2026-12-07
**Branch:** `ui/ux-polish`
**Scope:** Flutter patient application at repo root only (patient-app FRs).
**Flutter/Dart:** Flutter 3.29.3 (stable), Dart SDK `^3.7.2`.

---

## Results

| Metric | Result |
|---|---|
| Static analysis (`flutter analyze --no-pub`) | **No issues found** |
| Automated tests (`flutter test --no-pub --concurrency=1`) | **115 passed, 0 failed, 0 skipped** |
| Test files | 20 |
| Line coverage | **43.5 %** (1932 / 4439 lines) |

No application source files were modified to make tests pass.

---

## Commands & Output

```sh
flutter analyze --no-pub
# → No issues found! (ran in 9.0s)

flutter test --no-pub --concurrency=1 --coverage
# → +115: All tests passed
```

---

## Test Files — What Each Checks & Result

| File | Tests | What it checks | Result |
|---|---|---|---|
| `test/fr_chat_moody_test.dart` | 14 | FR-3.2.2 Moody input validation, missing GROQ key config error, safety handling | ✅ pass |
| `test/fr_coping_tools_test.dart` | 13 | FR-3.2.3 guided-breathing cycle timing (Box 4-4-4-4, 4-7-8, etc.) | ✅ pass |
| `test/fr_appointments_test.dart` | 10 | FR-3.2.6 `TherapistInfo.fromMap` defaults and availability normalisation | ✅ pass |
| `test/wellness_ui_test.dart` | 9 | Section-header heights, stretch/spring behaviour, chat header spacing | ✅ pass |
| `test/moody_chatbot_service_test.dart` | 9 | Trivia redirected without Groq; off-topic / unstructured output never shown | ✅ pass |
| `test/fr_music_test.dart` | 9 | Every mood label has a curated fallback playlist; mood-match precedence | ✅ pass |
| `test/functional_requirements_test.dart` | 8 | UC-01 registration password policy against every SRS rule | ✅ pass |
| `test/fr_auth_password_test.dart` | 7 | FR-3.2.1 password policy boundaries (8-char min, 7-char reject) | ✅ pass |
| `test/breathing_exercises_test.dart` | 7 | Each exercise has complete guidance; timings match displayed duration | ✅ pass |
| `test/mood_tracker_test.dart` | 4 | Mood-record normalisation, tracker UI, four stable navbar tabs | ✅ pass |
| `test/mood_checkin_navigation_test.dart` | 4 | Back arrow / Android back return to tracker; safe direct-open destination | ✅ pass |
| `test/registration_keyboard_test.dart` | 3 | Registration validates details and rejects weak passwords pre-Firebase | ✅ pass |
| `test/home_page_responsive_test.dart` | 3 | Home cards fit narrow/wide phones; header stretch; mood card + back | ✅ pass |
| `test/app_router_test.dart` | 3 | Routes registered once; account entry routing; signed-out redirect | ✅ pass |
| `test/journal_save_persistence_test.dart` | 2 | Journal keeps unsaved text, retries once, blocks concurrent save | ✅ pass |
| `test/journal_entries_test.dart` | 2 | Invalid/missing timestamps don't crash saved-entry loading | ✅ pass |
| `test/firebase_configuration_test.dart` | 2 | Firebase CLI config points to the same project as the Android app | ✅ pass |
| `test/chat_persistence_test.dart` | 2 | Chat message survives Firestore serialization; session order preserved | ✅ pass |
| `test/widget_test.dart` | 1 | App boots to the onboarding splash screen | ✅ pass |
| `test/onboarding_persistence_test.dart` | 1 | Onboarding blocks completion until answers are saved | ✅ pass |

**Total: `+115: All tests passed`** (0 failed, 0 skipped).
