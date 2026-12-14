# Quiz Arena

CSE431 & CSE442, Mobile Programming, Fall 2026. Option 2: Trivia Challenge Platform.

Timed trivia from [Open Trivia DB](https://opentdb.com): solo, pass-and-play, a daily challenge, challenges between friends, custom question packs, global and weekly leaderboards, offline play, voice and notifications. Android, Flutter, Firebase (free Spark plan), encrypted SQLite.

## Run

```bash
flutter pub get
flutter run                                  # development settings
flutter run --dart-define=APP_ENV=prod       # no API logging, shorter timeouts
flutter build apk --release --dart-define=APP_ENV=prod
```

The Firebase configuration is in the repository. Data access is limited by `firebase/firestore.rules`, deployed with `firebase deploy --only firestore:rules`.

## Tests

One command runs everything without interaction, on Linux or macOS:

```bash
scripts/run_all_tests.sh
```

It needs `flutter`, `adb` and `python3` on the PATH, and a phone or an Android virtual device (it starts one if none is connected; set `ANDROID_HOME` if the SDK is not in `~/Android/Sdk`). The Firestore rules tests also need the Firebase CLI and Java 21, and are reported as skipped without them.

Results go to `test-results/<time>/`: `summary.txt`, `scoreboard.csv` and one log per step. The API and Firebase are replaced by fakes, so no test uses the live services.

| Tests | Where |
|---|---|
| Models, rules of the game, voice and reminder logic | `test/models/`, `test/logic/` |
| SQLite, sync queue, API client and interceptors | `test/data/` |
| View models | `test/view_models/` |
| Screens and workflows | `test/widget_test.dart`, `test/ms1/` |
| Firestore security rules (local emulator) | `test/rules/` |
| On a device: encryption and the full game workflow | `integration_test/` |

## Code layout (MVVM)

| Folder | Holds |
|---|---|
| `lib/views/` | Screens and widgets |
| `lib/view_models/` | State shown by the screens (Provider) |
| `lib/data/repositories/` | What the app can ask for |
| `lib/data/api/`, `cloud/`, `local/` | Dio and interceptors, Firestore and Auth, SQLite and preferences |
| `lib/data/sync/` | The app's own queue of offline changes |
| `lib/logic/` | Plain Dart rules, easy to test |
| `lib/services/` | Speech, notifications |
| `lib/models/`, `lib/config/`, `lib/theme/` | Data classes, environment, styling |

## Game rules

| Topic | Rule |
|---|---|
| Time | 30 seconds per question; it keeps running if the app is left |
| Points | 100, plus up to 100 for speed; each correct answer in a row adds 10%, up to 50% |
| Lifelines | One 50/50 and one skip per player per game; skipping keeps the streak |
| Pass-and-play | Each player gets their own questions; not saved or ranked |
| Leaderboards | Best single score; solo and daily games by signed-in players |
| Week | Starts Monday 00:00 UTC |
| Daily challenge | Same category for everyone, 10 medium questions, once a day |
| Challenges | Same questions for both, first completed attempt counts, ties go to the faster player |
| Offline questions | None repeats until all saved questions of the category were used |

## Offline and conflicts

Results and shared-pack changes are saved in SQLite first and uploaded by the app on start, on resume, after a game and every 30 seconds. An upload leaves the queue only when Firestore confirms it.

| Conflict | Handling |
|---|---|
| A score is sent twice | A board keeps one best score per player, so a repeat changes nothing |
| A challenge is answered twice | The match id is fixed, and the rules accept one result per player |
| Two weekly scores | Compared in a transaction; the rules refuse a lower one |
| Two players want one nickname | A transaction reserves the lower-case name |
| A pack is edited offline | The newer `updatedAt` wins; only the owner may write |

## Known limits

- Notifications about friends' challenges arrive only while the app is running: sending them to a closed app needs a server.
- Scores are reported by the app; the rules limit their range but cannot prove them.
- The app id is still `com.example.quiz_arena`, and the release build is signed with the debug key.

## MS1 document and evidence (first milestone, older snapshot)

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

