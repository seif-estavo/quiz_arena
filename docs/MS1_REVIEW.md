# MS1 review and handoff

The app is a UI-layout milestone. Backend behavior is deliberately represented by labeled sample data and preview messages; it must not be described as live authentication, API fetching, synchronization or gameplay.

## What was added in the final layout pass

- `AppSpacing`: theme extension for page/section spacing and readable content widths. It includes the framework-required `copyWith` and `lerp` methods.
- `PageBody` and `PageList`: consistent safe areas, padding, form-width limits and scrollable spacing.
- Central Material 3 card, field, button and progress styles in `AppTheme`; views use theme-derived colors/text styles/spacing.
- `ResponsiveCardLayout`: one column for phone portrait, two columns for tablet/landscape. Both Home modes and Question answers reuse it.
- Daily Challenge preview, pass-and-play handoff and pack-sharing preview routes.
- A 30-second Question preview countdown with Timer disposal. It is State-owned and does not reset when the layout rotates.
- Main-screen microphone help affordances. They explain the planned vocabulary; no speech recognition is claimed.
- Stricter email validation using the pattern taught in Lecture 4 PDF p.32.
- `check_ms1.sh`, behavior tests, and actual Flutter render captures for 35 screen/state cases in four layout/theme combinations.

## Readings for this pass

| Change | Read |
| --- | --- |
| Component theming | Lecture 3 PDF pp.48–51 |
| Row/Column/Expanded and constraints | Lecture 3 PDF pp.33,39–43 |
| Lists and separators | Lecture 4 PDF pp.12–14 |
| Form validation | Lecture 4 PDF pp.32–33 |
| Controller ownership/disposal | Lab 3 explanation PDF pp.8–10 |
| Passing data through constructors | Lab 3 explanation PDF p.19 |
| Timer creation and cleanup | Lab 7 explanation PDF pp.5,13 |
| ThemeExtension, screen-size layout selection, chart bars and capture tooling | Necessary extensions announced before implementation; see plan/11-course-gaps-and-decisions.md |

## Validation commands

From the Flutter project root:

```bash
bash scripts/check_ms1.sh
```

To regenerate all UI captures too:

```bash
bash scripts/check_ms1.sh --capture
```

This is an MS1 validation helper, not the final required unattended adb regression package. The final package still requires backend mocks, repositories/interceptors/core tests, full integration workflows, adb orchestration and the final README.

## Evidence provenance

- `evidence/MS1/rendered/`: actual Flutter widget renders using the app's Dart widgets, real SDK fonts and light/dark themes. These are not AI design mockups or physical tablet screenshots.
- `evidence/MS1/rendered/manifest.json`: screen/state, viewport and theme for each capture.
- `evidence/MS1/checks/`: actual formatting, analyzer, behavior, extra-layout and render logs; each run includes PASS/FAIL status.
- `evidence/MS1/android/`: separate evidence from the connected Android phone, if the updated build/device smoke run completed.
- `docs/reports/snapshot.json`: source hashes for the generated Word/PDF package. Regenerate the report if you change the app or captures afterward.

## Before LMS submission

1. Read `docs/reports/MS1_Quiz_Arena.docx` and its PDF. Confirm names/IDs, university/course/doctor/TA, source listings, captions and preview limitations.
2. Add your own class-specific observations or extra cover fields if the instructor requires them. Do not claim the sample results are real completed games.
3. Review the final diff and run the updated app on your phone. Inspect both themes, portrait/landscape, the new handoff/daily/sharing pages and keyboard scrolling.
4. Repository: https://github.com/seif-estavo/quiz_arena — public by the user’s explicit request. Instructor access and actual submission deadline remain separate course checks.
5. The MS1 source, document and evidence are maintained in the repository commit history.
6. Upload the PDF to LMS, or Teams if instructed; reopen the uploaded artifact and save the receipt.

The final two-minute YouTube video is not an MS1 submission requirement. It belongs to final delivery. No external upload or repository invitation is performed by preparing this package.
