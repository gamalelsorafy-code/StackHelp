# Delivery status

- Flutter source, Android project, screenshots and MP4 walkthrough are published in the [StackHelp repository](https://github.com/gamalelsorafy-code/StackHelp).
- [GitHub Actions build](https://github.com/gamalelsorafy-code/StackHelp/actions/runs/52654052376) passed Flutter analysis, tests and the Android release-mode build. The APK is published in the [GitHub pre-release](https://github.com/gamalelsorafy-code/StackHelp/releases/tag/v1.0.0-demo.1) and is also available locally at `artifacts/stackhelp-release.apk`.
- The release APK uses local demo mode and the template's debug signing identity. It has not been verified on a physical Android device.
- Firebase project [StackHelp](https://console.firebase.google.com/project/stackhelp-458f1/overview) was created on the Spark plan with Analytics. The Android app was registered and its configuration was saved locally in the ignored `local-config.json` file. A debug APK with these values built successfully.
- A weekly notification draft named `StackHelp weekly digest` was saved in [Firebase Messaging](https://console.firebase.google.com/project/stackhelp-458f1/messaging), targeting `weekly_digest`. The draft was configured for Wednesdays at noon Egypt time with a seven-day frequency limit. It has not been published or sent.
- Firebase authentication and Firestore service setup and cloud end-to-end verification remain incomplete. The notification draft contains a reading reminder, and does not generate a personalized digest.
- Firestore security rules are not included.
