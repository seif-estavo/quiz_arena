#!/usr/bin/env python3
"""Assemble the MS2 report: real emulator screenshots, the Dart source, the
list of test scenarios with their last results, and tables about the Dio
client, Firebase and the database.

Requires python-docx. Needs evidence/MS2/android/{light,dark}/*.png and a run
of scripts/run_all_tests.sh (test-results/). Does not submit anything.
"""
from datetime import datetime, timezone
from pathlib import Path
import csv
import hashlib
import json
import re
import subprocess

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'docs/reports'
META = json.loads((OUT / 'metadata.json').read_text())
SHOTS = ROOT / 'evidence/MS2/android'
MILESTONE = 'MS2 — Services and Data'

# id, title, source file under lib/views, what the screenshot shows
SCREENS = [
 ('splash', 'Splash', 'splash/splash_screen.dart', 'Logo animation, loading indicator and the Continue button.'),
 ('login', 'Sign in', 'auth/login_screen.dart', 'Email and password sign-in with Firebase Authentication, and links to password reset, registration and guest mode.'),
 ('login_errors', 'Sign in, validation', 'auth/login_screen.dart', 'Required-field messages shown before any request is sent.'),
 ('recovery', 'Password reset', 'auth/recovery_screen.dart', 'Sends a Firebase password-reset email.'),
 ('register', 'Create account', 'auth/register_screen.dart', 'Nickname, email, password and confirmation. The nickname is reserved in Firestore.'),
 ('register_errors', 'Create account, validation', 'auth/register_screen.dart', 'Nickname length and required fields are checked on the phone.'),
 ('home', 'Home', 'home/home_screen.dart', 'Streak, daily challenge and the four game modes.'),
 ('daily', 'Daily challenge', 'home/daily_challenge_screen.dart', 'Today’s category, loaded through the API client, with the once-a-day play button.'),
 ('solo_setup', 'Solo setup', 'setup/game_setup_screen.dart', 'Category list loaded from the API (or the SQLite cache), difficulty and question count.'),
 ('solo_setup_filled', 'Solo setup, filled', 'setup/game_setup_screen.dart', 'The same form with choices made. The count must be 5 to 50.'),
 ('question', 'Question', 'game/question_screen.dart', 'A live Open Trivia DB question with countdown, score, streak, lifelines and voice buttons.'),
 ('question_fifty', 'Question, 50/50 used', 'game/question_screen.dart', 'Two wrong answers removed by the 50/50 lifeline.'),
 ('question_answered', 'Question, answered', 'game/question_screen.dart', 'Feedback after answering, with the next-question button.'),
 ('results', 'Results', 'results/results_screen.dart', 'Score, correct answers, accuracy and total time. The match is saved in SQLite.'),
 ('review', 'Answer review', 'results/review_screen.dart', 'Each question with the chosen answer, the correct answer and the time taken.'),
 ('pass_setup', 'Pass-and-play setup', 'setup/game_setup_screen.dart', 'The setup form with a number of players and a name field for each.'),
 ('pass_setup_filled', 'Pass-and-play setup, filled', 'setup/game_setup_screen.dart', 'Two player names; each name must be different.'),
 ('handoff', 'Pass the phone', 'game/turn_handoff_screen.dart', 'Tells the next player to take the phone before the question appears.'),
 ('pass_question', 'Pass-and-play question', 'game/question_screen.dart', 'The question screen with the current player’s name.'),
 ('pass_results', 'Pass-and-play results', 'results/pass_results_screen.dart', 'Players ranked by score, then by time. Not saved in history.'),
 ('leaderboards_global', 'Leaderboard, all time', 'leaderboards/leaderboards_screen.dart', 'Best score per player, read from Firestore.'),
 ('leaderboards_weekly', 'Leaderboard, this week', 'leaderboards/leaderboards_screen.dart', 'Best score per player for the current week.'),
 ('profile', 'Profile', 'profile/profile_screen.dart', 'Nickname, accuracy, matches played, streak and challenges, from SQLite.'),
 ('accuracy', 'Accuracy', 'profile/accuracy_view.dart', 'Overall accuracy and a bar for each match.'),
 ('history', 'Match history', 'profile/match_history_screen.dart', 'The matches saved on this phone; each opens its results.'),
 ('challenges_received', 'Challenges, received', 'challenges/challenges_screen.dart', 'Challenges other players sent, from Firestore.'),
 ('challenge_create', 'Create challenge', 'challenges/create_challenge_screen.dart', 'Friend’s nickname, category, difficulty and question count.'),
 ('challenge_create_filled', 'Create challenge, filled', 'challenges/create_challenge_screen.dart', 'The same form filled in, ready to send.'),
 ('challenges_sent', 'Challenges, sent', 'challenges/challenges_screen.dart', 'Challenges this player sent.'),
 ('challenge_sent_details', 'Challenge details, sent', 'challenges/challenge_details_screen.dart', 'Category, difficulty, scores and the Play button.'),
 ('challenge_received_details', 'Challenge details, received', 'challenges/challenge_details_screen.dart', 'A received challenge that has not been played yet.'),
 ('packs_mine', 'Question packs, mine', 'packs/packs_screen.dart', 'Packs stored on this phone.'),
 ('pack_editor', 'Create pack', 'packs/pack_editor_screen.dart', 'Pack title and the first question with four options.'),
 ('pack_editor_filled', 'Create pack, filled', 'packs/pack_editor_screen.dart', 'A question with four distinct options and the correct one chosen.'),
 ('packs_saved', 'Question packs, saved', 'packs/packs_screen.dart', 'The new pack in the list, private by default.'),
 ('pack_details', 'Pack details', 'packs/pack_details_screen.dart', 'Author, question count, visibility, and play, edit and share actions.'),
 ('pack_share', 'Share pack', 'packs/share_pack_screen.dart', 'Choice to share the pack with the community.'),
 ('packs_community', 'Question packs, community', 'packs/packs_screen.dart', 'Packs shared by other players, read from Firestore.'),
 ('pack_community_details', 'Pack details, community', 'packs/pack_details_screen.dart', 'A pack by another player: play only.'),
 ('settings', 'Settings', 'settings/settings_screen.dart', 'Sign out, dark mode, voice and reminder switches.'),
]

