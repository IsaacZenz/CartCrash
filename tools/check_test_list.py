"""Fails when tests/test_list.txt and tests/all_tests.gd don't name the same tests. Run by tools/check.sh."""
import pathlib
import re
import sys

code = pathlib.Path("tests/all_tests.gd").read_text()
classes = re.findall(r"\w+", re.search(r"kinds: Array\[Script\] = \[(.*?)\]", code, re.S)[1])
lines = pathlib.Path("tests/test_list.txt").read_text().splitlines()
tests = [line.split() for line in lines if line and line[0] not in "#="]
names = [test[0] for test in tests]
listed = {test[1] for test in tests}
problems = [f"{kind} is in tests/all_tests.gd, but not in tests/test_list.txt" for kind in classes if kind not in listed]
problems += [f"{kind} is in tests/test_list.txt, but not in tests/all_tests.gd" for kind in sorted(listed - set(classes))]
problems += [f"{name} is in tests/test_list.txt twice" for name in sorted(set(names)) if names.count(name) > 1]
print("\n".join(problems) or f"All {len(classes)} kinds of tests are listed.")
sys.exit(bool(problems))
