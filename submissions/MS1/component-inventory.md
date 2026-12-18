# MS1 component inventory

All paths below are relative to lib/. These are factual component/data-owner notes, not a claim that backend features are complete.

| Page/state | Dart file | Components | Behavior |
| --- | --- | --- | --- |
| Splash | views/splash/splash_screen.dart | CircleAvatar, Icon, Text, CircularProgressIndicator, ElevatedButton | Continue opens Login; startup navigation remains a preview. |
| Login | views/auth/login_screen.dart | Form, TextFormField, TextEditingController, buttons | Registration/recovery/guest navigation; credentials validated locally. |
| Registration | views/auth/register_screen.dart | Form, four controllers, validators | Nickname/email/password/confirmation; no account created. |
| Password recovery | views/auth/recovery_screen.dart | Form, email controller, validator, SnackBar | Validates email; no reset email sent. |
| Login validation | views/auth/login_screen.dart | FormState.validate and error labels | Empty fields rejected. |
| Home | views/home/home_screen.dart | PageList, Card, ListTile, ResponsiveCardLayout | All four modes, daily challenge, profile and rankings reachable. |
| Daily challenge | views/home/daily_challenge_screen.dart | Card, ListTile, ElevatedButton | Sample daily challenge opens Question preview. |
| Solo setup | views/setup/game_setup_screen.dart | Form, dropdowns, count controller | Requires choices and 5–50 whole questions. |
| Pass-and-play setup | views/setup/game_setup_screen.dart | PlayerNamesEditor, dropdown, controllers | 2–4 unique active player names; same shared setup screen. |
| Pass-and-play handoff | views/game/turn_handoff_screen.dart | PageList, CircleAvatar, button | First-player handoff preview; real turn engine is later. |
| Solo question | views/game/question_screen.dart | Timer, AnswerOptionsLayout, AnswerOptionTile, lifeline controls | Preview countdown and selection survive rotation; no scoring. |
| Pass-and-play question | views/game/question_screen.dart | Same Question screen plus player names | Sample question; no actual participant turns yet. |
| Results | views/results/results_screen.dart | MatchRecord, Card, ListTile, navigation buttons | Sample score and derived accuracy/time. |
| Answer review | views/results/review_screen.dart | ListView.builder, AnswerReviewTile | Question, chosen answer, correct answer, elapsed seconds. |
| Global leaderboard | views/leaderboards/leaderboards_screen.dart | State bool, Row/Expanded, ListView.builder, LeaderboardRow | Separate sample global ranking list. |
| Weekly leaderboard | views/leaderboards/leaderboards_screen.dart | Same controls and reusable ranking rows | Separate sample weekly list; no cloud aggregation. |
| Profile | views/profile/profile_screen.dart | Card, ListTile, navigation callbacks | Sample identity; history/accuracy/challenges/settings links. |
| Match history | views/profile/match_history_screen.dart | ListView.builder, MatchRecord | Each sample match opens its own Results/Review. |
| Accuracy chart | views/profile/accuracy_view.dart | ReportingMetrics, LinearProgressIndicator, labeled scale | Per-match 0–100% bars; weighted sample overall accuracy. |
| Settings | views/settings/settings_screen.dart | SwitchListTile and theme callback | Theme persists; speech/reminder controls are disabled previews. |
| Received challenges | views/challenges/challenges_screen.dart | State/filter, ListView.builder, ChallengeTile | Received sample list and pending/completed details. |
| Sent challenges | views/challenges/challenges_screen.dart | Same list/filter pattern | Sent sample list; no cloud sending. |
| Pending challenge details | views/challenges/challenge_details_screen.dart | ListTile, disabled Play button | Read-only pending preview. |
| Completed challenge details | views/challenges/challenge_details_screen.dart | ListTile, score values | Sample participant scores; no real result comparison. |
| Create challenge | views/challenges/create_challenge_screen.dart | Form, nickname/count controllers, dropdowns | Validates recipient nickname format and setup; no lookup/send. |
| Personal packs | views/packs/packs_screen.dart | State/filter, ListView.builder, Card | Owned sample packs with Create/Edit/Details. |
| Community packs | views/packs/packs_screen.dart | Same filtered list and summary model | Shared summary; download remains disconnected. |
| Owned pack details | views/packs/pack_details_screen.dart | PageList, metadata and action buttons | Edit, first-question preview and sharing layout. |
| Community pack details | views/packs/pack_details_screen.dart | PageList and disabled download | No loaded question set; no fake playable download. |
| Create pack | views/packs/pack_editor_screen.dart | Form, private question drafts, PackQuestionEditor | Title, add/remove questions, four unique options, one correct selector. |
| Create pack lower controls | views/packs/pack_editor_screen.dart | Scrollable form and Save button | Bottom-of-form capture; Save validates only. |
| Edit pack | views/packs/pack_editor_screen.dart | Optional pack constructor, initState, copied controllers | Five fixture questions prefilled; original remains immutable. |
| Edit pack lower controls | views/packs/pack_editor_screen.dart | Same scrollable form | Last question and Save remain reachable. |
| Share pack | views/packs/share_pack_screen.dart | SwitchListTile, local state, SnackBar | Visibility preview only; no publishing. |
| Voice help | views/widgets/voice_help_button.dart | IconButton, AlertDialog | Main-screen voice affordance only; no microphone use or speech recognition. |