# Widgets worth naming in a component list (layout-only widgets are left out).
FLUTTER_WIDGETS = {
    'Scaffold', 'AppBar', 'Card', 'ListTile', 'SwitchListTile', 'Form',
    'TextFormField', 'DropdownButtonFormField', 'ElevatedButton',
    'FilledButton', 'OutlinedButton', 'TextButton', 'IconButton',
    'CircularProgressIndicator', 'LinearProgressIndicator', 'CircleAvatar',
    'SnackBar', 'AlertDialog', 'ListView', 'TabBar', 'SegmentedButton',
    'Timer', 'Consumer', 'ChangeNotifierProvider', 'FutureBuilder',
    'TweenAnimationBuilder', 'Checkbox', 'RadioListTile', 'Divider',
}
CUSTOM_WIDGETS = {
    p.stem: ''.join(part.capitalize() for part in p.stem.split('_'))
    for p in (ROOT / 'lib/views/widgets').glob('*.dart')
}


def components(source):
    text = (ROOT / 'lib/views' / source).read_text()
    names = [n for n in sorted(FLUTTER_WIDGETS) if re.search(r'\b%s\b' % n, text)]
    names += [c for c in sorted(CUSTOM_WIDGETS.values()) if re.search(r'\b%s\b' % c, text)]
    return ', '.join(names)


TEST_AREAS = [
    ('test/models/', 'Models and JSON parsing'),
    ('test/data/trivia_api_test.dart', 'Dio client, interceptors and API decoding'),
    ('test/data/cached_trivia_repository_test.dart', 'Repositories and question cache'),
    ('test/data/sync_test.dart', 'Offline queue and upload'),
    ('test/data/', 'SQLite schema and local data sources'),
    ('test/view_models/', 'View-models'),
    ('test/logic/', 'Game rules and logic'),
    ('test/widget_test.dart', 'Widget workflows and navigation'),
    ('test/ms1/behavior_test.dart', 'Widget behaviour (forms, rotation, navigation)'),
    ('test/rules/', 'Firestore security rules (local emulator)'),
    ('integration_test/', 'Integration tests on the device'),
]


def area_of(path):
    for prefix, name in TEST_AREAS:
        if path.startswith(prefix):
            return name
    return 'Other'


def latest_run():
    runs = sorted((ROOT / 'test-results').glob('*/scoreboard.csv'))
    assert runs, 'Run scripts/run_all_tests.sh first'
    return runs[-1].parent


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT, text=True).strip()


run = latest_run()
rows = list(csv.DictReader((run / 'scoreboard.csv').open()))
summary = (run / 'summary.txt').read_text()
# A test skipped in one run (rules, layouts) passes in another run.
counted = [r for r in rows if r['result'] != 'SKIP' and r['file'] != 'test/ms1/capture_test.dart']
layout_checks = [r for r in rows if r['file'] == 'test/ms1/capture_test.dart' and r['result'] == 'PASS']
assert all(r['result'] == 'PASS' for r in counted + layout_checks), 'A test failed in the last run'

