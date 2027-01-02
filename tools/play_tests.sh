#!/bin/bash
# Plays the tests in tests/test_list.txt and says which went wrong.
# bash tools/play_tests.sh              all of them
# bash tools/play_tests.sh Box gear     only these. Tests that talk to each other need all their names
# Needs Godot 4.7.2 as "godot".
cd "$(dirname "$0")/.." || exit 1
list=tests/test_list.txt
status=0
wanted=" $* "
for name in "$@"; do
	awk -v name="$name" '/^==/ { skip = /elsewhere/ } $1 == name && !skip { found = 1 } END { exit !found }' $list ||
		{ echo "$name isn't a test that this plays. They are in $list."; exit 1; }
done
godot --headless --import >/dev/null 2>&1 </dev/null
logs=$(mktemp -d)
played=()
while read -r name class flags; do
	case "$name $class" in
		"== "*) wait; speed=$class; continue ;;
		"#"* | " ") continue ;;
	esac
	[ "$speed" = elsewhere ] && continue
	[ $# = 0 ] || [[ $wanted = *" $name "* ]] || continue
	played+=("$name $class $flags")
	clock=()
	[ "$speed" = fast ] && clock=(--fixed-fps 60)
	# Flags never hold spaces, so splitting them is right.
	godot --headless "${clock[@]}" -- $flags >"$logs/$name" 2>&1 </dev/null &
done <$list
wait

for test in "${played[@]}"; do
	read -r name class flags <<<"$test"
	log="$logs/$name"
	case $class in
		TestRunner)
			asked=$(grep -oP -- '--rounds=\K\d+' <<<"$flags")
			runs=$(grep -c "^ROUND" "$log")
			echo "$name: $runs of $asked runs finished"
			[ "$runs" = "$asked" ] || status=1 ;;
		VersusMatches)
			grep "^VERSUS" "$log" || { echo "The $name test stopped halfway."; status=1; } ;;
		*)
			grep -E "^(FAILED|[A-Z]+ (all good|[0-9]+ checks))" "$log" || echo "The $name test stopped halfway."
			grep -q "all good" "$log" || status=1 ;;
	esac
done
if grep -hE "SCRIPT ERROR|Parse Error|handle_crash|is_finite" "$logs"/*; then status=1; fi
rm -r "$logs"
exit $status
