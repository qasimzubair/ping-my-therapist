# Codebase audit and organization

The Flutter code was grouped by feature using 45 file moves and import updates. The audit compared all 83 Dart files under `lib/`, `test/`, and `integration_test/` against the pre-change working tree. Every difference in Dart source is an import path update or a file move. The 20 existing Dart edits and the existing `.metadata` edit were preserved. GitHub checkpoint `61d16a6` records that state before cleanup. Subsequent changes removed verified unused files and updated documentation.

## Directory structure

```text
.
├── AGENTS.md
├── README.md
├── lib/
│   ├── main.dart, app.dart, firebase_options.dart
│   ├── core/           auth, config, data, network, router, storage
│   ├── features/       account, appointments, breathing, chat, home, journal,
│   │                   mood, music, onboarding, profile
│   ├── theme/
│   └── widgets/        shared layout and navigation widgets
├── assets/             bundled SVGs, images, GIFs, and fonts
├── android/ and ios/   native Flutter hosts
├── functions/          Firebase callable implementation
├── docs/               setup, reading guide, requirements, and audits
├── scripts/ and .vscode/
├── test/ and integration_test/
└── Redesign Existing Screens/  Figma Make prototype
```

Feature-specific UI and services moved out of the top-level `screens/` and `services/` folders. Journal-specific layout and sorting are with the journal editors. The patient–therapist link reader is shared by mood and journal and lives in `lib/core/data/`. The credentials and onboarding completion filenames now identify their flows. `analysis_options.yaml` excludes the retained, ignored `all-screens/` historical snapshot. `web/` and `wrapper/` are separate projects. Flutter agents must leave their files and Git state untouched.

The original root run instructions now live in [DEVELOPMENT.md](DEVELOPMENT.md). The root README serves as the repository index. [AGENTS.md](../AGENTS.md) records agent conventions and [CODEBASE_GUIDE.md](CODEBASE_GUIDE.md) follows the implementation by feature. The SRS and persistence audits remain available, with the renamed credentials file reflected in the SRS audit. The prototype's setup, attributions, and Figma guidelines stay with the standalone prototype. The iOS image set retains its scaffold README alongside the launch assets.

## Confirmed Unnecessary and removed

| Item | Verification |
| --- | --- |
| `lib/features/home/home_screen.dart` | Placeholder home scaffold. The router and tests use `HomePage`. |
| `lib/features/breathing/box_breathing_walkthrough.dart` and `box_breathing_step_screen.dart` | The step screen was reachable only from the old walkthrough. The route and Exercises tab enter the guided catalog, which includes Box Breathing. |
| `lib/features/account/signup_screen.dart` and seven account widget files | The account route instantiates `SignupLoginScreen`. No surviving imports reference `moodie_back_button.dart`, `moodie_primary_button.dart`, `moodie_text_field.dart`, `onboarding_illustrations.dart`, `onboarding_scaffold.dart`, `option_tile.dart`, or `step_progress_bar.dart`. |
| `lib/core/device/device_config.dart` and `lib/core/layout/device_layout.dart` | The obsolete account widgets were the only callers of the layout helper. The layout helper was the only caller of the device config. The scripts retain their own emulator configuration. Both directories were empty after removing the helpers. |
| `lib/features/.gitkeep` | The folder now contains feature sources. |
| Local `all-assets/` | All 144 asset files matched the same paths under `assets/` byte for byte at deletion time. The redundant directory and its three Finder metadata files were removed. |
| Local `.DS_Store` files and `custom_lint.log` | Seven Finder files in the Flutter workspace and one diagnostic log were removed. The Finder files were absent from the checked APK. |

## Potentially Unnecessary and retained

| Item | Evidence and reason to retain |
| --- | --- |
| Local `all-screens/` | The snapshot is outside the app and test import graph. Of its 35 Dart files, 33 lack a byte-identical match in the tracked Flutter source history. It preserves historical source. |
| Local `build/` and `coverage/` | The existing debug APK, build cache, and historical coverage report can support development and provide validation evidence. |
| `lib/core/config/env.dart`, `network/{api_client,api_client_provider}.dart`, and `storage/{preferences,preferences_provider,secure_storage,secure_storage_provider}.dart` | The seven adapters have no current app or test entry path. They are retained pending a decision on the API and local storage wiring. Removing storage dependencies could affect native plugin registration. |
| Legacy RunPod request path in `lib/features/chat/chatbot.dart` | The active chat screen uses `MoodyChatbotService` for responses. The legacy RunPod call and onboarding context builder lack active callers. The same file still provides `ChatMessage`, history trimming, and the profile greeting lookup, which uses `UserDataService`. Keep the legacy integration pending confirmation that it is retired. |
| `watchTherapistUid`, `setTherapistUid`, and `clearTherapistUid` in `PatientLinkService` | Current Flutter writes use the lookup method. The other methods may be part of a portal or invitation contract. |
| `dio`, `shared_preferences`, `flutter_secure_storage`, `cupertino_icons`, and `google_fonts` | The first three support the retained adapters. No direct app references were found for the icon and Google Fonts declarations. Package removal could change native registration or bundling. |
| `scripts/run_pixel_9.sh`, `scripts/start_pixel_9_emulator.sh` and `scripts/fix_gradle.sh` | The Pixel scripts support a manually configured AVD and stop other simulators. The repair script is a manual cache recovery aid for the pinned Gradle version. |
| `release_apk/` | Preserved as a local release archive. |
| `Redesign Existing Screens/` | Preserved as a standalone Vite prototype and Figma export, including alternate design versions and attributions. |
| Assets listed below | Paths were checked against app and test imports, asset declarations, native catalogs, and dynamic navigation icon construction. Some remain bundled by directory, and the design sources were retained. |

