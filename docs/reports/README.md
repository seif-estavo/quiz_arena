# MS1 document package

- `MS1_Quiz_Arena.docx`: editable MS1 report, including screenshots and the Dart source appendix.
- `MS1_Quiz_Arena.pdf`: MS1 report PDF for submission.
- `metadata.json`: user-provided student names/IDs and verified institution/course staff details.
- `snapshot.json`: source hashes, capture count and validation log directory at generation time.
- `assets/`: official Faculty of Engineering logo and source notes.

The source report generator is `scripts/build_ms1_report.py` and requires `python-docx`. It assembles real screenshots and actual source; it does not invent test results, contributions, research citations or submission receipts. Re-running it overwrites the generated Word document, so preserve any student edits first.

The screenshots in the main matrix are actual Flutter-rendered widget captures at phone/tablet viewports. Additional phone screenshots and logs are stored separately under `evidence/MS1/android` when captured; they are not interchangeable evidence categories.

The report is not proof of LMS submission. Read `docs/MS1_REVIEW.md` before tagging/uploading. The current milestone is layout-only; Firebase/API/database/scoring/voice/notifications remain later work.
