# Cart Crash Test

Milestone 1 of the cart crash game: two carts, one valley, one question. Is the crash fun?

Made with Godot 4.7.2. To change it, open `project.godot` in that version and press F5.

## Controls

| Key | Does |
| --- | --- |
| Space | Go, and crash again after a result |
| A / D or arrow keys | Steer |
| S or down arrow | Brake |
| 1, 2, 3 | Pick Soapbox, Brick or Lancer |
| R | New crash at any time |
| F11 / Esc | Full screen / quit |

## Where things are

| File | What to change there |
| --- | --- |
| `scripts/part_catalog.gd` | Every part's weight and strength, and the cart layouts |
| `scripts/cart.gd` | Rolling, steering and how parts break |
| `scripts/hill.gd` | Hill height, width and shape |
| `scripts/main.gd` | Rounds, camera, slow motion and crash effects |

A cart is one physics object plus a list of what is attached to what. In a hit, both
carts feel the same force, limited by the weaker of the two parts that touch. So the
stronger part wins, and weak parts work as a crumple zone.

## Automatic test

`godot --headless --fixed-fps 60 -- --rounds=20 --seed=1 --cart=Brick --aim=0`

Plays rounds without a person and prints what broke. `--aim` shifts the hit sideways in
metres. `--mirror` gives both sides the same cart, to check neither has an edge.
