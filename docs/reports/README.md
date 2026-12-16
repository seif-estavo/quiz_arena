# MS1 document package

- `MS1_Quiz_Arena.docx`: editable MS1 report, including screenshots and the Dart source appendix.
- `MS1_Quiz_Arena.pdf`: MS1 report PDF for submission.
- `metadata.json`: user-provided student names/IDs and verified institution/course staff details.
- `snapshot.json`: source hashes, capture count and validation log directory at generation time.
- `assets/`: official Faculty of Engineering logo and source notes.

The source report generator is `scripts/build_ms1_report.py` and requires `python-docx`. It assembles real screenshots and actual source; it does not invent test results, contributions, research citations or submission receipts. Re-running it overwrites the generated Word document, so preserve any student edits first.

The screenshots in the main matrix are actual Flutter-rendered widget captures at phone/tablet viewports. Additional phone screenshots and logs are stored separately under `evidence/MS1/android` when captured; they are not interchangeable evidence categories.

The report is not proof of LMS submission. Read `docs/MS1_REVIEW.md` before tagging/uploading. The current milestone is layout-only; Firebase/API/database/scoring/voice/notifications remain later work.

## MS2 document package

- `MS2_Quiz_Arena.docx` / `MS2_Quiz_Arena.pdf`: second-milestone report in the same style as MS1: phone screenshots of every screen in both themes (taken from an emulator running the real app), the Dart source of this milestone (Dio client, Firebase, SQLite, sync, models, view-models and the entry and sign-in screens; not the other screens, voice or notifications), the Firestore rules, and the list of test scenarios with the results of the last `scripts/run_all_tests.sh` run.
- `snapshot_ms2.json`: source hashes, commit and test run used.
- Generator: `scripts/build_ms2_report.py` (needs `python-docx`; PDF made with LibreOffice `soffice --headless --convert-to pdf`). Screenshots are in `evidence/MS2/android/`.
- The document was assembled by a script from the code, the screenshots and the test results. Read it before submitting; the tables in sections 2 to 6 are written descriptions of the code.
