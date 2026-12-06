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

## Tests per File

| Tests | File |
|---|---|
| 14 | `test/fr_chat_moody_test.dart` |
| 13 | `test/fr_coping_tools_test.dart` |
| 10 | `test/fr_appointments_test.dart` |
| 9 | `test/wellness_ui_test.dart` |
| 9 | `test/moody_chatbot_service_test.dart` |
| 9 | `test/fr_music_test.dart` |
| 8 | `test/functional_requirements_test.dart` |
| 7 | `test/fr_auth_password_test.dart` |
| 7 | `test/breathing_exercises_test.dart` |
| 4 | `test/mood_tracker_test.dart` |
| 4 | `test/mood_checkin_navigation_test.dart` |
| 3 | `test/registration_keyboard_test.dart` |
| 3 | `test/home_page_responsive_test.dart` |
| 3 | `test/app_router_test.dart` |
| 2 | `test/journal_save_persistence_test.dart` |
| 2 | `test/journal_entries_test.dart` |
| 2 | `test/firebase_configuration_test.dart` |
| 2 | `test/chat_persistence_test.dart` |
| 1 | `test/widget_test.dart` |
| 1 | `test/onboarding_persistence_test.dart` |

**Total: `+115: All tests passed`** (0 failed, 0 skipped).
