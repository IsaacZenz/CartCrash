"""Plays runs between pairs of game copies and checks that both saw the same results.

python3 tools/check_online.py [--runs 3] [--good]
Three pairs play at once, each through a pretend connection (see bad_network.py).
--good uses a direct line instead. Needs Godot as "godot".
"""
import math
import re
import subprocess
import sys
import tempfile

RUNS = int(sys.argv[sys.argv.index("--runs") + 1]) if "--runs" in sys.argv else 3
GOOD = "--good" in sys.argv
# Delay one way (ms), extra delay at random (ms), packets lost (%).
LINES = {"Soapbox": (30, 10, 1), "Brick": (60, 30, 3), "Lancer": (100, 60, 8)}
TIME_LIMIT = 60 + RUNS * 35


def start(*flags):
    log = tempfile.TemporaryFile("w+")
    return subprocess.Popen(["godot", "--headless", "--", *flags], stdout=log, stderr=log), log


def finish(game, log):
    try:
        game.wait(TIME_LIMIT)
    except subprocess.TimeoutExpired:
        game.kill()
        game.wait()
    log.seek(0)
    return log.read()


pairs = []
for number, (cart, line) in enumerate(LINES.items()):
    port = 24600 + number * 2
    network = None
    if not GOOD:
        flags = [str(value) for value in (port + 1, port, *line)]
        network = subprocess.Popen([sys.executable, "tools/bad_network.py", *flags])
    host = start(f"--online-host={port}", f"--runs={RUNS}", f"--cart={cart}", f"--seed={number + 1}")
    friend = start(f"--online-join=127.0.0.1:{port if GOOD else port + 1}")
    pairs.append((cart, line, host, friend, network))

failed = False
for cart, line, host, friend, network in pairs:
    host_log, friend_log = finish(*host), finish(*friend)
    if network:
        network.kill()
    host_results = re.findall(r"^RESULT.*", host_log, re.M)
    friend_results = re.findall(r"^RESULT.*", friend_log, re.M)
    problems = re.findall(r"^(?:SCRIPT ERROR|ERROR|DISAGREED).*", host_log + friend_log, re.M)
    # Quitting while a sound plays leaves a harmless note about resources.
    problems = [line for line in problems if "in use at exit" not in line]
    # Before each run both sides stick three parts on the cart.
    asked = host_log.count("FRIEND ASKED add")
    if asked < RUNS * 2:
        problems.append(f"The friend only built {asked} times")
    fired = [re.findall(r"^FIRED.*", log, re.M) for log in (host_log, friend_log)]
    if fired[0] != fired[1] or not fired[0]:
        problems.append(f"What was fired differs: host {fired[0]}, friend {fired[1]}")
    sawed = [re.findall(r"^SAWED.*", log, re.M) for log in (host_log, friend_log)]
    if sawed[0] != sawed[1] or not sawed[0]:
        problems.append(f"The sawing differs: {len(sawed[0])} on the host, {len(sawed[1])} for the friend")
    turned = [re.findall(r"^PLATFORM (\w+) (\S+)", log, re.M) for log in (host_log, friend_log)]
    agree = len(turned[0]) == len(turned[1]) and all(
        a[0] == b[0] and (a[0] == "off" or abs(math.remainder(float(a[1]) - float(b[1]), math.tau)) < 0.15)
        for a, b in zip(*turned))
    if not agree or not turned[0]:
        problems.append(f"The platform differs: host {turned[0]}, friend {turned[1]}")
    gear = [re.findall(r"^(?:GEAR|GEARED|TANK) .*", log, re.M) for log in (host_log, friend_log)]
    if gear[0] != gear[1] or not any("shoot" in line for line in gear[0]):
        problems.append(f"The gear differs: host {gear[0]}, friend {gear[1]}")
    if not all('"driver": "vacuum", "passenger": "crossbow"' in line for line in gear[0] if line.startswith("GEAR ")):
        problems.append("Not everyone got the gear they bought")
    if "UNLOCKED" not in friend_log:
        problems.append("The friend couldn't unlock a part")
    if not all("cast hank,dolores" in result for result in friend_results):
        problems.append("The friend didn't get to play who they picked")
    good = host_results == friend_results and len(host_results) == RUNS and not problems
    failed = failed or not good
    steps = re.findall(r"^SMOOTH worst step (.*)", friend_log, re.M)
    print(f"{cart} {'direct' if GOOD else line}: {'same results' if good else 'PROBLEM'}, "
          f"{len(host_results)} runs, sawed {len(sawed[0])} times, worst step {steps[-1] if steps else '?'}")
    if not good:
        print("\n".join(["host:", *host_results, "friend:", *friend_results, *problems[:12]]))
sys.exit(failed)