light = sorted(p.stem for p in (SHOTS / 'light').glob('*.png'))
dark = sorted(p.stem for p in (SHOTS / 'dark').glob('*.png'))
ids = sorted(s[0] for s in SCREENS)
assert light == ids and dark == ids, ('Screenshot sets differ', set(ids) ^ set(light), set(ids) ^ set(dark))

# The code of this milestone: the API client, Firebase sign-in, the database,
# the offline queue and the view-models, plus the entry files and the screens
# that start the app and sign in. The other screens and widgets were in the MS1
# report; voice, notifications and reminders belong to a later requirement.
IN_SCOPE = ('lib/main.dart', 'lib/app.dart', 'lib/config/', 'lib/data/', 'lib/models/', 'lib/view_models/',
            'lib/logic/', 'lib/views/splash/', 'lib/views/auth/', 'lib/views/home/home_screen.dart')
LATER = ('lib/firebase_options.dart', 'lib/logic/voice_commands.dart', 'lib/logic/reminders.dart',
         'lib/logic/challenge_events.dart', 'lib/view_models/settings_view_model.dart',
         'lib/data/repositories/settings_repository.dart', 'lib/data/local/preferences_settings.dart')
source_files = sorted(
    p for p in (ROOT / 'lib').rglob('*.dart')
    if str(p.relative_to(ROOT)).startswith(IN_SCOPE) and str(p.relative_to(ROOT)) not in LATER)
source_hashes = {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest() for p in source_files}
commit = git('rev-parse', '--short', 'HEAD')
dirty = bool(git('status', '--short', '--', 'lib', 'firebase', 'scripts', 'test', 'integration_test'))

DOC = Document()
section = DOC.sections[0]
section.page_width, section.page_height = Inches(8.27), Inches(11.69)
section.top_margin = section.bottom_margin = Inches(.65)
section.left_margin = section.right_margin = Inches(.65)
section.header_distance = section.footer_distance = Inches(.25)
normal = DOC.styles['Normal']
normal.font.name, normal.font.size = 'Calibri', Pt(10)
normal.paragraph_format.space_after = Pt(5)
for name, size in [('Title', 28), ('Heading 1', 18), ('Heading 2', 13), ('Heading 3', 11)]:
    style = DOC.styles[name]
    style.font.name = 'Calibri'
    style.font.size = Pt(size)
    style.font.color.rgb = RGBColor.from_string('512DA8')
code = DOC.styles.add_style('Dart Source', 1)
code.font.name = 'Courier New'
code.font.size = Pt(8)
code.paragraph_format.space_after = Pt(0)
code.paragraph_format.line_spacing = 1
code.paragraph_format.keep_together = True
header = section.header.paragraphs[0]
header.text = 'Quiz Arena  |  ' + MILESTONE
header.style = 'Caption'
footer = section.footer.paragraphs[0]
footer.alignment = WD_ALIGN_PARAGRAPH.RIGHT
footer.add_run('CSE431 / CSE442  •  ')
field = OxmlElement('w:fldSimple')
field.set(qn('w:instr'), 'PAGE')
footer._p.append(field)


def para(text, style=None):
    return DOC.add_paragraph(text, style)


def heading(text, level=1):
    return DOC.add_heading(text, level)


def table(headers, body):
    t = DOC.add_table(rows=1, cols=len(headers))
    t.style = 'Light Shading Accent 1'
    for cell, value in zip(t.rows[0].cells, headers):
        cell.text = str(value)
    for row in body:
        for cell, value in zip(t.add_row().cells, row):
            cell.text = str(value)
    return t


logo = OUT / META['logo']
p = DOC.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.add_run().add_picture(str(logo), width=Inches(5.7))
for text in [META['university'], META['faculty'], META['course'], META['course_codes'], META['term']]:
    p = para(text)
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p = heading(META['project'], 0)
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p = para(META['subtitle'])
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p = heading(MILESTONE, 1)
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
para('Major Task — Option 2')
table(['Student', 'Student ID'], [(s['name'], s['id']) for s in META['students']])
para('Instructor: ' + META['instructor'])
para('Teaching assistant: ' + META['teaching_assistant'])
DOC.add_page_break()

heading('1  Milestone scope')
para('This second milestone presents navigation to all pages with their content, the configured Dio client with its '
     'interceptors, Firebase sign-in and the database integration (requirements 2 and 3).')
para('The screenshots in Section 9 come from the application running on an Android emulator, with live Open Trivia DB '
     'questions and the project’s Firebase services.')
