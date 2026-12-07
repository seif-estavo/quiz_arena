# MS1 change brief

## New in the final pass

1. **Theme spacing and styles:** `AppSpacing` keeps spacing/width values in `ThemeData`. `AppTheme` now centrally styles cards, text fields, buttons and progress bars for both Material 3 themes.
2. **Consistent page layout:** `PageBody` applies safe areas, padding and width limits; `PageList` gives static content consistent gaps and scrolling. Forms stay readable on tablets and scroll when the keyboard opens.
3. **Two responsive layouts:** `ResponsiveCardLayout` renders Home cards and answer options in one column on phone portrait and two columns on tablet/landscape. Answer choices remain exactly four.
4. **Daily Challenge preview:** Home now opens a dedicated daily-challenge layout, which can open the sample Question screen.
5. **Pass-and-play handoff:** Valid setup opens a “Pass the phone” screen before the Question preview.
6. **Running preview countdown:** Question now counts down from 30 seconds. The timer belongs to State, survives rotation and is cancelled on disposal. This is not the final scoring/timing engine.
7. **Sharing layout:** Owned packs open a separate sharing preview. Changing visibility is draft state only; nothing is published.
8. **Voice affordances:** Main screens have microphone help explaining planned commands. No microphone/speech service is connected yet.
9. **Validation polish:** Email format now follows the regex example from Lecture 4 p.32. Count/name/option/confirmation checks are covered by the MS1 checks.
10. **Evidence and document:** Added actual Flutter-render captures, saved checks/logs, the component inventory, editable Word document and PDF containing the UI pages plus all app Dart source.

## What remains intentionally mocked

Authentication/account creation/password-reset sending; unique account nicknames; live categories/questions; real match completion/scoring/streaks/lifelines; SQLite and pending queue; Firestore rankings/challenges/sharing; speech recognition/TTS; notifications. These are later milestones, not completed services hidden behind the current UI.

The pack editor creates independent drafts; Save still validates only. Community downloads and challenge gameplay remain disabled previews. Sample ownership flags are not real security rules.

## Learning references

- Lecture 3 PDF pp.39–43 and 48–51: layout and centralized theming.
- Lecture 4 PDF pp.12–14 and 32–33: lists, separators, forms and validation.
- Lab 3 explanation PDF pp.8–10 and 19: controller lifetime and constructor data passing.
- Lab 7 explanation PDF pp.5 and 13: timer setup/disposal.
- **Beyond the slides:** ThemeExtension for theme-only spacing, MediaQuery screen-size layout selection, simple accuracy bars, automated widget/render checks. Each was announced before implementation; exact source URLs are in the report.

## Review order in VS Code

Read `theme/app_spacing.dart`, `theme/app_theme.dart`, `views/widgets/page_body.dart`, `page_list.dart`, and `responsive_card_layout.dart`; then review the updated screen files. The final code remains uncommitted so you can inspect the diff. No MS1 tag, push or LMS submission is claimed.
