# Flutter app and account

Paths are relative to the Flutter repository root. For feature behavior see [Flutter features](mobile-features.md). For shared record changes see [Firebase contracts](firebase-contracts.md).

| Area | Read first | Behavior to preserve |
| --- | --- | --- |
| Startup | `lib/main.dart`, `lib/app.dart`, `pubspec.yaml` | Load dotenv, initialize Firebase, mount Riverpod `ProviderScope`, and use the Material theme and `goRouterProvider`. |
| Routing | `lib/core/router/route_names.dart`, `app_router.dart` in the same folder | Starts at splash. Signed-out access to protected routes goes to signup. App destinations use GoRouter. Credentials, later onboarding questions, journal editing and guided exercise steps use local Navigator pushes. |
| Home | `lib/features/home/home_page.dart` | Home, Tracker, Exercises and Profile use indices 0–3, lazy mounting and an `IndexedStack`. The `tab` query picks the initial tab. Back from another tab selects Home. `/mood` redirects to `/home?tab=tracker`. |
| Auth | `lib/features/account/`, `lib/core/auth/password_policy.dart` | Splash and login check the onboarding response document. Registration validates details before credentials, then creates the Auth account and separately saves the profile. Retry the profile write without recreating the account. |
| Onboarding | `lib/features/onboarding/` | Three questions pass answers forward in memory. Success batches the response and profile completion flag and waits for persistence. The continuation enters the tracker. |
| Profile | `lib/features/profile/` | Profile reads Auth and `users/{uid}`. Edits merge fields and email changes require verification. Sign-out returns to the account entry route. |
| UI and native | `lib/theme/`, `lib/widgets/`, `pubspec.yaml`, `android/app/build.gradle.kts`, `ios/Runner/Info.plist` | Reuse typography/color tokens and pullable/stretchy headers. Check declared asset paths, font aliases, native app IDs and Firebase registration together. |

Local commands are in [development setup](../DEVELOPMENT.md). Use `flutter analyze --no-pub` and `flutter test --no-pub --concurrency=1` after dependency setup. Target `app_router_test.dart`, `home_page_responsive_test.dart`, `registration_keyboard_test.dart`, `onboarding_persistence_test.dart`, or `firebase_configuration_test.dart` in `test/`. The device-based registration test covers the transition from details to credentials.

Most feature state lives in widgets and Firestore streams. The existing Dio, preferences and secure-storage adapters under `lib/core/` have no active feature entry point in this snapshot. Production Firebase options and local native configuration are paired. Read `.env.example` for configuration names and keep credential values out of context files.
