"""Fails when a script has grown too big to be one job. Run by tools/check.sh."""
import pathlib
import re
import sys

MAX_FILE = 200
MAX_FUNCTION = 40
problems = []
for path in sorted(pathlib.Path(".").rglob("*.gd")):
    if ".godot" in path.parts:
        continue
    lines = path.read_text().splitlines()
    if len(lines) > MAX_FILE:
        problems.append(f"{path}: {len(lines)} lines (most is {MAX_FILE})")
    starts = [i for i, line in enumerate(lines) if re.match(r"(static )?func ", line)]
    for start in starts:
        end = start + 1
        while end < len(lines) and (not lines[end] or lines[end][0] in "\t#)"):
            end += 1
        length = len("\n".join(lines[start:end]).rstrip().splitlines())
        if length > MAX_FUNCTION:
            problems.append(f"{path}:{start + 1}: function is {length} lines (most is {MAX_FUNCTION})")
print("\n".join(problems) or "Sizes are fine.")
sys.exit(bool(problems))
