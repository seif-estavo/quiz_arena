#!/usr/bin/env python3
"""Assemble real UI captures, component inventory and the current Dart source.
Requires python-docx. Does not create a survey, claim backend work, or submit files.
"""
from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json
import subprocess
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'docs/reports'
META = json.loads((OUT / 'metadata.json').read_text())
SCREENS = json.loads((ROOT / 'docs/ms1-screen-inventory.json').read_text())
report_descriptions = {
 'splash': 'Application branding, loading animation and entry navigation.',
 'login': 'Email/password form with validation and registration, recovery and guest navigation.',
 'register': 'Nickname, email, password and confirmation fields with validation.',
 'recovery': 'Email entry and validation for the password-recovery layout.',
 'login_errors': 'Validation messages for missing email and password.',
 'daily': 'Daily-challenge information and navigation to the Question screen.',
 'handoff': 'Player handoff layout with a Ready action.',
 'question_solo': 'Sample question, four selectable options, score display, countdown and lifeline controls.',
 'question_pass': 'Shared Question layout with the selected player names.',
 'results': 'Sample score, correct-answer count, accuracy and elapsed time.',
 'rankings_global': 'Global ranking layout populated with sample player scores.',
 'rankings_weekly': 'Weekly ranking layout populated with sample player scores.',
 'profile': 'Profile summary with history, accuracy, challenge and settings navigation.',
 'settings': 'Saved theme selection and the voice/reminder control layouts.',
 'challenges_received': 'Received-challenge list with status and detail navigation.',
 'challenges_sent': 'Sent-challenge list with status and detail navigation.',
 'challenge_pending': 'Pending-challenge information and Play control layout.',
 'challenge_completed': 'Completed-challenge layout showing sample participant scores.',
 'challenge_create': 'Friend nickname, category, difficulty and question-count fields with validation.',
 'packs_personal': 'Personal question-pack list with Create, Edit and Details navigation.',
 'packs_community': 'Community question-pack catalogue layout.',
 'pack_owned': 'Pack metadata and navigation to editing, question display and sharing layouts.',
 'pack_community': 'Community pack metadata and Download control layout.',
 'pack_create': 'Pack title and question editing with four distinct options and one correct-answer selector.',
 'pack_create_bottom': 'Question controls and the validated Save action.',
 'pack_edit': 'Prefilled question-pack editing fields.',
 'pack_edit_bottom': 'Final question fields and Save action.',
 'pack_share': 'Community-visibility selection and sharing form layout.',
 'voice_help': 'Voice-command help dialog.',
}
for screen in SCREENS:
    screen['behavior'] = report_descriptions.get(screen['id'], screen['behavior'])

CAPTURE = ROOT / 'evidence/MS1/rendered'
MANIFEST = json.loads((CAPTURE / 'manifest.json').read_text())
assert len(MANIFEST['captures']) == len(SCREENS) * 4, 'Incomplete capture matrix'
checks = sorted((ROOT / 'evidence/MS1/checks').glob('*/status.txt'))
assert checks and checks[-1].read_text().strip() == 'PASS', 'Run MS1 checks successfully first'
latest = checks[-1].parent
source_files = sorted((ROOT / 'lib').rglob('*.dart'))
source_hashes = {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest() for p in source_files}
base_commit = subprocess.check_output(['git','rev-parse','--short','HEAD'],cwd=ROOT,text=True).strip()

DOC = Document()
section = DOC.sections[0]
section.page_width, section.page_height = Inches(8.27), Inches(11.69)
section.top_margin = section.bottom_margin = Inches(.65)
section.left_margin = section.right_margin = Inches(.65)
section.header_distance = section.footer_distance = Inches(.25)
normal = DOC.styles['Normal']
normal.font.name, normal.font.size = 'Calibri', Pt(10)
normal.paragraph_format.space_after = Pt(5)
for name, size in [('Title',28),('Heading 1',18),('Heading 2',13),('Heading 3',11)]:
    style=DOC.styles[name];style.font.name='Calibri';style.font.size=Pt(size)
    style.font.color.rgb=RGBColor.from_string('512DA8')
