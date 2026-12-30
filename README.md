# StackHelp

A Flutter programming Q&A reader and study notebook. Browse Stack Overflow questions, follow tags, save questions and answers, and write notes linked to questions.

## Screens

The app includes Splash, three-slide Onboarding, Login, Sign Up, Home Feed, Tags Browser, Tag Questions, Advanced Search, Question Details, Bookmarks, Study Notes, Note Editor, and Profile & Settings.

## Run locally

Install Flutter with Android support, then run

```sh
flutter pub get
flutter run
```

Without Firebase values the app starts in **local demo mode**. Any valid email and six-character password open the local workspace. Local mode stores study data on the device and does not authenticate users. The feed still requests live Stack Exchange data.

For a deterministic fictional walkthrough, run

```sh
flutter run --dart-define=DEMO_CONTENT=true
```

## Firebase

The Android application ID is `com.stackhelp.stackhelp`. Supply your Android app's Firebase values using a local JSON file, for example

```json
{
  "FIREBASE_API_KEY": "your-api-key",
  "FIREBASE_APP_ID": "your-android-app-id",
  "FIREBASE_SENDER_ID": "your-sender-id",
  "FIREBASE_PROJECT_ID": "your-project-id",
  "FIREBASE_STORAGE_BUCKET": "your-storage-bucket",
  "GOOGLE_SERVER_CLIENT_ID": "your-web-oauth-client-id"
}
```

```sh
flutter run --dart-define-from-file=local-config.json
flutter build apk --release --dart-define-from-file=local-config.json
```

Cloud services require a configured Firebase project and account. The app stores profile preferences under `users/{uid}` and bookmarks and notes in the corresponding subcollections. Weekly digest opt-in subscribes the device to the `weekly_digest` messaging topic. The home screen's calendar button opens a ranked list of questions from followed tags created in the past seven days. The project's Firebase Messaging campaign sends a weekly reading reminder to that topic. The original GitHub pre-release uses local demo mode.

## Stack Exchange API

The app uses API v2.3 for questions, tags, advanced search and answers. Requests work without an API key within the anonymous quota. An optional key can be supplied using `--dart-define=STACK_API_KEY=your-key`. The feed caches tag results for three minutes and respects API backoff responses. Content belongs to its respective authors and is available on Stack Overflow under the applicable license. The question detail screen links to the original discussion.

## Build and test

```sh
flutter analyze
flutter test
flutter build apk --release
```

The Android template uses the debug signing identity for locally installable release-mode builds. Configure your own release signing identity before distributing through a store.

A local debug preview, when available, is in `artifacts/stackhelp-debug.apk`.
Download the [Firebase preview APK](https://github.com/gamalelsorafy-code/StackHelp/releases/download/v1.0.1-cloud-preview.1/stackhelp-firebase-preview.apk) or the [local demo APK](https://github.com/gamalelsorafy-code/StackHelp/releases/download/v1.0.0-demo.1/stackhelp-release.apk). The Firebase preview requires cloud service setup before sign-in and synchronization work. The [GitHub workflow](https://github.com/gamalelsorafy-code/StackHelp/actions) also produces release APK artifacts. See [delivery status](DELIVERY.md) for verification status.

## Project layout

- `lib/main.dart` — startup and theme
- `lib/data.dart` — API, local storage and Firebase integration
- `lib/screens.dart` — screens and navigation
- `lib/sample_data.dart` — fictional walkthrough content
- `test/` — storage and onboarding tests
- `scripts/capture.cjs` — local browser screenshot walkthrough
- `.github/workflows/flutter.yml` — Flutter checks and APK build on GitHub

The walkthrough is for visual demonstration and uses fictional questions. Real API content is enabled by default.

## Preview

![Home feed](docs/screenshots/06-feed.png)

[All screenshots](docs/screenshots/) · [Walkthrough video](docs/video/stackhelp-walkthrough.mp4)

To regenerate screenshots, build the web walkthrough with
`flutter build web --no-web-resources-cdn --dart-define=DEMO_CONTENT=true`.
Install `playwright-core@1.56.1` under `.tools` and run
`node scripts/capture.cjs`. Set `CHROME_PATH` if Chrome is installed elsewhere.
Setting `RECORD_VIDEO=1` also writes timestamped frames and an FFmpeg concat list under `.tools/frames`.
