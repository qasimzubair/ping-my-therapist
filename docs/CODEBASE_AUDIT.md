# Codebase audit and organization

The Flutter code was grouped by feature using 45 file moves and import updates. The audit compared all 83 Dart files under `lib/`, `test/`, and `integration_test/` against the pre-change working tree. Every difference in Dart source is an import path update or a file move. The 20 existing Dart edits and the existing `.metadata` edit were preserved. All cleanup candidates remain available for review.

## Directory structure

```text
.
├── AGENTS.md
├── README.md
├── lib/
│   ├── main.dart, app.dart, firebase_options.dart
│   ├── core/           auth, config, data, device, layout, network, router, storage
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

Feature-specific UI and services moved out of the top-level `screens/` and `services/` folders. Journal-specific layout and sorting are with the journal editors. The patient–therapist link reader is shared by mood and journal and lives in `lib/core/data/`. The credentials and onboarding completion filenames now identify their flows. `analysis_options.yaml` excludes the ignored local `all-screens/` snapshot, which uses imports and dependencies from an earlier app.

The original root run instructions now live in [DEVELOPMENT.md](DEVELOPMENT.md). The root README serves as the repository index. [AGENTS.md](../AGENTS.md) records agent conventions and [CODEBASE_GUIDE.md](CODEBASE_GUIDE.md) follows the implementation by feature. The SRS and persistence audits remain available, with the renamed credentials file reflected in the SRS audit. The prototype's setup, attributions, and Figma guidelines stay with the standalone prototype. The iOS image set retains its scaffold README alongside the launch assets.

## Confirmed Unnecessary

These items have no role in the current patient app or its tests. Their local or historical value can still determine whether to remove them.

| Item | Evidence |
| --- | --- |
| `lib/features/home/home_screen.dart` | Placeholder home scaffold. The router and tests use `HomePage`. |
| `lib/features/breathing/box_breathing_walkthrough.dart` and `box_breathing_step_screen.dart` | The step screen is reached only from the old walkthrough. Both the route and the Exercises tab enter the guided exercise catalog. |
| `lib/features/account/signup_screen.dart` and its seven account widget files | The account route instantiates `SignupLoginScreen`. `MoodieBackButton`, `MoodiePrimaryButton`, `MoodieTextField`, the illustrations, scaffold, option tile, and step progress files have no app or test entry path. |
| `lib/features/.gitkeep` | The folder now contains the feature sources. |
| Local `all-screens/` and `all-assets/` | The Dart snapshot is outside the active import graph. All 144 non-Finder files in the asset snapshot match their counterparts under `assets/` byte for byte. |
| Finder `.DS_Store` files and `custom_lint.log` | Local metadata and diagnostic output. The checked Android APK excludes the Finder files. |
| Local `build/` and `coverage/` output | Reproducible build and test output. Confirm whether any existing artifacts or coverage results need to be retained before clearing it. |

## Potentially Unnecessary

| Item | Evidence and reason to retain |
| --- | --- |
| `lib/core/config/env.dart`, `device/device_config.dart`, `layout/device_layout.dart`, `network/{api_client,api_client_provider}.dart`, and `storage/{preferences,preferences_provider,secure_storage,secure_storage_provider}.dart` | The app and test entry points leave all nine files unreachable. They include unfinished API/storage wiring and layout helpers used by the older account widgets. Review intent before removing the group and check native plugin registration before changing package declarations. |
| Legacy RunPod request path in `lib/features/chat/chatbot.dart` | The active chat screen uses `MoodyChatbotService` for responses. The legacy RunPod call and onboarding context builder lack active callers. The same file still provides `ChatMessage`, history trimming, and the profile greeting lookup, which uses `UserDataService`. |
| `watchTherapistUid`, `setTherapistUid`, and `clearTherapistUid` in `PatientLinkService` | Current Flutter writes use the lookup method. Review the intended portal/invitation contract before dropping the other methods. |
| `dio`, `shared_preferences`, `flutter_secure_storage`, `cupertino_icons`, and `google_fonts` | The first three serve unreachable adapters. No direct app references were found for the icon and Google Fonts declarations. Some dependencies affect native registration or bundling, so any removal needs a separate package and build check. |
| `scripts/run_pixel_9.sh`, `scripts/start_pixel_9_emulator.sh` and `scripts/fix_gradle.sh` | VS Code and the documented run flow use the Medium Phone scripts. The Pixel scripts support a manually configured AVD and stop other simulators. The repair script is a manual cache recovery aid for the pinned Gradle version. |
| `release_apk/` | An ignored release archive outside the build path. Confirm distribution and retention requirements. |
| `Redesign Existing Screens/` | The Vite entry point serves a standalone six-screen prototype. A static import trace reaches 18 of its 90 TypeScript and CSS source files. The export includes alternate Figma component versions and a UI component library. Confirm design and handoff use before pruning the export. |
| Assets listed below | Paths were checked against app and test imports, asset declarations, native catalogs, and dynamic navigation icon construction. Some are packaged by directory and may serve future screens or design workflows. Keep their original names and paths pending approval. |

### Asset candidates

The paths below are relative to `assets/`. The subfolders in this list are scoped to the named files unless an entire directory is listed.

- `emojis/positive/` — `Winking face.svg`, `grateful.png`, `happy.png`.
- `emojis/stressed/` — `Tired face.svg`.
- `emojis/vibes/` — `Partying face.svg`, `hilarious.png`, `hilarious.svg`.
- `fonts/Playpen/` and `fonts/General Sans/GeneralSans-{ExtralightItalic,LightItalic}.otf` — absent from the font manifest declarations.
- `icons/` — `app_icon.svg`, `arrow-arc-left.svg`, `arrow-arc-right.svg`, `arrow-down-left.svg`, `arrow-down-right.svg`, `arrow-down.svg`, `arrow-right.svg`, `arrow-up-left.svg`, `arrow-up-right.svg`, `arrow-up.svg`, `back_arrow.svg`, `bell-ringing.svg`, `book-bookmark.svg`, `check-circle.svg`, `check-fat.svg`, `check.svg`, `checkmark.svg`, `finish_arrow.svg`, `heart.svg`, `history.svg`, `house.svg`, `icon-apple.png`, `icon-github.png`, `icon-google.png`, `info.svg`, `info_circle.svg`, `medal.svg`, `next_arrow.svg`, `pencil-simple-line.svg`, `question-light.svg`, `save.svg`, `star-four-light.svg`, `star-light.svg`, and `user-circle.svg`. The back arrow and checkmark are referenced only by older account widgets.
- `images/` — `Meditation-pana.svg`, `ai-bot.svg`, `chat-bot.svg`, `empty-state-journal.svg`, `error-state.svg`, `expand.svg`, `img1.png` through `img4.png`, `nature-benefits.svg`, `relaxing-at-home.svg`, `self-confidence.svg`, and the four SVGs in `illustrations/`. `Meditation-pana.svg` and `nature-benefits.svg` are referenced by the old breathing walkthrough. The four nested SVGs are referenced by older account widgets and are absent from the checked APK asset inventory.

## Required

- Keep the active Flutter entry points, route constants and route targets, shared UI, test fixtures and seams, declared fonts and their aliases, and all assets loaded by current screens. All eight `assets/icons/nav-icons/` files are referenced via interpolated paths in `HomePage`.
- Keep the native Android manifests, activity, resources, Gradle configuration and wrapper, and iOS project, Runner, launch storyboard, app icons, asset catalogs and CocoaPods configuration. Generated registration files and Flutter config are build inputs. Build tools regenerate them when needed.
- Keep `.env.example`, local `.env`, Firebase options, local Android Google Services config, CLI aliases, and deployed rules configuration. App startup, asset bundling, native build, and the Firebase configuration test depend on these files. Flutter packages values from `.env` in app builds.
- Keep `functions/` and `firestore.rules` for the deployment workflow. Flutter calls Groq directly. The callable `chatWithMoody` may have external callers, and portal access to shared collections is outside the Flutter import graph. Local ignored `web/` and `wrapper/` are separate projects.
- Keep `scripts/run.sh`, `scripts/start_emulator.sh`, and `scripts/setup_emulator.sh`. The VS Code and documented terminal workflows depend on them.
- Keep the existing SRS PDF, persistence audit, SRS test audit, and prototype attributions as reference material.

## Validation and approval

Checks used Flutter 3.29.3 and Dart 3.7.2 with the existing locked dependencies.

| Check | Baseline | After organization |
| --- | --- | --- |
| `flutter analyze --no-pub` | 138 diagnostics, all in the ignored `all-screens/` snapshot | No issues |
| `flutter test --no-pub` | 62 passed | 62 passed |
| Android debug APK | Built successfully | Built successfully |
| iOS simulator debug build | CocoaPods blocked on `cloud_firestore` requiring iOS 13.0 while Runner targets 12.0 | Same deployment target error |
| Android registration integration test | — | The emulator booted, then the host ran out of disk space during the test build. Integration validation remains incomplete. |

Dart import and file-move verification, local documentation link checks, shell syntax checks, and the Firebase Functions entry-point syntax check passed. Live Firebase, Spotify, Groq, and portal workflows remain unverified. Further build and emulator work stopped at the user's request.

Approval is needed before deleting confirmed candidates. Potential candidates also need an ownership or compatibility check before deletion. Raising the iOS minimum version would change device support and is outside this cleanup.
