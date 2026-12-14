"""Turns the JSON logs of `flutter test` into scoreboard.csv."""
import csv
import json
import pathlib
import sys

folder = pathlib.Path(sys.argv[1])
rows = []
for report in sorted(folder.glob('*.json')):
    suites, tests = {}, {}
    for line in report.read_text().splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        kind = event.get('type')
        if kind == 'suite':
            suites[event['suite']['id']] = event['suite']['path'] or ''
        elif kind == 'testStart':
            tests[event['test']['id']] = event['test']
        elif kind == 'testDone' and not event['hidden']:
            test = tests[event['testID']]
            if event['skipped']:
                result = 'SKIP'
            else:
                result = 'PASS' if event['result'] == 'success' else 'FAIL'
            path = suites[test['suiteID']]
            if str(pathlib.Path.cwd()) in path:
                path = str(pathlib.Path(path).relative_to(pathlib.Path.cwd()))
            rows.append((report.stem, path, test['name'], result))

with open(folder / 'scoreboard.csv', 'w', newline='') as output:
    writer = csv.writer(output)
    writer.writerow(['run', 'file', 'test', 'result'])
    writer.writerows(rows)

# Tests skipped in one run (such as the rules tests) pass or fail in another.
totals = {name: sum(row[3] == name for row in rows) for name in ('PASS', 'FAIL')}
print(f"Tests passed: {totals['PASS']}, failed: {totals['FAIL']}")