### Asset candidates

The paths below are relative to `assets/`. The subfolders in this list are scoped to the named files unless an entire directory is listed.

- `emojis/positive/` — `Winking face.svg`, `grateful.png`, `happy.png`.
- `emojis/stressed/` — `Tired face.svg`.
- `emojis/vibes/` — `Partying face.svg`, `hilarious.png`, `hilarious.svg`.
- `fonts/Playpen/` and `fonts/General Sans/GeneralSans-{ExtralightItalic,LightItalic}.otf` — absent from the font manifest declarations.
- `icons/` — `app_icon.svg`, `arrow-arc-left.svg`, `arrow-arc-right.svg`, `arrow-down-left.svg`, `arrow-down-right.svg`, `arrow-down.svg`, `arrow-right.svg`, `arrow-up-left.svg`, `arrow-up-right.svg`, `arrow-up.svg`, `back_arrow.svg`, `bell-ringing.svg`, `book-bookmark.svg`, `check-circle.svg`, `check-fat.svg`, `check.svg`, `checkmark.svg`, `finish_arrow.svg`, `heart.svg`, `history.svg`, `house.svg`, `icon-apple.png`, `icon-github.png`, `icon-google.png`, `info.svg`, `info_circle.svg`, `medal.svg`, `next_arrow.svg`, `pencil-simple-line.svg`, `question-light.svg`, `save.svg`, `star-four-light.svg`, `star-light.svg`, and `user-circle.svg`. The back arrow and checkmark were referenced by the removed account widgets.
- `images/` — `Meditation-pana.svg`, `ai-bot.svg`, `chat-bot.svg`, `empty-state-journal.svg`, `error-state.svg`, `expand.svg`, `img1.png` through `img4.png`, `nature-benefits.svg`, `relaxing-at-home.svg`, `self-confidence.svg`, and the four SVGs in `illustrations/`. `Meditation-pana.svg` and `nature-benefits.svg` were referenced by the removed breathing walkthrough. The four nested SVGs were referenced by the removed account widgets and are absent from the checked APK asset inventory.

## Required

- Keep the active Flutter entry points, route constants and route targets, shared UI, test fixtures and seams, declared fonts and their aliases, and all assets loaded by current screens. All eight `assets/icons/nav-icons/` files are referenced via interpolated paths in `HomePage`.
- Keep the native Android manifests, activity, resources, Gradle configuration and wrapper, and iOS project, Runner, launch storyboard, app icons, asset catalogs and CocoaPods configuration. Generated registration files and Flutter config are build inputs. Build tools regenerate them when needed.
- Keep `.env.example`, local `.env`, Firebase options, local Android Google Services config, CLI aliases, and deployed rules configuration. App startup, asset bundling, native build, and the Firebase configuration test depend on these files. Flutter packages values from `.env` in app builds.
- Keep `functions/` and `firestore.rules` for the deployment workflow. Flutter calls Groq directly. The callable `chatWithMoody` may have external callers, and portal access to shared collections is outside the Flutter import graph. Local ignored `web/` and `wrapper/` are separate projects.
- Keep `scripts/run.sh`, `scripts/start_emulator.sh`, and `scripts/setup_emulator.sh`. The VS Code and documented terminal workflows depend on them.
- Keep the existing SRS PDF, persistence audit, SRS test audit, and prototype attributions as reference material.

## Validation

Checks used Flutter 3.29.3 and Dart 3.7.2 with the existing locked dependencies.

| Check | Baseline | After organization | After cleanup |
| --- | --- | --- | --- |
| `flutter analyze --no-pub` | 138 diagnostics, all in the ignored `all-screens/` snapshot | No issues | No issues |
| `flutter test --no-pub` | 62 passed | 62 passed | 62 passed with `--concurrency=1` |
| Android debug APK | Built successfully | Built successfully | Skipped due to the laptop's memory constraint |
| iOS simulator debug build | CocoaPods blocked on `cloud_firestore` requiring iOS 13.0 while Runner targets 12.0 | Same deployment target error | Skipped |
| Android registration integration test | — | The emulator booted, then the host ran out of disk space during the test build | Skipped |

Dart import and file-move verification, local documentation link checks, shell syntax checks, and the Firebase Functions entry-point syntax check passed. Live Firebase, Spotify, Groq, and portal workflows remain unverified. The native deployment targets and dependency versions remain as checkpointed.
