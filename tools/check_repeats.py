"""Plays each game twice with the same seed, in two copies of Godot, and prints the first physics tick where
the two carts aren't in exactly the same place. Fails when there is one. Run by tools/check.sh.

python3 tools/check_repeats.py                              the GAMES below
python3 tools/check_repeats.py --rounds=3 --cart=Brick      any flags of the automatic test, see CODE_GUIDE.md
python3 tools/check_repeats.py --fps 60 60                  both copies at the same frame rate

By default the copies draw a different number of frames. That also catches what would only differ between two
computers, such as something in _process() that moves a cart.
"""
import argparse
import concurrent.futures
import os
import pathlib
import subprocess
import sys
import tempfile

GAMES = [
    "--rounds=2 --cart=Box --seed=1",
    "--rounds=2 --base=banana_base --build=40 --seed=1",
    "--rounds=2 --level=27 --wheel=race_wheel --seed=5",
    "--rounds=3 --people=4 --level=17 --seed=7",
]
COLUMNS = ["run", "tick", "phase", "slow motion", "your cart", "the rival's cart", "other things"]
CARTS = slice(0, 6)


def play(flags, fps, track):
    command = ["godot", "--headless", "--fixed-fps", str(fps), "--", *flags, f"--track={track}"]
    done = subprocess.run(command, capture_output=True, text=True, stdin=subprocess.DEVNULL)
    if "SCRIPT ERROR" in done.stdout + done.stderr or not track.exists():
        sys.exit(f"The game went wrong:\n{done.stdout}{done.stderr}")
    return [line.split("\t") for line in track.read_text().splitlines()]


def first_difference(one, two, columns=slice(None)):
    """What differs first, in words, or None."""
    for a, b in zip(one, two):
        if a[columns] != b[columns]:
            what = ", ".join(name for name, x, y in zip(COLUMNS[columns], a[columns], b[columns]) if x != y)
            return f"run {a[0]}, tick {a[1]} ({a[2].lower()}): {what}"
    return None if len(one) == len(two) else f"one copy stopped after {len(one)} ticks, the other after {len(two)}"


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--fps", nargs=2, type=int, default=[120, 240], help="frames a second of each copy")
    options, flags = parser.parse_known_args()
    games = [flags] if flags else [game.split() for game in GAMES]
    os.chdir(pathlib.Path(__file__).parent.parent)
    subprocess.run(["godot", "--headless", "--import"], capture_output=True, stdin=subprocess.DEVNULL)
    failed = False
    with tempfile.TemporaryDirectory() as folder, concurrent.futures.ThreadPoolExecutor(4) as pool:
        copies = [[pool.submit(play, game, fps, pathlib.Path(folder, f"{number}-{copy}"))
                   for copy, fps in enumerate(options.fps)] for number, game in enumerate(games)]
        for game, (one, two) in zip(games, copies):
            one, two = one.result(), two.result()
            carts = first_difference(one, two, CARTS)
            failed |= carts is not None
            print(f"{' '.join(game)}\n  carts: {carts or f'the same for all {len(one)} ticks'}"
                  f"\n  everything else: {first_difference(one, two) or 'the same'}", flush=True)
    print("FAILED: a seed doesn't repeat." if failed else "REPEATS all good")
    sys.exit(failed)


main()