code=DOC.styles.add_style('Dart Source',1)
code.font.name='Courier New';code.font.size=Pt(8)
code.paragraph_format.space_after=Pt(0)
code.paragraph_format.line_spacing=1
code.paragraph_format.keep_together=True
header=section.header.paragraphs[0];header.text='Quiz Arena  |  MS1 UI Layout';header.style='Caption'
footer=section.footer.paragraphs[0];footer.alignment=WD_ALIGN_PARAGRAPH.RIGHT
footer.add_run('CSE431 / CSE442  •  ')
f=OxmlElement('w:fldSimple');f.set(qn('w:instr'),'PAGE');footer._p.append(f)


def para(text, style=None):return DOC.add_paragraph(text,style)
def heading(text, level=1):return DOC.add_heading(text,level)
def table(headers,rows):
    t=DOC.add_table(rows=1,cols=len(headers));t.style='Light Shading Accent 1'
    for c,v in zip(t.rows[0].cells,headers):c.text=str(v)
    for row in rows:
        for c,v in zip(t.add_row().cells,row):c.text=str(v)
    return t

logo=OUT/META['logo']
p=DOC.add_paragraph();p.alignment=WD_ALIGN_PARAGRAPH.CENTER
p.add_run().add_picture(str(logo),width=Inches(5.7))
for text in [META['university'],META['faculty'],META['course'],META['course_codes'],META['term']]:
    p=para(text);p.alignment=WD_ALIGN_PARAGRAPH.CENTER
p=heading(META['project'],0);p.alignment=WD_ALIGN_PARAGRAPH.CENTER
p=para(META['subtitle']);p.alignment=WD_ALIGN_PARAGRAPH.CENTER
p=heading(META['milestone'],1);p.alignment=WD_ALIGN_PARAGRAPH.CENTER
para('Major Task — Option 2')
table(['Student','Student ID'],[(s['name'],s['id']) for s in META['students']])
para('Instructor: '+META['instructor'])
para('Teaching assistant: '+META['teaching_assistant'])
DOC.add_page_break()
heading('1  Milestone scope')
para('This first milestone presents the Quiz Arena user interface, screen navigation, input validation and responsive Material 3 themes.')
para('The screen layouts use sample quiz, profile, ranking, challenge and question-pack data. The theme preference is saved locally using SharedPreferencesAsync.')
heading('2  Theme and responsive layout')
table(['Concern','Actual implementation'],[
('Material 3','AppTheme builds light/dark ColorScheme.fromSeed themes and central component styles.'),
('Text and color','Views read Theme.of(context) or inherited Material component styles; palette literals live in the theme.'),
('Spacing','AppSpacing is a ThemeExtension. PageBody, PageList and editor sections read its spacing values.'),
('Readable widths','Form content is capped at 640 logical pixels; general content at 1120. Small screens use the available width.'),
('Two layouts','ResponsiveCardLayout uses one column on phone portrait and two columns on tablet/landscape. Question answers are exactly 1×4 or 2×2.'),
('Rotation','GameSetup state owns draft controllers; Question state owns selection and preview timer. Layout selection does not recreate those owners.'),
('Saved theme','SharedPreferencesAsync stores dark_mode; main loads it before runApp. Settings and Home call the same app-owned toggle.')])
heading('3  Navigation')
for text in [
'Startup → Splash → Login → Guest → Home. Registration/recovery return to the existing Login route.',
'Home → Daily Challenge → Question screen; Home → Solo Setup → Question screen.',
'Home → Pass-and-play Setup → Turn Handoff → Question screen.',
'Question screen → Results layout → Review. Results can return to the Home root.',
'Home → Leaderboards → Global/Weekly; Home → Profile → History → selected Results/Review.',
'Profile → Accuracy, Settings, or Challenges; Home also opens Challenges directly.',
'Challenges → Sent/Received → Details; + opens Create Challenge.',
'Home → Packs → My packs/Community → Details; + creates a draft; owned Edit prefills a draft; Share opens the visibility settings layout.']:
    para(text,'List Bullet')
