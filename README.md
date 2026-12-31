# Cart Crash Test

Milestone 2 of the cart crash game: two carts, one valley, and a friend in the seat beside you.

Each run is one big crash. What is left of your cart gets patched up and goes again,
until you knock out the rival's Little Guy and keep yours, or give up.

Made with Godot 4.7.2. To change it, open `project.godot` in that version and press F5.
[CODE_GUIDE.md](CODE_GUIDE.md) says where everything is. [CREDITS.md](CREDITS.md) lists the
free models and textures it uses.

## Controls

| Key | Does |
| --- | --- |
| Space | Go, and patch up and go again after a result |
| A / D or arrow keys | Steer |
| S or down arrow | Brake |
| V | Switch between third and first person |
| Mouse | Look around, in third person during the ride and the crash |
| Mouse wheel | Zoom in and out, in third person |
| 1, 2, 3 | Start over with Soapbox, Brick or Lancer |
| O | Play with a friend |
| R | Give up and start over with a clean cart and a new rival |
| K | Switch whether the rival keeps its damage between runs (starts off) |
| F11 / Esc | Full screen / quit |

## Playing with a friend

One person presses O and picks "Host a game". The other presses O, types the address the host
sees, and picks "Join". The host drives. The friend sits beside them and leans with A and D
to keep the cart from tipping.

For now both computers have to be on the same home network, and need the same version of
the game. Windows may ask the host to let the game through the firewall. Say yes for private
networks.

To try it on one computer, open the game twice and join `127.0.0.1`.

## How a duel goes

- Hits wear parts down, and worn-out parts fall off. Broken parts are gone for good.
- Anything a cart needs to roll comes back as a basic part, and one random piece of scrap is
  bolted on crooked before each run.
- The rival carries cargo that isn't part of its cart. A harder hit knocks more of it loose,
  and a rival carries less each time you go again. Picking it up comes in a later milestone.
