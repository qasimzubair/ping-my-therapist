# Ping My Therapist

Read this file and any applicable nested agent instructions before modifying the project. Update this file and [the reading guide](docs/CODEBASE_GUIDE.md) when entry points, architecture, dependencies, data contracts, or development commands change.

Use the [agent context index](docs/agent-context/README.md) to find the brief for your task. Read the source and tests it points to. When changing a shared contract, check the brief and implementation for each affected project.

## Project and layout

Ping My Therapist is the Flutter patient app for mood check-ins, journaling, guided breathing, music, a supportive chat companion, and therapist appointments. The app uses Dart, Material, Riverpod, GoRouter, Firebase Auth and Cloud Firestore. Moody chat calls Groq over HTTP. Music uses Spotify search and curated fallback playlists.

- `lib/main.dart` loads `.env`, initializes Firebase using `firebase_options.dart`, and starts `MyApp` inside a Riverpod `ProviderScope`.
- `lib/app.dart` applies the theme and watches `goRouterProvider`. `lib/core/router/` defines routes and the signed-out redirect. Splash and login check onboarding completion. `lib/features/home/home_page.dart` owns the four main tabs.
- `lib/features/` groups screens, feature widgets, and services by account, onboarding, home, profile, mood, journal, breathing, chat, music, and appointments. Most screen state is local. Shared routing, password policy, and the patient–therapist link reader live in `lib/core/`. Shared layout widgets and theme tokens live in `lib/widgets/` and `lib/theme/`.
- `assets/` contains bundled media and fonts. `android/` and `ios/` contain native hosts. Firebase CLI configuration is at the root and deployable functions live in `functions/`.
- `test/` contains unit and widget tests. `integration_test/` contains a device-based registration navigation test.

## Project boundaries

`web/` and `wrapper/` are separate projects. Flutter agents must leave their files, directories, and Git state untouched. Scope staging, cleanup, and tool commands to the patient app. Preserve the standalone Figma prototype in `Redesign Existing Screens/` and other independently maintained projects.

## Working conventions

- Use existing feature folders, `snake_case.dart` filenames, and `package:ping_my_therapist/…` imports. Keep feature-specific code with its feature and reuse shared widgets and helpers when they fit. Local `StatefulWidget` state and Firestore streams are established patterns.
- Preserve route paths, signed-out redirects, tab indices and back behavior, onboarding progress, form validation, and exercise timing. Use `RouteNames` for app routes and follow the owning feature's existing navigation pattern for its internal steps.
- Preserve Firestore collection names, identity fields, legacy record parsing, and awaited writes with retry behavior. Check `firestore.rules` and portal contracts when changing shared data. Preserve Moody's safety handling, chat history, and the Spotify fallback.
- Keep Firebase options, native app IDs, plugin registration, asset paths, and font aliases in sync with their consumers. Keep local credentials out of commits and logs. Deploy rules or functions only with explicit authorization.

## Commands

Run from the repository root after local setup.

```sh
flutter pub get
flutter run -d <device-id>
./scripts/run.sh
flutter analyze
flutter test
flutter test integration_test/registration_flow_test.dart -d <device-id>
flutter build apk --debug
flutter build ios --simulator --debug
```

On this memory-constrained machine, use `flutter analyze --no-pub` and `flutter test --no-pub --concurrency=1` for local verification. Run a full native build on a machine with sufficient resources.

See [development setup](docs/DEVELOPMENT.md) for prerequisites and VS Code tasks, [the reading guide](docs/CODEBASE_GUIDE.md) for feature entry points, and [the persistence audit](docs/persistence-audit.md) for storage contracts and live checks.
