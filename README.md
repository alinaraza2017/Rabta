# Rabta: AI Outreach & Partnership Manager

Rabta ("connection" in Urdu) is a Flutter Android app for student societies and
communities that look for sponsors and partners. It keeps every partner in a
pipeline, tells you who to contact today, drafts the message with Gemini, and
turns an agreement into a signed MOU. **You approve everything: Rabta never
sends or changes anything on its own.**

| Dashboard | Pipeline | Follow-up agent | Draft review |
|---|---|---|---|
| ![Dashboard](docs/screenshots/dashboard.png) | ![Pipeline](docs/screenshots/pipeline.png) | ![Agent](docs/screenshots/follow_ups.png) | ![Draft](docs/screenshots/ai_draft.png) |

## Features

- **Accounts**: sign up, log in, reset password, log out, delete account.
- **Partners**: add, edit, delete, search, filter, CSV import, interaction timeline.
- **Pipeline**: seven stages on a drag-and-drop board. Only legal moves are allowed.
- **Follow-up agent**: an agentic AI loop that finds due partners, reads their
  history through tools, ranks them and drafts a message for each.
- **Pitch writer and reply reader**: drafts by tone and language (English or
  Urdu), and reads a pasted reply or a screenshot to suggest the next stage
  and task.
- **MOU generator**: a PDF template per partner type, with preview, share and signing.
- **Events, calendar, documents, tasks**, and a **dashboard** with live figures.
- **Plans** (the business model, with simulated payment):

| Plan | Price per month | Limits |
|---|---|---|
| Free | Rs 0 | 25 partners, 20 AI drafts a month |
| Pro | Rs 1,500 | Unlimited |
| Team | Rs 4,000 | Unlimited, up to 5 users (the shared workspace is not built yet) |

## Architecture

```mermaid
flowchart TD
  UI["Presentation: screens and widgets"] --> P["Riverpod providers and notifiers"]
  P --> U["Domain: use cases, State, Strategy, Templates"]
  U --> R["Repository interfaces"]
  U --> S["AiService: quota, cache, fallback"]
  R --> F["Firestore, Auth and Storage repositories"]
  S --> A["AiClient (Adapter)"]
  A --> G["GeminiAiClient: Firebase AI Logic"]
  A --> K["FakeAiClient: tests and offline demo"]
  F --> E["Typed errors: sealed AppException, Result"]
  G --> E
```

```
lib/
  core/       theme, errors, services (incl. ai/), widgets, router, utils, dev
  features/   auth, partners, pipeline, followups, messaging, mou, events,
              tasks, dashboard, plans, settings, shell
              (each split into data / domain / presentation where needed)
test/         unit, widget, integration, system, responsiveness,
              reliability, performance, security
integration_test/   the end-to-end journey on a device
tool/         seed (demo data files), screenshots
```

## Design patterns

Details and excerpts: [docs/DESIGN_PATTERNS.md](docs/DESIGN_PATTERNS.md).

| Pattern | Main file |
|---|---|
| Repository | `lib/features/partners/domain/partner_repository.dart` |
| State | `lib/features/pipeline/domain/pipeline_stage.dart` |
| Strategy | `lib/features/followups/domain/follow_up_strategy.dart` |
| Template Method | `lib/features/mou/domain/templates/mou_template.dart` |
| Factory | `lib/features/mou/domain/templates/mou_template_factory.dart` |
| Observer | `lib/features/followups/presentation/follow_up_notifier.dart` |
| Adapter | `lib/core/services/ai/ai_client.dart` |

## Setup

You need Flutter 3.50 or newer (built with 3.50.4), Android SDK 36, a Google
account and Node.js. Until step 4 is done, the app only shows a "setup
required" screen. All tests run without Firebase.

1. Check Flutter and get the packages:

   ```bash
   flutter doctor
   ```

   ```bash
   flutter pub get
   ```

2. Create a project in the [Firebase console](https://console.firebase.google.com)
   and enable:
   - **Authentication** > Sign-in method > **Email/Password**.
   - **Firestore Database** > Create database (production mode).
   - **Storage** > Get started. New projects need the Blaze (pay-as-you-go)
     plan for this. Without Storage everything works except uploading files.
   - **AI Logic** > Get started > **Gemini Developer API**. Do not copy any
     key into the code: the app does not need one.

3. Install the command-line tools:

   ```bash
   npm install -g firebase-tools
   ```

   ```bash
   dart pub global activate flutterfire_cli
   ```

   ```bash
   firebase login
   ```

4. Connect the app. Choose Android and the package name `pk.rabta.rabta`. This
   replaces the placeholder `lib/firebase_options.dart`:

   ```bash
   dart pub global run flutterfire_cli:flutterfire configure
   ```

5. Publish the security rules and indexes (leave out `,storage` without Blaze):

   ```bash
   firebase deploy --only firestore,storage --project YOUR_PROJECT_ID
   ```

6. Run on a phone or emulator:

   ```bash
   flutter run
   ```

7. **App Check**: the first debug run prints a debug token in the log. Add it in
   the console under App Check > Apps > Rabta > Manage debug tokens. Turn on
   enforcement only after that works.

`flutterfire configure` changes `lib/firebase_options.dart`. You may
commit that file: Firebase client options are identifiers, not secrets. The rules and
App Check protect the data. To keep it private anyway, add it to `.gitignore`.

### Options

| Flag | Effect |
|---|---|
| `--dart-define=AI_MODE=fake` | Canned AI answers, for a demo without quota. Firebase is still needed. |
| `--dart-define=GEMINI_MODEL=<id>` | Uses another Gemini model. The default is `gemini-3.8-flash`; check that your project offers it in the console. |
| `--dart-define=APP_CHECK_DEBUG=true` | Debug App Check in a release APK that is not installed from Play. |

## Demo data

In a **debug** build open More > Settings > Developer: seed 150 partners, 600
interactions, 12 events, 20 MOUs and 40 tasks; seed 2,000 partners; or clear
the seeded items. To write the same data to `build/seed/` (including a
`partners.csv` for the import screen):

```bash
dart run tool/seed/seed.dart
```

## Tests

Results and the command for each type: [docs/TEST_REPORT.md](docs/TEST_REPORT.md).

```bash
flutter analyze
```

```bash
flutter test
```

## Release APK

Do not run `flutter test` at the same time: it rewrites the plugin list that
the release build compiles.

```bash
flutter build apk --release --dart-define=APP_CHECK_DEBUG=true
```

The file is `build/app/outputs/flutter-apk/app-release.apk`. It is signed with
the debug key, which is fine for a demo but not for the Play Store.

## Known limits

- Payment is simulated, and plan limits are checked in the app, not on a server.
- Search runs in memory over the live partner list, which was tested with 2,000 partners.
- App Check and Gemini need a network. Partner data keeps working offline.

More: [User manual](docs/USER_MANUAL.md) · [Demo script](docs/DEMO_SCRIPT.md)
