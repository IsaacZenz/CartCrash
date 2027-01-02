# Cart Crash Test

Milestone 4 of the cart crash game: shop, build, ride, crash, grab scrap, fight, and go again.

Each run is one big crash. Then you have 60 seconds to grab scrap before you rebuild and go again, until you knock out the rival's Little Guy and keep yours, or give up.

Made with Godot 4.7.2. To change it, open `project.godot` in that version and press F5.
[CODE_GUIDE.md](CODE_GUIDE.md) says where everything is. [CREDITS.md](CREDITS.md) lists the
free models and textures it uses.

## Starting

The game opens on a menu: play alone, host a game, join a game, or quit. Playing alone and hosting
each have their own saved game, with Continue and New Game. New Game asks before it erases
anything. When you join a friend, the game is saved on their computer. Then you choose who to be: Hank, June, Otis, Dolores, Gus or Mabel. Go through them with the arrows, or with A and D. In an online
game everyone is someone else, so a person who is taken can't be picked. The game remembers
who you were.

**Test game** in the menu is for trying things out. Every part is unlocked, and cash, materials and
fortune tokens never run out. It has its own save and its own wardrobe, so nothing in it touches your
real games or prizes. Friends can join it, by pressing O and then "Host a game", and nothing they win
there is real either.

Esc opens the pause menu. Alone, the game stops until you go on. With friends it keeps going, but
your keys and mouse do nothing until you close the menu. From there you can exit to the start
menu. Your cart, materials and unlocked parts are kept, dents included. The rival isn't.

New players get short tips, one at a time, with an arrow over what to use next. They come in any round,
so friends who join later learn too, and each tip goes away once you did it. "Tips" in the pause menu turns
them off, or starts them again. The very first rival is an easy one to practice on.

## Building

You start at the hilltop with a plain wooden box on wheels. Stick anything anywhere, at any
angle. Parts come from the scrap shop, the stand with the striped roof. You pay when you stick
a part on, so changing your mind is free. Your cart and materials are saved as you build.

- Every kind of part has its own tab. What a cart needs to roll starts with something free, such
  as the wooden wheel. The first building boards are unlocked and cost 1 or 2 wood. The first
  part of every other kind takes $5 to unlock.
- Cash unlocks the next step of a branch. Many branches split, so you can choose which way to go
  first by the grey pictures further on. Only a step you can unlock now shows its price, and a
  green tab has one you can pay for.
- Unlocking gives you one for free. After that each costs materials. Steering and cart bases cost
  materials from the first one, because a cart has only one of each.
- Bones buy some of the best parts, such as a throne, a turtle shell and a dragon skull that breathes fire.
- A perfect part from a rival works even if you haven't unlocked that kind yet, but only that one.
- Z also undoes unlocking, and gives the cash back.
- The two special buys at the top are half price and change after every run. There is only one of each,
  and it can be a part you haven't unlocked yet. You don't need cash for it, but it doesn't unlock
  that kind either. Cart bases are never on sale.
- To sell a part for half its price, pick it up from the cart, carry it to the shopkeeper and
  press E. Throwing it away with X gives nothing. Undo gives back everything.
- Everyone can be in the shop at the same time, to buy and to sell. The team shares its cash and
  materials, so when a friend spends the last of them you hear that it is gone.

| Key | Does |
| --- | --- |
| WASD, mouse | Walk and look. Shift is faster, Space jumps, C crouches |
| E or Tab | Shop, when you are at the stand. A right click on it works too. E also works at the fortune teller, the mirror and the start lever |
| Right click | Pick up a part with everything on it, or put it back |
| Left click | Stick on the part you hold |
| Mouse wheel | Turn it. With Shift it tips forward, and with Ctrl sideways |
| T | Turn it straight again |
| Q | Switch snapping on or off. Off also turns in smaller steps |
| X | Throw the part away |
| Z | Undo |
| Esc | Pause menu |

When the cart is ready, pull the big lever in front of it, under the START sign. Anyone in the team
can. After three seconds building is over, and two seconds later the cart leaves by itself. Someone who
isn't ready presses E during the countdown, from anywhere. On the hill, Space leaves right away and
B goes back to building.

A cart has exactly one steering wheel, and whoever drives sits behind it. To drive from another
seat, put the steering wheel there, and whoever sat there swaps with you. A pot lid is free.
Handlebars, a junk car wheel and a race wheel each steer better, and there are odder ones. The wheels on the road count
too: wooden ones and huge ones turn slowly, light ones turn quickly. The top of the screen shows
what it adds up to. Steadiness is the other half: the free parts have slop, answer late and pull
from side to side, so you have to steer against them. Better ones go where you point them.

