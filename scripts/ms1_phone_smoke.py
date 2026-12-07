#!/usr/bin/env python3
"""Capture a bounded UI smoke check on an already unlocked Android device.
This is not the final project's complete adb regression package.
"""
from pathlib import Path
import argparse
import json
import re
import subprocess
import time
import xml.etree.ElementTree as ET

parser = argparse.ArgumentParser()
parser.add_argument('--device', required=True)
args = parser.parse_args()
root = Path(__file__).resolve().parent.parent
out = root / 'evidence/MS1/android'
out.mkdir(parents=True, exist_ok=True)
package = 'com.example.quiz_arena'
captures = []


def adb(*parts):
    return subprocess.check_output(['adb', '-s', args.device, *parts], stderr=subprocess.STDOUT)


def nodes():
    adb('shell', 'uiautomator', 'dump', '/sdcard/quiz_arena_ms1.xml')
    tree = ET.fromstring(adb('exec-out', 'cat', '/sdcard/quiz_arena_ms1.xml'))
    result = list(tree.iter('node'))
    if not any(n.get('package') == package for n in result):
        raise RuntimeError('Quiz Arena lost foreground or the device is locked; no unrelated screen captured')
    return result


def tap(label):
    for node in nodes():
        if node.get('text') == label or label in node.get('content-desc', '').splitlines():
            x1, y1, x2, y2 = map(int, re.findall(r'\d+', node.get('bounds')))
            adb('shell', 'input', 'tap', str((x1+x2)//2), str((y1+y2)//2))
            time.sleep(.7)
            return
    raise RuntimeError('Control not found: ' + label)


def capture(name):
    current = nodes()
    path = out / (name + '.png')
    path.write_bytes(adb('exec-out', 'screencap', '-p'))
    captures.append({'id': name, 'path': str(path.relative_to(root)),
        'type': 'Actual Android phone screenshot',
        'visible_text': [n.get('text') or n.get('content-desc') for n in current if n.get('text') or n.get('content-desc')]})
    print(name, flush=True)


def back():
    adb('shell', 'input', 'keyevent', '4')
    time.sleep(.6)


status = 'FAIL'
error = None
try:
    adb('shell', 'am', 'force-stop', package)
    adb('shell', 'am', 'start', '-W', '-n', package + '/.MainActivity')
    time.sleep(2)
    capture('splash')
    tap('Continue'); capture('login')
    tap('Create an account'); capture('register'); back()
    tap('Forgot password?'); capture('recovery'); back()
    tap('Continue as guest'); capture('home_before_toggle')
    tap('Toggle light and dark theme'); capture('home_after_toggle')
    tap('Toggle light and dark theme')
    tap('Profile'); capture('profile')
    tap('Settings'); capture('settings'); back(); back()
    tap('Daily challenge'); capture('daily')
    tap('Preview daily challenge'); capture('question_preview')
    status = 'PASS'
except Exception as exc:
    error = str(exc)
    print('Smoke check:', error, flush=True)
finally:
    try:
        adb('shell', 'am', 'force-stop', package)
    except Exception:
        pass
    result = {'status': status, 'device_id': args.device, 'package': package,
        'captures': captures, 'error': error,
        'summary': f'{status}: {len(captures)} actual Android screenshots. Completed captures: '
            + ', '.join(c['id'] for c in captures)
            + '. No backend authentication or real game completion tested.'}
    (out / 'smoke.json').write_text(json.dumps(result, indent=2) + '\n')
    build_file = out / 'build.json'
    if build_file.exists():
        build = json.loads(build_file.read_text())
        build['device_smoke_status'] = status
        build_file.write_text(json.dumps(build, indent=2) + '\n')
if status != 'PASS':
    raise SystemExit(1)
