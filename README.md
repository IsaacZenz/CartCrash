# Cart Crash Test

Milestone 1 of the cart crash game: two carts, one valley, one question. Is the crash fun?

Each run is one big crash. What is left of your cart gets patched up and goes again,
until you knock out the rival's Little Guy and keep yours, or give up.

Made with Godot 4.7.2. To change it, open `project.godot` in that version and press F5.

## Controls

| Key | Does |
| --- | --- |
| Space | Go, and patch up and go again after a result |
| A / D or arrow keys | Steer |
| S or down arrow | Brake |
| 1, 2, 3 | Start over with Soapbox, Brick or Lancer |
| R | Give up and start over with a clean cart and a new rival |
| K | Switch whether the rival keeps its damage between runs (starts off) |
| F11 / Esc | Full screen / quit |

## Where things are

| File | What to change there |
| --- | --- |
| `scripts/part_catalog.gd` | Every part's weight and strength, the cart layouts, and how carts are patched up |
| `scripts/cart.gd` | Rolling, steering, and how parts wear and break (`WEAR`, `WANDER`, `ARM_FORCE`) |
| `scripts/ragdoll.gd` | Thrown people: joints and arms coming off |
| `scripts/hill.gd` | Hill height, width and shape |
| `scripts/main.gd` | Runs, camera, slow motion and crash effects |

A cart is one physics object plus a list of what is attached to what. In a hit, both
carts feel the same force, limited by the weaker of the two parts that touch. So the
stronger part wins, and weak parts work as a crumple zone. Hits wear a part down, and it
only falls off once it is worn out. People are thrown more easily than parts.

Broken parts are gone for good. Anything a cart needs to roll comes back as a basic part,
and one random piece of scrap is bolted on crooked before each run.

## Automatic test

`godot --headless --fixed-fps 60 -- --rounds=20 --seed=1 --cart=Brick --aim=0`

Plays runs without a person and prints what broke. `--aim` shifts the hit sideways in
metres. `--mirror` gives both sides the same cart, to check neither has an edge. `--worn-rival` keeps the rival's damage between runs.
