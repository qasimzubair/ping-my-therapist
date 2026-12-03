# Local development

Run commands from the Flutter repository root. Use the Flutter SDK and the dependency versions in `pubspec.lock`. Android builds use Android Studio's SDK and emulator, compile SDK 36, and the NDK version pinned in `android/app/build.gradle.kts`. Allow several gigabytes for the emulator and build caches. iOS simulator builds require Xcode, a simulator runtime, and CocoaPods.

`web/` and `wrapper/` are separate projects. Leave their files and Git state untouched and run development and cleanup commands only on the Flutter patient app. The local `all-screens/` directory, when present, is a historical source snapshot excluded from Flutter analysis.

## Local configuration

1. Copy `.env.example` to `.env` on a new checkout and use your authorized development configuration. Flutter includes the file as an asset. The active chat client reads `GROQ_API_KEY`. Live Spotify search uses `SPOTIFY_CLIENT_ID` and `SPOTIFY_CLIENT_SECRET`, and curated playlists are available as a fallback. Treat values bundled into the app as accessible to someone with the app binary.
2. Supply `android/app/google-services.json` for the Android Firebase app. The local Firebase configuration test compares it with `lib/firebase_options.dart` and checks the project alias in `.firebaserc`. Keep the native bundle IDs and generated Firebase options matched to the intended apps.
3. Run `flutter pub get` to resolve the locked dependencies and regenerate Flutter's local metadata.

## Run the app

Use `flutter devices` to find an already-running device and `flutter run -d <device-id>` to launch. On macOS with the Android SDK installed, `./scripts/run.sh` creates or boots the Medium Phone Android 35 AVD (`generic_phone`) and runs Flutter. The first boot and build can take a few minutes. The scripts use `ANDROID_HOME` when set and otherwise expect the SDK at `~/Library/Android/sdk`.

In VS Code install the Flutter extension, then use **Terminal → Run Task… → Start Medium Phone Emulator**. **Flutter Run (Android)** is the default build task. **F5** starts the emulator before launching the debugger. If the device picker only offers “Mac Designed for iPad”, start the emulator first.

## Validate

```sh
flutter analyze
flutter test
flutter test integration_test/registration_flow_test.dart -d <device-id>
flutter build apk --debug
flutter build ios --simulator --debug
```

Use `--no-pub` for repeat checks once the package configuration is up to date. On this memory-constrained machine, run `flutter analyze --no-pub` and `flutter test --no-pub --concurrency=1`. Run full native builds on a machine with sufficient resources.

Before live persistence or permission testing, verify which Firebase project the app points to and use disposable accounts. The existing unit, widget, and registration navigation tests cover local behavior. See the [persistence audit](persistence-audit.md) for device and portal scenarios.