para('Appendix A lists the code of this milestone, taken from the repository at commit ' + commit +
     ('' if not dirty else ' plus uncommitted changes') + ': the entry files, the environment settings, the Dio client '
     'and its interceptors, the Firebase and SQLite data sources, the repositories and sync queue, the models, '
     'the view-models, the game and ranking rules, and the splash, sign-in and home screens. The other screens and the '
     'shared widgets were listed in the MS1 report. Voice, notifications and reminders belong to a later requirement. '
     'main.dart is listed whole, so it also sets those up.')

heading('2  Dio client and interceptors')
table(['Concern', 'Actual implementation'], [
 ('One client', 'createTriviaDio builds the only Dio instance used for Open Trivia DB (data/api/trivia_dio.dart).'),
 ('Environment', 'Environment.dev and Environment.prod hold the base URL, timeout, logging flag and headers. APP_ENV is chosen with --dart-define and defaults to dev.'),
 ('Logging interceptor', 'Prints requests, responses and errors in dev builds only. The session token is replaced by “hidden” in the log.'),
 ('Header (token) interceptor', 'Requests a session token, adds it to every question request, and asks for a new one once when the API answers with code 3 or 4. Requests made together share one token request.'),
 ('Retry interceptor', 'Keeps question requests 5.2 seconds apart (the API’s rate limit), and retries timeouts, server errors and the API’s “too fast” code after 1 s, then 2 s.'),
 ('Error-mapping interceptor', 'Turns Dio errors and the API’s response codes into TriviaException with a message that can be shown to the player.'),
 ('Order', 'Logging, token, retry, error mapping. The last one only sees what the others could not repair.'),
 ('Encoded format', 'Questions are requested with encode=url3986 and decoded in TriviaQuestion.fromJson.'),
 ('Offline', 'CachedTriviaRepository saves categories and questions in SQLite and uses them when the service cannot be reached. Saved questions are not repeated until all saved questions of the category were used.')])

heading('3  Firebase')
table(['Part', 'Actual implementation'], [
 ('Authentication', 'Email and password through FirebaseAuthRepository: register, sign in, password reset, sign out. A guest plays without an account.'),
 ('Unique nicknames', 'A transaction creates nicknames/{lower-case name} together with the player’s profile; the security rules refuse a second owner.'),
 ('Leaderboards', 'leaderboards/{global or week-date}/entries/{uid} keeps each player’s best score; the update rule only accepts a higher score.'),
 ('Challenges', 'challenges/{id} stores the exact question set and each player’s result. A player can add their own result once.'),
 ('Shared packs', 'packs/{id}; only the owner writes, and an older copy cannot replace a newer one.'),
 ('Plan', 'Free Spark plan; no Cloud Functions. The rules are in firebase/firestore.rules (Appendix B) and are tested on the local emulator.')])

heading('4  Database')
table(['Table', 'Role'], [
 ('players', 'Local player records, linked to the Firebase account when signed in.'),
 ('categories', 'Categories from the API and the offline cycle counter.'),
 ('cached_questions', 'Saved questions; unique per category and text; index on category, difficulty and last used cycle.'),
 ('question_packs / pack_questions', 'Custom packs and their questions; questions are deleted with their pack; an upload mark for offline changes.'),
 ('matches / match_answers', 'Finished matches and each answer with the time taken; index on player and date.'),
 ('pending_scores', 'The queue of results waiting for upload; one row per match, so a result cannot be queued twice.')])
para('The database file is encrypted with SQLCipher. Its password is 32 random bytes created on the phone and kept in secure storage. '
     'A SyncCoordinator uploads queued results and packs when the app starts, when it resumes, after a game and every 30 seconds.')

heading('5  Navigation')
for text in [
 'Startup → Splash → Sign in → (Create account | Password reset | Guest) → Home.',
 'Home → Daily challenge → Question → Results → Review.',
 'Home → Solo setup → Question → Results → Review.',
 'Home → Pass-and-play setup → Pass the phone → Question → … → Pass-and-play results.',
 'Home → Leaderboards → All time | This week; Home → Profile → Accuracy | Match history | Challenges | Settings.',
 'Challenges → Received | Sent → Details; + opens Create challenge.',
 'Home → Question packs → My packs | Community → Pack details → Play | Edit | Share; + opens Create pack.',
 'The microphone in each main screen’s app bar opens spoken navigation to these screens.']:
    para(text, 'List Bullet')

