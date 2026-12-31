#!/bin/bash
# Run this before saving a change: bash tools/check.sh
# Needs Godot 4.7.2 as "godot", and gdlint (pip install gdtoolkit==4.8.0).
cd "$(dirname "$0")/.." || exit 1
status=0
python3 tools/check_sizes.py || status=1
gdlint . || status=1
godot --headless --import >/dev/null 2>&1
for cart in Soapbox Brick Lancer; do
	log=$(godot --headless --fixed-fps 60 -- --rounds=4 --cart=$cart 2>&1)
	runs=$(grep -c "^ROUND" <<<"$log")
	echo "$cart: $runs of 4 runs finished"
	[ "$runs" = 4 ] || status=1
	if grep -E "SCRIPT ERROR|Parse Error|handle_crash|is_finite" <<<"$log"; then status=1; fi
done
python3 tools/check_online.py --runs 2 || status=1
[ $status = 0 ] && echo "All checks passed." || echo "Something needs fixing."
exit $status
