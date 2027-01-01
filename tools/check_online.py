"""Plays runs between copies of the game and checks that all of them saw the same results.

python3 tools/check_online.py [--runs 3] [--good]
Two pairs and a group of four play at once, each friend through a pretend connection (see
bad_network.py). In the group, everyone joins while the host is building, and one friend leaves
during the last ride.
--good uses a direct line instead. Needs Godot as "godot".
--far joins with codes, the way friends in other homes do, so it needs internet. --game=CartCrash.exe
plays an exported game instead of this folder.
"""
import math
import re
import subprocess
import sys
import tempfile
import time

RUNS = int(sys.argv[sys.argv.index("--runs") + 1]) if "--runs" in sys.argv else 3
FAR = "--far" in sys.argv
GOOD = "--good" in sys.argv or FAR
GAME = ([flag.split("=", 1)[1] for flag in sys.argv if flag.startswith("--game=")] or ["godot"])[0]
# Delay one way (ms), extra delay at random (ms), packets lost (%).
LINES = {"Soapbox": (30, 10, 1), "Brick": (60, 30, 3), "Lancer": (100, 60, 8)}
TIME_LIMIT = 60 + RUNS * 35


def start(*flags):
    log = tempfile.NamedTemporaryFile("w+", delete=False)
    return subprocess.Popen([GAME, "--headless", "--", *flags], stdout=log, stderr=log), log


def read_along(log):
    with open(log.name) as copy:
        return copy.read()


def finish(game, log):
    try:
        game.wait(TIME_LIMIT)
    except subprocess.TimeoutExpired:
        game.kill()
        game.wait()
    log.seek(0)
    return log.read()


def code_of(log):
    """Waits for the code that the host would send to friends."""
    for _ in range(60):
        time.sleep(1)
        # Another handle, because reading this one would move where the host writes.
        code = re.search(r"^CODE (\S+)", read_along(log), re.M)
        if code:
            return code[1]
    sys.exit("The host got no code")


FULL = "Brick"
PEOPLE = {FULL: ["june", "dolores", "otis"]}


def find(pattern, log):
    return re.findall(pattern, log, re.M)


def same_turns(mine, theirs):
    """Both say the platform is on or off, and turned about the same way."""
    return len(mine) == len(theirs) and all(
        a[0] == b[0] and (a[0] == "off" or abs(math.remainder(float(a[1]) - float(b[1]), math.tau)) < 0.15)
        for a, b in zip(mine, theirs))


def always_tipped(log):
    """In every run the cart threw off all friends before they could fire anything."""
    return len(find(r"^TIPPED", log)) >= len(find(r"^RESULT", log))


def compare(host_log, log, is_leaver):
    """What a friend saw differently from the host."""
    problems = []
    for word in ("RESULT", "TRICK", "FIRED", "SAWED", "CREW", "SHOT", "HAT", "SPOILS", "LEVER", "ARM"):
        ours, theirs = find(rf"^{word}.*", host_log), find(rf"^{word}.*", log)
        if is_leaver:
            ours = ours[:len(theirs)]
        # Carts that miss each other leave nobody on foot.
        may_be_empty = word in ("CREW", "SHOT", "HAT", "SPOILS") or (word == "FIRED" and always_tipped(host_log))
        if ours != theirs or not (ours or may_be_empty):
            problems.append(f"{word} differs: host {ours}, friend {theirs}")
    ours, theirs = (find(r"^PLATFORM (\w+) (\S+)", text) for text in (host_log, log))
    if is_leaver:
        ours = ours[:len(theirs)]
    if not same_turns(ours, theirs) or not ours:
        problems.append(f"The platform differs: host {ours}, friend {theirs}")
    gear = r"^(?:GEAR|GEARED|TANK) .*"
    ours, theirs = find(gear, host_log), find(gear, log)
    if is_leaver:
        ours = ours[:len(theirs)]
    if ours != theirs or not ours:
        problems.append(f"The gear differs: host {ours}, friend {theirs}")
    if "UNLOCKED" not in log:
        problems.append("Unlocking a part didn't reach this friend")
    return problems


