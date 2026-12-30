# Delivery status

- Flutter source, Android project, local Git history, README, screenshots and MP4 walkthrough are included.
- The Android debug preview was built successfully at `artifacts/stackhelp-debug.apk`.
- Static analysis completed with three Flutter Material deprecation notices and no errors.
- The live Stack Exchange endpoint responded successfully during verification.
- The release build could not complete on this Windows machine because Application Control blocked Flutter's AOT compiler. The GitHub workflow includes the release build.
- Flutter's Windows test runner was blocked by Application Control. The Chrome test runner stalled. The automated tests are included and have not been confirmed passing.
- Firebase requires a project configuration and a rebuild. Cloud authentication, storage and messaging have not been verified against a live Firebase project.
- The digest client supports topic subscription. A scheduled campaign has not been deployed.
- Firestore rules are not included.
- GitHub publication requires an authenticated GitHub account.
