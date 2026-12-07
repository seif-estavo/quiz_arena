# Quiz Arena

CSE431 & CSE442 — Mobile Programming, Fall 2026. Option 2: Trivia Challenge Platform.

Current stage: **MS1 UI layouts**, using labeled sample data. Firebase sign-in, live questions, scoring/lifelines, SQLite/cloud synchronization, global nickname uniqueness, speech and notifications are later milestones.

## Run on Android

From this directory, connect/unlock the phone and confirm its actual device ID with `flutter devices`, then run:

```bash
flutter pub get
flutter run -d R5CW613LG5Z
```

The ID above is the connected Samsung used during development; replace it on another device. Press `q` in the run terminal when finished. Do not leave a Flutter session running while reviewing source if resources are limited.

## MS1 document and evidence

- [MS1 review checklist](docs/MS1_REVIEW.md)
- [MS1 Word document](docs/reports/MS1_Quiz_Arena.docx)
- [MS1 PDF](docs/reports/MS1_Quiz_Arena.pdf)
- [Component inventory](docs/component-inventory.md)
- [Screenshot matrix](docs/MS1_SCREENSHOTS.md)
- [Source/capture metadata](docs/reports/snapshot.json)

Screenshots in the rendered matrix are real Flutter widget renders at documented phone/tablet viewports. `evidence/MS1/android/` separately records an actual Android build/device smoke check. Read the logs/status rather than inferring completion from the presence of a folder.

## MS1 checks

```bash
bash scripts/check_ms1.sh
```

Include regeneration of all phone/tablet light/dark UI images:

```bash
bash scripts/check_ms1.sh --capture
```

Logs go to `evidence/MS1/checks/`. Tests run serially to limit resource use. This is an MS1 helper, not the final project's required complete adb regression package.

## Source layout

`main.dart` restores theme preferences; `app.dart` owns app theme state. `theme/` centralizes Material 3 styles/spacing. `views/` contains screens and shared widgets, `models/` typed snapshots, `logic/` validators/metrics, and `data/mock/` sample content. UI ownership will move behind Provider/MVVM repository layers as the later data/service milestones are implemented.

## Before submitting MS1

Review the document and diff, verify the updated app, commit the intended source, create/push `MS1`, and upload the reviewed PDF to the instructed LMS/Teams destination. No submission, GitHub access invitation, or public upload is performed by these scripts.
