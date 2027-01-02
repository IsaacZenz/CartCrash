#!/bin/bash
# Run this before saving a change: bash tools/check.sh
# Needs Godot 4.7.2 as "godot", and gdlint (pip install gdtoolkit==4.8.0).
# The tests it plays are in tests/test_list.txt.
cd "$(dirname "$0")/.." || exit 1
status=0
python3 tools/check_sizes.py || status=1
gdlint . || status=1
python3 tools/check_test_list.py || status=1
bash tools/play_tests.sh || status=1
python3 tools/check_repeats.py || status=1
python3 tools/check_online.py --runs 2 || status=1
[ $status = 0 ] && echo "All checks passed." || echo "Something needs fixing."
exit $status