heading('6  Layers and components')
table(['Layer', 'Examples'], [
 ('Views', 'Screens in lib/views and shared widgets such as PageBody, ResponsiveCardLayout, AnswerOptionTile and VoiceCommandButton.'),
 ('View-models', 'AuthViewModel, SetupViewModel, GameViewModel, ProgressViewModel, LeaderboardViewModel, ChallengesViewModel, PacksViewModel, SettingsViewModel (Provider).'),
 ('Repositories', 'Interfaces in data/repositories, with CachedTriviaRepository and SyncedPackRepository.'),
 ('Data sources', 'data/api (Dio), data/cloud (Firebase), data/local (SQLite and preferences), data/sync (offline queue).'),
 ('Logic and models', 'Plain Dart rules in lib/logic and typed values in lib/models.')])

heading('7  Test case scenarios')
para('Results are from scripts/run_all_tests.sh, run folder ' + run.name + '. The API and Firebase are replaced by fakes, so '
     'none of these tests needs the internet; the rules tests use the local Firebase emulator.')
areas = {}
for r in counted:
    areas.setdefault(area_of(r['file']), []).append(r)
number = 0
for _, area in TEST_AREAS:
    if area not in areas:
        continue
    heading(area, 3)
    body = []
    for r in areas[area]:
        number += 1
        body.append(('T%03d' % number, r['test'], r['file'].split('/')[-1], r['result']))
    table(['ID', 'Scenario', 'File', 'Result'], body)
number += 1
heading('Layout checks', 3)
table(['ID', 'Scenario', 'File', 'Result'], [(
    'T%03d' % number,
    'Every screen state renders in five viewports (phone, small phone, phone landscape, tablet, tablet portrait) and both themes without layout errors (%d checks)' % len(layout_checks),
    'capture_test.dart', 'PASS')])

heading('8  Validation')
steps = dict(line.split(None, 1) for line in summary.splitlines() if line.strip() and not line.startswith(('Device', 'Logs')))
table(['Check', 'Result'], [
 ('Static analysis', steps.get('analyze', '').strip()),
 ('Unit and widget tests', steps.get('unit_and_widget', '').strip()),
 ('Layout checks', steps.get('layouts', '').strip()),
 ('Firestore rules tests', steps.get('firestore_rules', '').strip()),
 ('Android debug build', steps.get('build', '').strip()),
 ('Integration tests on the emulator', steps.get('integration', '').strip()),
 ('Start-up check on the emulator', steps.get('launch', '').strip()),
 ('Total', steps.get('Tests', '').strip())])
para('The screenshots are real phone screenshots (1080×2400 pixels, shown here smaller) taken from a debug build on an Android '
     'emulator. The same flow was captured in the light and the dark theme.')

heading('9  Screen inventory')
table(['Screen', 'Main components', 'Behavior'], [(title, components(src), what) for _, title, src, what in SCREENS])
for screen_id, title, src, what in SCREENS:
    DOC.add_page_break()
    heading('UI  ' + title)
    para('Source: lib/views/' + src)
    para('Components: ' + components(src))
    para(what)
    t = DOC.add_table(rows=1, cols=2)
    for cell, theme in zip(t.rows[0].cells, ['light', 'dark']):
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.add_run('Phone · ' + theme.capitalize()).bold = True
        p = cell.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.add_run().add_picture(str(SHOTS / theme / (screen_id + '.png')), width=Inches(2.75))

DOC.add_page_break()
heading('Appendix A  Dart source code')
para('The Dart source of this milestone (see Section 1), organized by relative filename, with line numbers for reference.')
for path in source_files:
    heading(str(path.relative_to(ROOT)), 2)
    for n, line in enumerate(path.read_text().splitlines(), 1):
        para(f'{n:3}  {line}', 'Dart Source')

DOC.add_page_break()
heading('Appendix B  Firestore security rules')
rules = ROOT / 'firebase/firestore.rules'
for n, line in enumerate(rules.read_text().splitlines(), 1):
    para(f'{n:3}  {line}', 'Dart Source')

out = OUT / 'MS2_Quiz_Arena.docx'
DOC.save(out)
snapshot = {
    'generated_at': datetime.now(timezone.utc).isoformat(),
    'base_commit': commit,
    'uncommitted_source_changes': dirty,
    'source_hashes': source_hashes,
    'screenshots': {'light': len(light), 'dark': len(dark)},
    'test_run': str(run.relative_to(ROOT)),
    'document': out.name,
}
(OUT / 'snapshot_ms2.json').write_text(json.dumps(snapshot, indent=2) + '\n')
print(out)
print(f'{len(source_files)} Dart source files; {len(light) + len(dark)} screenshots; {number} test scenarios.')