Everyone starts on a metal pail, which barely keeps them on the cart. A stool, a chair and a car
seat each hold better, last longer and weigh more. The straps of a car seat or a race seat also
hold upside down.
To change a seat, point the new one at the old one or at whoever sits there. The old one is
traded in for half its price. Rivals get a stool or a chair too, once you have beaten a few.

Boosters go on the rear and push the cart the way they point: from a shaken bottle of
cola to a rocket engine. Some push hard and briefly, others softly and for long. The digger scoop
goes on the front: fire it right as you crash, and it throws up the rival's cart. Each works once a
ride. Nothing fires without a control panel, which is free and goes on a seat. Alone, any seat but
the Little Guy's will do. With friends aboard, one of them sits at it.

The wooden arm is the simplest gadget. It stands on your cart and swings down by itself when you crash, onto
whatever is in front of it. The thump can shake people off their seats. It needs no key and no
control panel, and stands up again for the next ride. The top of the screen warns you when it would land on
your own people.

Saws never stop spinning, and cut whatever they lean against, people included, yours or theirs. They point away from what you stick them
to, so they work on the front and on the sides. Wheel spikes go on the outside of a wheel and turn with
it, and so do ordinary spikes that you stick on a wheel.

A swivel platform turns with everything on it. Put one seat on it and stick on whatever you like, such as
a pole for jousting or boards for a shield. During the ride, a friend sits there and swings it
with A and D. Each platform holds only so much weight, people not counted: 30 kg for the wooden one,
60 for iron, 120 for steel. The more is on it, the slower it turns. Tougher ones also hit harder. Mind your own cart:
what you swing hits your boards, your driver and your Little Guy just as hard. The top of the screen
says what is in the way. Alone, a platform stands still.

Big weapons go on a swivel platform, and whoever sits there aims with A and D and fires with Space. How
high to aim is done for you. Each fires once a ride, and is ready again for the next one.

| Weapon | Needs | Does |
| --- | --- | --- |
| Harpoon gun | Iron swivel | Sticks in the rival's cart, with a rope to yours that winds itself in. It tears off what it hit, or drags the carts together. You can't let go |
| Pirate cannon | Steel swivel | One heavy ball, through whatever is in its way |
| Wrecking ball crane | Steel swivel | Swing the arm to get the ball going. It never runs out |
| Tank turret | Tank hull as your base | A platform, a seat and the biggest gun in one. It shoves your own cart too |

The battle axe isn't fired. Stick it on the front of the seat on an iron swivel or better, and swing it
with A and D. It chops off what a pole would only bounce off, and keeps going.

All of them hurt your own cart and your own people just as much. Alone, the weapon points straight
ahead, and its number key fires it if you have a control panel.

Most junk is only heavy, but two kinds do something. A garden gnome shatters at a touch, and pays your
team $15 if it comes through a crash whole. A cart holds only one gnome. A caged chicken gets out in
the crash and chases the rivals for a while. Whoever it pecks drops everything and runs.

The ball with a line under it is your cart's balance point. It turns red when the cart will
tip over. A red part carries more than its join can hold in a crash.

## The fortune teller

Knock out a rival's Little Guy and keep yours, and every player gets a token. The booth on the
hilltop belongs to Professor Probably, a puppet and a stage magician who knows all. Probably. Press E there to pay with a token.
You get advice you can't use, and a prize:

- something to wear: one of 66 hats, glasses, ties, capes and worse. They are only for looks and
  protect you from nothing. After three prizes without a new one, the next is always new.
- or cash or materials for the team. An item you already have turns into cash too.

Press E at the mirror next to the gear shop to get dressed: one thing each for your head, face, neck and back.
Everyone in the game sees what you wear. Your items and tokens belong to you, not to a saved game.
They stay on your computer when you start a new game or play at a friend's.

## Winning the game

Beat the boss of the Mothership, the last place, and you beat the game. Everyone who played goes back to
Green Valley for the award ceremony: a podium, confetti, fireworks, and the rivals you beat cheering for
you. You all get a gold medal, clout goggles and the champion's crown, and you wear them right away. There is no
other way to get those three. After that you keep your cart and everything you unlocked, and the places start
over with tougher rivals.

## The gear shop

Everyone has one gear slot, and the gear shop sells what goes in it, for the team's cash. You can't
lose it, but to change it you sell it for half the price first.

