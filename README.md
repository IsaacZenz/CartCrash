# Cart Crash Test

Milestone 3 of the cart crash game: build any cart you like, then crash it into a rival.

Each run is one big crash. You rebuild what is left of your cart and go again, until you knock out the rival's Little Guy and keep yours, or give up.

Made with Godot 4.7.2. To change it, open `project.godot` in that version and press F5.
[CODE_GUIDE.md](CODE_GUIDE.md) says where everything is. [CREDITS.md](CREDITS.md) lists the
free models and textures it uses.

## Building

You start at the hilltop with a plain wooden box on wheels. Stick anything anywhere, at any
angle. Every part is free for now, because the shop comes later. Your cart is saved as you build.

| Key | Does |
| --- | --- |
| WASD, mouse | Walk and look. Shift is faster, Space jumps, C crouches |
| E or Tab | Open the parts list |
| Right click | Pick up a part with everything on it, or put it back |
| Left click | Stick on the part you hold |
| Mouse wheel | Turn it. With Shift it tips forward, and with Ctrl sideways |
| T | Turn it straight again |
| Q | Switch snapping on or off. Off also turns in smaller steps |
| X | Throw the part away |
| Z | Undo |
| Enter | Done building |
| Esc | Free the mouse. Press it again to quit |

The ball with a line under it is your cart's balance point. It turns red when the cart will
tip over. A red part carries more than its join can hold in a crash.

## Riding

| Key | Does |
| --- | --- |
| Space | Go, and go back to building after a result |
| A / D or arrow keys | Steer |
| S or down arrow | Brake |
| V | Switch between third and first person |
| Mouse | Look around, in third person during the ride and the crash |
| Mouse wheel | Zoom in and out, in third person |
| B | Go back to building before a run |
| O | Play with a friend |
| R | Give up and start over with a clean cart and a new rival |
| K | Switch whether the rival keeps its damage between runs (starts off) |
| F11 / Esc | Full screen / quit |

## Playing with a friend

One person presses O and picks "Host a game". The other presses O, types the address the host
sees, and picks "Join". Both can build at the same time, and the host says when it's done.
The host drives. The friend sits beside them and leans with A and D
to keep the cart from tipping.

For now both computers have to be on the same home network, and need the same version of
the game. Windows may ask the host to let the game through the firewall. Say yes for private
networks.

To try it on one computer, open the game twice and join `127.0.0.1`.

## How a duel goes

- Hits wear parts down, and worn-out parts fall off. Broken parts are gone for good.
- Wheels, seats and the floor come back as free basic parts, as long as what held them is
  still there. A seat that has lost its place moves to a free spot.
- Something that hangs lower than the wheels digs into the dirt and slows you down.
- The rival carries cargo that isn't part of its cart. A harder hit knocks more of it loose,
  and a rival carries less each time you go again. Picking it up comes in a later milestone.