groups = []
for number, (cart, line) in enumerate(LINES.items()):
    port = 24600 + number * 10
    people = PEOPLE.get(cart, ["dolores"])
    host = start(f"--online-host={'far' if FAR else port}", f"--runs={RUNS}", f"--cart={cart}", f"--seed={number + 1}",
                 f"--friends={len(people)}")
    code = code_of(host[1]) if FAR else ""
    friends, networks = [], []
    for place, person in enumerate(people):
        address = port if GOOD else port + 1 + place
        if not GOOD:
            flags = [str(value) for value in (address, port, *line)]
            networks.append(subprocess.Popen([sys.executable, "tools/bad_network.py", *flags]))
        quits = [f"--quits-in={RUNS}"] if len(people) > 1 and place == len(people) - 1 and RUNS > 1 else []
        friends.append(start(f"--online-join={code or f'127.0.0.1:{address}'}", f"--plays={person}", *quits))
    groups.append((cart, line, people, host, friends, networks))

failed = False
shots = 0
spoils = 0
guns = []
tipped = []
for cart, line, people, host, friends, networks in groups:
    host_log = finish(*host)
    logs = [finish(*friend) for friend in friends]
    for network in networks:
        network.kill()
    results = find(r"^RESULT.*", host_log)
    shots += len(find(r"^SHOT", host_log))
    spoils += len(find(r"^SPOILS", host_log))
    tipped += [cart] if always_tipped(host_log) else []
    guns += find(r"^FIRED \d+ (harpoon_gun|pirate_cannon)", host_log)
    problems = find(r"^(?:SCRIPT ERROR|ERROR|DISAGREED).*", "\n".join([host_log, *logs]))
    # Quitting while a sound plays or a picture is made leaves a harmless note about it.
    problems = [problem for problem in problems if not re.search("(in use|leaked) at exit", problem)]
    for place, log in enumerate(logs):
        is_leaver = len(people) > 1 and place == len(people) - 1 and RUNS > 1
        problems += [f"{people[place]}: {problem}" for problem in compare(host_log, log, is_leaver)]
    # Before each run everyone sticks three parts on the cart.
    asked = host_log.count("FRIEND ASKED add")
    if asked < RUNS * 2 * len(people):
        problems.append(f"Friends only built {asked} times")
    bought = find(r"^GEAR .*", host_log)
    # On a slow computer, someone may still be arriving while the others build for the first run.
    if not bought or '"driver": "vacuum"' not in bought[-1] or bought[-1].count("crossbow") != len(people):
        problems.append(f"Not everyone got the gear they bought: {bought}")
    if not find(r"^GEARED .*shoot", host_log):
        problems.append("No friend's crossbow fired")
    pulls = find(r"^LEVER (\w+) (\w+)", host_log)
    if ("hank", "true") not in pulls or "false" not in [pull[1] for pull in pulls]:
        problems.append(f"Nobody stopped the lever: {pulls}")
    if RUNS > 1 and ("dolores", "true") not in pulls:
        problems.append("The friend couldn't pull the lever")
    if len(results) != RUNS:
        problems.append(f"{len(results)} of {RUNS} runs finished")
    elif sorted(results[0].split("cast ")[1].split(",")) != sorted(["hank", *people]):
        problems.append("Not everyone plays who they picked: " + results[0])
    failed = failed or bool(problems)
    steps = [find(r"^SMOOTH worst step (.*)", log) for log in logs]
    print(f"{cart}, {len(people) + 1} players, {'by code' if FAR else 'direct' if GOOD else line}: "
          f"{'PROBLEM' if problems else 'same results'}, {len(results)} runs, "
          f"worst step {' / '.join(step[-1] if step else '?' for step in steps)}")
    if problems:
        print("\n".join(problems[:12]))
if not spoils:
    print("The farmer and the banker never got on their feet, so what they lose wasn't checked")
# The friends fire them, as soon as the ride has started.
if tipped:
    print("These tipped over before a friend could fire, so that part wasn't checked:", ", ".join(tipped))
if len(set(guns)) < 2 - len({"Soapbox", "Brick"} & set(tipped)):
    print("A friend's big weapon didn't fire, only:", guns)
    failed = True
if not shots:
    print("No rival got on their feet in any run, so that part wasn't checked")
    failed = True
sys.exit(failed)
