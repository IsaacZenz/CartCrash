#!/bin/bash
# Run this before saving a change: bash tools/check.sh
# Needs Godot 4.7.2 as "godot", and gdlint (pip install gdtoolkit==4.8.0).
cd "$(dirname "$0")/.." || exit 1
status=0
python3 tools/check_sizes.py || status=1
gdlint . || status=1
godot --headless --import >/dev/null 2>&1
logs=$(mktemp -d)
# Each of these is a game that plays by itself. They run side by side to save time.
for test in workshop shop unlock special bases clear saves; do
	godot --headless --fixed-fps 60 -- --$test >"$logs/$test" 2>&1 &
done
for cart in Box Soapbox Brick; do
	godot --headless --fixed-fps 60 -- --rounds=4 --cart=$cart >"$logs/$cart" 2>&1 &
done
wait
for test in rides foot menu steering boosters triggers seats junk parts gadgets mounts; do
	godot --headless --fixed-fps 60 -- --$test >"$logs/$test" 2>&1 &
done
# In batches, because each one takes half a gigabyte.
wait
for test in purse swivel harm weapons gear rivals crew vanity bumps levels ladder signs guns computer arms axe lessons ceremony; do
	godot --headless --fixed-fps 60 -- --$test >"$logs/$test" 2>&1 &
done
wait
godot --headless --fixed-fps 60 -- --rounds=4 --cart=Lancer >"$logs/Lancer" 2>&1 &
godot --headless -- --outfits-host=24650 >"$logs/outfits_host" 2>&1 &
godot --headless -- --outfits-join=127.0.0.1:24650 >"$logs/outfits_friend" 2>&1 &
wait
for level in 7 12 17 22 27 32; do
	godot --headless --fixed-fps 60 -- --rounds=4 --level=$level --wheel=race_wheel >"$logs/level$level" 2>&1 &
done
godot --headless --fixed-fps 60 -- --versus-rides=16 --drivers=good,masher --cart=3 >"$logs/duels" 2>&1 &
for number in 1 2; do
	godot --headless --fixed-fps 60 -- --rounds=4 --base=banana_base --build=12 --seed=$number >"$logs/random$number" 2>&1 &
done
wait
# These talk to each other in real time, so they get the computer to themselves.
godot --headless -- --ladder-host=24660 >"$logs/ladder_host" 2>&1 &
godot --headless -- --ladder-join=127.0.0.1:24660 >"$logs/ladder_friend" 2>&1 &
wait
godot --headless -- --builders-host=24670 >"$logs/builders_host" 2>&1 &
godot --headless -- --builders-join=127.0.0.1:24670 >"$logs/builders_friend" 2>&1 &
godot --headless -- --builders-join=127.0.0.1:24670 --late >"$logs/builders_late" 2>&1 &
wait
godot --headless -- --driver-host=24710 >"$logs/driver_host" 2>&1 &
godot --headless -- --driver-join=127.0.0.1:24710 >"$logs/driver_friend" 2>&1 &
wait
godot --headless -- --shopping-host=24720 >"$logs/shopping_host" 2>&1 &
godot --headless -- --shopping-join=127.0.0.1:24720 >"$logs/shopping_friend" 2>&1 &
wait
godot --headless -- --visit-host=24680 >"$logs/visit_host" 2>&1 &
godot --headless -- --visit-join=127.0.0.1:24680 >"$logs/visit_friend" 2>&1 &
wait
godot --headless -- --lessons-host=24690 >"$logs/lessons_host" 2>&1 &
godot --headless -- --lessons-join=127.0.0.1:24690 >"$logs/lessons_friend" 2>&1 &
wait
godot --headless -- --versus-host=24730 >"$logs/versus_host" 2>&1 &
godot --headless -- --versus-join=127.0.0.1:24730 >"$logs/versus_friend" 2>&1 &
godot --headless -- --versus-join=127.0.0.1:24730 --late >"$logs/versus_late" 2>&1 &
wait
godot --headless -- --party-host=24700 >"$logs/party_host" 2>&1 &
godot --headless -- --party-join=127.0.0.1:24700 >"$logs/party_friend" 2>&1 &
wait
grep "^VERSUS" "$logs/duels" || status=1
for log in Box Soapbox Brick Lancer random1 random2 level7 level12 level17 level22 level27 level32; do
	runs=$(grep -c "^ROUND" "$logs/$log")
	echo "$log: $runs of 4 runs finished"
	[ "$runs" = 4 ] || status=1
done
for log in workshop shop unlock special bases clear saves rides foot menu steering boosters triggers seats junk parts gadgets mounts purse swivel harm weapons gear rivals crew vanity bumps levels ladder signs guns computer arms axe lessons ceremony outfits_host outfits_friend ladder_host ladder_friend builders_host builders_friend builders_late driver_host driver_friend shopping_host shopping_friend visit_host visit_friend lessons_host lessons_friend party_host party_friend versus_host versus_friend versus_late; do
	grep -E "^(FAILED|[A-Z]+ (all good|[0-9]+ checks))" "$logs/$log" || echo "The $log test stopped halfway."
	grep -q "all good" "$logs/$log" || status=1
done
if grep -hE "SCRIPT ERROR|Parse Error|handle_crash|is_finite" "$logs"/*; then status=1; fi
rm -r "$logs"
python3 tools/check_online.py --runs 2 || status=1
[ $status = 0 ] && echo "All checks passed." || echo "Something needs fixing."
exit $status