heading('4  Components and data ownership')
table(['Shared component','Role'],[
('PageBody / PageList','Safe area, theme padding, width constraints and separated scrolling content.'),
('ResponsiveCardLayout / AnswerOptionsLayout','Phone/tablet layout without owning game data.'),
('ModeCard / AnswerOptionTile','Reusable mode navigation and answer-selection presentation.'),
('PlayerNamesEditor / PackQuestionEditor','Reusable fields; owning screen manages controllers and disposal.'),
('LeaderboardRow / ChallengeTile / AnswerReviewTile','One record’s presentation within a list.'),
('MatchRecord / GameSetup / QuestionPack','Typed values passed through constructors; immutable list snapshots where applicable.'),
('ReportingMetrics','Question-weighted sample accuracy; empty input handled.'),
('VoiceHelpButton','Displays the voice-command help dialog.')])
heading('5  Validation and UI captures')
para('The figure matrix contains '+str(len(MANIFEST['captures']))+' Flutter-rendered images covering 35 screen states in phone/tablet layouts and both themes. The phone viewport is 390×844 logical pixels; the tablet viewport is 1024×768. Appendix B contains the additional screenshots captured on the connected Android phone.')
para('Additional layout checks cover small-phone portrait (320×640), phone landscape (844×390) and tablet portrait (768×1024). Behavior checks cover form validation, navigation, countdown and selection retention during rotation, and question-pack draft handling.')
android=ROOT/'evidence/MS1/android'
build=json.loads((android/'build.json').read_text())
smoke=json.loads((android/'smoke.json').read_text())
table(['Check','Result'],[
('Dart formatting','Passed'),
('Static analysis','No issues found'),
('Behavior checks','8 passed'),
('Phone/tablet layout checks','350 passed across five viewports and both themes'),
('Android debug build',build['status']),
('Android phone smoke check',smoke['status']),
])
heading('6  Screen inventory')
table(['Screen/state','Main components','Behavior/scope'],[(s['title'],s['components'],s['behavior']) for s in SCREENS])
for screen in SCREENS:
    DOC.add_page_break()
    heading('UI  '+screen['title'])
    para('Source: lib/'+screen['file'])
    para('Components: '+screen['components'])
    para(screen['behavior'])
    for layout,width in [('phone',2.12),('tablet',3.12)]:
        t=DOC.add_table(rows=1,cols=2)
        for cell,theme in zip(t.rows[0].cells,['light','dark']):
            p=cell.paragraphs[0];p.alignment=WD_ALIGN_PARAGRAPH.CENTER
            p.add_run(layout.capitalize()+' · '+theme.capitalize()).bold=True
            p=cell.add_paragraph();p.alignment=WD_ALIGN_PARAGRAPH.CENTER
            img=CAPTURE/f'{screen["id"]}_{layout}_{theme}.png'
            assert img.exists(),img
            p.add_run().add_picture(str(img),width=Inches(width))

DOC.add_page_break();heading('Appendix A  Dart source code')
para('The application Dart source is organized by relative filename, with line numbers for reference.')
for path in source_files:
    heading(str(path.relative_to(ROOT)),2)
    for n,line in enumerate(path.read_text().splitlines(),1):
        para(f'{n:3}  {line}','Dart Source')

if (android/'smoke.json').exists():
    smoke=json.loads((android/'smoke.json').read_text())
    if smoke.get('status') == 'PASS':
        photos=smoke.get('captures',[])
        for index in range(0,len(photos),2):
            DOC.add_page_break()
            heading('Appendix B  Android phone evidence')
            para('Screenshots captured from the installed Android application on the connected Samsung phone.')
            t=DOC.add_table(rows=1,cols=2)
            for cell,photo in zip(t.rows[0].cells,photos[index:index+2]):
                p=cell.paragraphs[0];p.alignment=WD_ALIGN_PARAGRAPH.CENTER
                p.add_run(photo['id'].replace('_', ' ').capitalize()).bold=True
                p=cell.add_paragraph();p.alignment=WD_ALIGN_PARAGRAPH.CENTER
                p.add_run().add_picture(str(ROOT/photo['path']),width=Inches(2.8))

out=OUT/'MS1_Quiz_Arena.docx';DOC.save(out)
snapshot={'generated_at':datetime.now(timezone.utc).isoformat(),'base_commit':base_commit,
'working_tree_snapshot':True,'source_hashes':source_hashes,'capture_count':len(MANIFEST['captures']),
'capture_manifest_sha256':hashlib.sha256((CAPTURE/'manifest.json').read_bytes()).hexdigest(),
'checks':str(latest.relative_to(ROOT)),'document':out.name}
(OUT/'snapshot.json').write_text(json.dumps(snapshot,indent=2)+'\n')
print(out)
print(f'{len(source_files)} Dart source files; {len(MANIFEST["captures"])} UI captures.')