| Gear | Price | Does |
| --- | --- | --- |
| Air horn | $35 | Press F once a run, and rivals close to you drop everything and run |
| Running shoes | $50 | A fifth faster |
| Baseball bat | $60 | Knocks someone out in one swing |
| Hockey pads | $75 | The first knockout only makes you stumble |
| Magnet glove | $90 | Loose metal flies to you |
| Vacuum cleaner | $100 | Sucks up small scrap and holds 4 pieces. Takes both hands |
| Pirate sword | $130 | Two hits for a knockout, and it may take a limb |
| Crossbow | $150 | Press F: one bolt, one knockout. Then fetch the bolt |

## Riding

| Key | Does |
| --- | --- |
| Space | Go, and go back to building after a result |
| A / D or arrow keys | Steer |
| S or down arrow | Brake |
| Space, on a swivel platform | Fire the weapon on it, once each ride |
| 1 to 9 | Fire a booster or a scoop, once each ride. The list on the right shows which key is which |
| V | Switch between third and first person |
| Mouse | Look around, in third person during the ride and the crash |
| Mouse wheel | Zoom in and out, in third person |
| B | Go back to building before a run |
| O | Play with friends |
| R | Give up: a clean cart, and back to the first rival of this place |
| N | Skip to the next place. Only for trying things out, and only for the host |
| K | Switch whether the rival keeps its damage between runs (starts off) |
| T | Watch the crash again, once the result is on the screen |
| F11 / Esc | Full screen / pause menu |

## Watching a crash again

Every run is recorded. After a crash, press T. Friends can too, each on their own screen, until the host goes on.
"Replays" in the start menu has your last 10 crashes, and every one with a star.

| Key | Does |
| --- | --- |
| Space | Pause, and go on |
| Left / Right arrow | Slower, down to 1/8 speed / faster, up to 4x |
| R | From the start |
| C | Another camera: the crash, your Little Guy, their Little Guy, or free |
| Mouse / wheel | Look around / zoom |
| W A S D, E and Q, Shift | Fly the free camera, up and down, faster. Works during a pause too |
| F | Star it, so it stays |
| H | Hide the words on the screen |
| Esc | Leave |

It can't play backwards. A replay only plays in the version of the game that recorded it.

## Places

There are seven, and each hill is longer than the last. Every place has four rivals and then a boss,
who pays double. Beat the boss and you move on to the next one.

| Place | On the road | Boss |
| --- | --- | --- |
| Green Valley | Nothing, so you can get used to steering | The Neighborhood Watch |
| Farmland | Cows, hay bales, picket fences. The farmer charges $15 for a cow | The County Fair |
| Downtown | Trash cans, cones, strollers, a hydrant. Parked cars and light posts stop you hard | The Board of Directors |
| Sahara Desert | Soft sand, boulders, cactuses, tumbleweeds, camels | The Chain Gang |
| Winter Mountain | Ice, polar bears, snowmen, rolling snowballs | Scotland Yard On Ice |
| Jungle Ruins | Swinging logs, spike traps, pillars, boulders, mud | The Cursed Galleon |
| The Mothership | Laser gates, robots, crates, slick spots | The Admiral |

After the Mothership it starts over with tougher rivals. If you give up with R, you go back to the
first rival of the place you are in.

### Who you meet

Each place brings someone new, and after that they keep showing up. Crews grow from one person to
four, but never more than two more than you are.

| Who | First seen | Watch out for |
| --- | --- | --- |
| Townsfolk | Green Valley | Nothing much. They want your scrap |
| Grannies | Farmland | Slow, but they throw purses |
| Farmers | Farmland | Pitchforks and hoes reach far |
| Businessmen | Downtown | A briefcase over the head |
| Construction workers | Downtown | Take twice as much, until the helmet flies off |
| Prisoners | Sahara Desert | Fast, and go for your cash first |
| Police officers | Winter Mountain | Come after you with batons |
| Pirates | Jungle Ruins | Swords take limbs |
| Space troopers | The Mothership | Slow lasers and bad aim. Jump over them |

## Grabbing scrap

After the crash you have 60 seconds. Pick things up and carry them to your blue bin.

| Key | Does |
| --- | --- |
| WASD, mouse | Run and look around |
| Space | Jump |
| Right click | Pick up what the screen names, or put down what you hold |
| Left click | Swing what you hold, throw a loose limb, or punch |
| V | Switch between third and first person |
| Enter | Head back early (host only) |

- Each hand holds one small thing. A big piece takes both hands and slows you down.
- The top right of the screen shows what is in each hand and what it is made of.
- Left click uses your right hand, as long as you still have it.
- Something that glows came off without a scratch. Bring it home to use it again for free.
- Rivals collect scrap for their red bin. They swing if you get close, and hold a grudge.
- A knockout lasts 5 seconds, and you drop everything. Hits land on friends too.
- With one leg you hop, with none you crawl, and with no arms your teeth hold
  one thing. With no arms or legs at all you can still roll slowly on your side.
  Everything grows back for the next run.
- Bones only come from loose arms and legs, so carry those home. They buy things nothing else can.
- Now and then a green wad of cash lies between the scrap. Each is worth $8.
- When a crash knocks your Little Guy off, a quarter of your team's cash falls out. Grab it back before
  the rivals do, because what stays behind is gone.
- The first rivals leave hardly any electrical scrap. You find more of it as they get more advanced.
- Beating a rival pays a prize: $50 for the first, $8 more for each one after that, up to $200.
  A boss pays double.
  Cash belongs to the whole team.

## Playing with friends

Up to four people can play, each on their own computer. One picks "Host a game" in the menu. The others
pick "Join a game" and paste the host's code. During a game, O does the same. Friends can
join and leave at any time. Whoever joins during a ride gets on at the next one. Everyone can build
at the same time, and the host says when it's done. You see your friends walk around the cart, with
their names and what they hold. A part in someone's hands is theirs until they put it back.

Anyone can drive. While you build, each seat shows who sits there, and whoever has the steering wheel
drives. Pick it up and stick it on someone else's seat to let them drive. The host starts with it. Whoever
drives from another home feels a short delay. On a swivel platform it works too, but then nobody turns
that platform. Everyone else has a job:

- At the control panel you fire the boosters and the scoop with the number keys. Put the panel on
  someone's seat to choose who that is.
- On a swivel platform you swing it with A and D. Every platform with a seat is for another friend.
- Anywhere else you lean with A and D, to keep the cart from tipping. The one at the panel can too.

It works between homes, without an account or anything else to install:

1. The host clicks "Copy the code for your friends", while choosing a person or later behind O, and sends it to them, in a chat for example. The
   code is long, so paste it. It is new every time you host, so an old one doesn't work.
2. The friend copies it, opens "Join a game" and presses Join. The code is already filled in.

Everyone needs the same version of the game and an internet connection. The `.exe` is all
a friend needs. About one in ten connections can't
go straight from home to home. Those go through a free public server of the makers of Iroh, and may be slower.

Without internet, press O and pick "No internet? Host for your home only". "Host a game" switches back to a code. Then friends at home type the address
that the host sees. Windows may ask the host to let the game through the firewall. Say yes for private
networks.

After each run, a friend's screen says whether it saw the same result as the host, and how
long the delay is.

To try it on one computer, open the game twice, pick "No internet? Host for your home only" in one and
join `127.0.0.1` in the other.

## Versus: battle your friends

Two teams of players, each with a cart of their own. Pick "Versus: battle your friends" in the menu and send them the
code. They pick "Join a game" as usual. Up to four can play: 1v1, 2v2, 1v2 or 1v3.

- **Lobby.** Everyone can switch sides, and the host can move the others too. The host is always blue, picks the place
  (or another one each round), and starts.
- **Building.** Each team has its own workshop and its own shop, and nobody sees what the other team builds. The old
  computer shows their cart as it was after the last crash. You have 5 minutes in the first round and 3 after that.
  Pull the lever when you are ready. Once both teams have, it starts.
- **The round.** You win it by knocking out their Little Guy and keeping yours. If both come off, or
  neither does, nobody gets the win, and it goes on with the scrap and the next round as always. When nobody fell for
  two rounds in a row, both Little Guys sit looser each round until someone does.
- **Scrap.** Boxes beside the road burst in the crash, and both teams grab what they can and bring it to their own bin.
  Someone who just got up has a bubble around them for 3 seconds, and nothing hurts them until they swing.
- **Money.** Both teams get the same cash every round, won or lost. Other cash only lies on the ground. A
  smaller team gets two or three times as much for its scrap.
- The first to win 3 rounds wins the match, and stands on the podium while the others watch. There is no prize.
- If the carts miss each other, they go again. After a second miss everyone gets to build again.
- If everyone on a team leaves, the host can go on with the match later.

It doesn't touch your saved games. Rails guide both carts together in the valley, so that you meet.

## How a duel goes

- Hits wear parts down, and worn-out parts fall off. Broken parts are gone for good.
- Wheels, seats, the steering wheel and the floor come back as free basic parts, as long as what held them is
  still there. A seat that has lost its place moves to a free spot.
- Something that hangs lower than the wheels digs into the dirt and slows you down.
- The rival carries cargo that isn't part of its cart. A harder hit knocks more of it loose,
  and a rival carries less each time you go again.
