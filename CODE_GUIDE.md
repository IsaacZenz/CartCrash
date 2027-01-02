# Code guide

## Rules

- One job per file. Most files are under 120 lines, and `tools/check_sizes.py` fails past
  200 lines, or 40 lines in one function.
- Numbers that are about a part live in that part's data file. Other numbers are named
  constants at the top of the file that uses them.
- Folders tell each other about events with signals. `fight_flow/main.gd` connects them.
- Comments say why, or what isn't obvious. They don't repeat the code.
- Before saving a change, run `bash tools/check.sh`. It checks sizes and style, then plays
  24 runs by itself, tests the workshop, the shop, gear, unlocking, special buys, cart bases, selling, seats,
  saws, spikes, the scoop, swivel platforms, the wooden arm, the battle axe, weapons, kinds of rivals, the kinds of blows, the fortune teller and wardrobe, the award ceremony, the replays, what hurts your own side, the carts of rivals and the computer, running around, odd carts, junk and every single part, crews of four, places and bosses,
  checks that a seed repeats, and plays 6 runs between two to four copies of the game.
- GitHub runs the quick part on every pull request: sizes, style, whether every test is listed, and one short game. Every night it
  runs all of `tools/check.sh` on `main`. Both are in `.github/workflows`.

## Folders

| Folder | Its job | Start with |
| --- | --- | --- |
| `fight_flow` | The way into a game, then the run: go, ride, crash, scavenge, result, next run. Who steers, and what you earn | `crash_run.gd` |
| `cart` | One cart: rolling, damage, parts and people coming off | `cart.gd` |
| `parts` | Every part: `data` has the numbers, `looks` has the models | `part_def.gd` |
| `building` | The rules of building: changing a plan, where parts go, what fits, balance, patching up | `blueprint.gd` |
| `workshop` | The hilltop where you build: walking, holding, pointing | `workshop.gd` |
| `shop` | Cash, materials, prices, unlocking, special buys and who came too late | `shop.gd` |
| `scavenging` | The 60 seconds after a crash: what lies around, carrying it, the bins | `scavenge.gd` |
| `gear` | The one thing in everyone's gear slot: `data` has the prices, `looks` the models, `uses` what each does on foot | `gear_use.gd` |
| `fighting` | Swings, hits, weapons, thrown limbs, and things that fly: purses and lasers | `brawler.gd` |
| `saving` | Saved games: one for playing alone, one for hosting, one for testing. And who you were | `progress.gd` |
| `rivals` | Every rival cart by place (`carts`), their crews, the kinds of rivals, and how they drive and think on foot | `rival_cast.gd` |
| `computer` | The old computer in the workshop that shows the next rival's cart and warns about it | `computer_corner.gd` |
| `lessons` | Teaching new players: what to learn, when, and who knows it already | `teacher.gd` |
| `guns` | The big weapons on swivel platforms: `data` has the numbers of each shot. Shells, the rope and the crane's ball | `guns.gd` |
| `chickens` | Chickens that got out of their cage | `coop.gd` |
| `cargo` | Loose scrap that bursts out of the rival's cart, and your cash when it falls out | `cargo_load.gd` |
| `players` | People: models, floppy bodies, walking, limbs coming off | `body_plan.gd` |
| `places` | The seven places: `data` has the numbers, `scenery` the models, `shaders` the ground. And which one you are in | `level.gd` |
| `obstacles` | Things on the road that you can hit, and traps: `data` has the numbers, `looks` the models | `course.gd` |
| `camera` | One file per view, and `camera_rig.gd` picks between them. `mouse_look.gd` adds up what the mouse did | `camera_rig.gd` |
| `effects` | Sounds, puffs and slow motion | `crash_effects.gd` |
| `versus` | A match between two teams of players: lobby, clock, rounds and words | `bout.gd` |
| `replays` | Recording every run, the files, and the theatre where you watch one again | `box_office.gd` |
| `online` | Hosting, joining, and showing a friend the same crash | `online.gd` |
| `screens` | Words and boxes on the screen | `hud.gd` |
| `hats` | Fortune teller, tokens, and everything you can wear for looks | `vanity.gd` |
| `ceremony` | The party after you beat the last boss: podium, crowd, confetti, camera | `ceremony.gd` |
| `shared` | Shapes, materials and physics layers that everything uses | `finishes.gd` |
| `tests` | Plays runs without a person | `test_runner.gd` |
| `tools` | Checks, and the scripts that made the sounds, people and textures | `check.sh` |

## Common changes

**Tune a part.** Double-click its file in `parts/data` in Godot and change the numbers.

**Add a part.**
1. Copy a file in `parts/data` and rename it. The file name is the part's name.
2. Set its size, mass, strength, color and finish. Finishes are listed in `shared/finishes.gd`.
3. Pick a model from `parts/looks`, or copy `block.gd` there and change `build()`.
4. Set `family` and `about`. That puts it in the parts list, picture included.
5. Set `cost`, such as `{"wood": 4}`. Without one the part is free. Its scrap is worth half.
6. Set `unlock_price` and `comes_after`, which put it in a branch. See below.
7. Optional: `points_out` for things that stick out like a spike, `sharpness` for how much
   harder it wears what it hits, `steering` for steering wheels,
   `most_on_cart` when a cart may have only so many of it,
   and `turning` for how well a wheel follows them.

**Add a step to a branch, or start a new branch.** In the part's data file, set `unlock_price` to
the cash it takes and `comes_after` to the part before it. That is all: the shop draws the branch
by itself. Parts with the same `comes_after` split the branch into paths, and `screens/branch_tree.gd`
draws the lines. Three paths side by side and seven steps in a row fit without scrolling. Taking one path doesn't close
the other. If that should change, `is_next()` in `shop/shop.gd` is the only place.

The first part of a family has no `comes_after`, and costs $5 and 1 or 2 of a material. Only what
a cart can't roll without (wheels, steering, bases, seats) starts unlocked and free, and the first
building boards start unlocked but not free. The unlock test checks this. A new family also
needs a name in `FAMILIES` in `screens/shop_panel.gd`, which gives it a tab.

**Change how the shop looks.** The colors and boxes are in `screens/shop_look.gd`. The sale box is
`sale_box.gd`, and one part is `part_button.gd`.

**Change what a shopkeeper does when you buy or sell.** `KINDS` in `workshop/keeper.gd` says which act
belongs to which deal, and the acts are in `workshop/keeper_acts.gd`. The shop counts its deals
(`shop/deals.gd`), so friends see the same. The menu has a live window on the shopkeeper,
`screens/keeper_window.gd`.

**Add something to the gear shop.** Copy a file in `gear/data`. Its name is the gear's name, and the shop
shows it by itself. `look` is a script in `gear/looks`, with `show()` for the shop and `wear()` for
hanging it on someone. `use` is a script in `gear/uses`, for what it does on foot. A plain weapon
needs neither: set `weapon` to a file in `fighting/weapons`. Nothing goes on the head, because hats are
only for looks. When it does something others should see or hear, call `crowd.use_gear()`, and add the word to
`gear/gear_events.gd` for the picture and `effects/gear_effects.gd` for the sound. That also
sends it to friends.

**Change a place, or add one.** Each place is a file in `places/data`: how long and steep the hill
is, how the road winds, its light, sky, ground and scenery, what stands on the road, who is new
there, and the boss's name, base and weapon. To add one, copy a file and put its name in `ORDER` in
`places/level.gd`. That list is also the order you travel in. New scenery is a script in
`places/scenery`, and the place names the ones it uses.

**Add an obstacle.** Copy a file in `obstacles/data` and pick how it moves: it stands, crosses, rolls,
swings or is a trap. Its model is a script in `obstacles/looks`. Then name it in a place's
`obstacles`, with how many there are on each side of the valley. Ice, sand, mud and oil are `KINDS`
in `places/patches.gd`, and go in a place's `patches`.

**Put words on the screen.** Everything is a `SignBoard`, wood or paper, with letters from
`screens/sign_look.gd`. Menus use `ShopLook.theme()`. `Spots.put()` gives it a corner. `KeyHints.say("E: shop     X: throw away")`
draws the keys by itself. Use
`Words.layer()` as the root, which also gives the chosen text size. Messages that come and go open
through `PopUps`, so only one shows at a time. A hint for a key goes
away once someone used it a few times: `KnownKeys.TIMES`. Show only what someone can do right now, and add every key to the `KEYS` of
that screen, which Tab lists. `-- --hud-pictures --shots=/tmp/pictures` takes a picture of each
screen, and `--menu-pictures=front` or `=shops` of the menus. What E does at a spot on the hilltop is
the `hint()` of that spot, and `workshop.gd` gathers them.

**Add a person to choose from.** Describe them in `tools/make_art/make_people.py`, make the model
(see the end of this guide), and add their name and a line about them to `PLAYABLE` in
`players/crew.gd`. The screen and the online game pick it up from there. Put their measures in
`hats/fit.gd` too, or hats float.

**Add a booster.** Give a part `push` (newtons), `burn` (seconds), `exhaust` and `trigger = "Boost"`.
It pushes towards its own front, and the flame comes out of its back.

**Add something fragile.** Set `is_fragile`, and it shatters at the first knock harder than 0.6 times
its `strength`, leaving nothing behind. `survival_bonus` is the cash your team gets if it comes
through a crash whole. Only one part a run pays, see `survivor()` in `crash_run.gd`.

**Add a gadget that a key fires.** Give the part a `trigger`, which is the word on the screen. It
gets a number key and a row in the list by itself. `CartTriggers.pull()` starts whatever it does,
the way it lights a booster.

**Add something that hurts a cart.** Make a `Blow` and call `CartDamage.apply()`. See "How a hit works".

**Whatever does damage does it to everyone.** That is a rule of the game: new weapons hurt parts and
people, and your own side as well as the rivals. `-- --harm` checks it.

**Add a saw, or something else that keeps cutting.** Give a part `cuts`, which is how fast it wears down
what it leans against. `cart/cart_saws.gd` does the rest, to parts and to people. `sharpness` is still
what counts in a hit. In the model, put what spins in a `Spinner`.

**Add something for wheels.** `turns_with_wheel` makes a part go around with the wheel it is stuck to
(`cart/cart_hubs.gd`). Only the picture turns: what it hits is judged as if it stood still. With
`only_on_wheels` it goes nowhere else, and `building/wheel_mount.gd` picks its place.

**Add a scoop.** Give a part `lift` (newtons), `lift_time` (seconds) and a `trigger`. It throws up
whatever cart is in front of it (`cart/cart_scoops.gd`). The model needs a node called `Arms`, which
`effects/scoop_swing.gd` swings.

**Add something that swings down by itself.** Give a part `arm_length` (metres) and `arm_power` (what it can
break, next to the `strength` of parts). `cart/cart_arms.gd` sets it off when the cart crashes into the other one,
so it needs no key and no panel. The model needs a node called `Arm`, and `cart/arm_path.gd` says where it turns.
`ArmReach` warns in the workshop about what it will hit on your own cart.

**Add a swivel platform.** Copy `parts/data/iron_swivel.tres`. `swivel_holds` is how many kilograms
may stand on it, without people and the control panel. A stronger one (`strength`) also hits harder,
because a knock is never harder than the weakest join behind it can hold.

**Add something to chop with.** Give a part `chops`, which is how much it can break for each m/s of a swing. On a
swivel platform it takes off what isn't too strong and goes on, instead of bouncing off (`CartKnocks`).

**Add a big weapon.** Copy `parts/data/pirate_cannon.tres`. `shot` names a file in `guns/data` (`ShellKind`),
which says how fast, heavy and hard the shot is, and how much it kicks back. `muzzle` is where it
comes out, and `only_on_swivels` keeps it on platforms. Something with a `ball_rope` swings a ball
instead. See "How the big weapons work".

**Add or tune a kind of rival.** Each is a file in `rivals/kinds` (`RivalKind`): its people, weapons,
speed and habits, all numbers. Add a new one to `ORDER` in `rivals/rival_cast.gd`, and to a place, which brings it in. Its hat and other
things come from a script in `rivals/looks`, which hangs them on the model, so they come along when someone
is thrown or loses a limb. Someone in a crew is written as `granny/3`: the kind, and a number that
picks between its people and weapons. `Duel.rival_kinds` says which kinds may come, and
`RivalCast.crew_size()` how many.

**Add a rival cart, or change one.** Each place has a file in `rivals/carts` with its four carts and its boss.
A cart is a list of parts, written the short way that `rivals/cart_kit.gd` explains, plus `little` and `driver`:
where their seats stand, when that isn't the usual spot. `trick` picks the red picture on the computer, which is a
function called `_draw_` and its name in `computer/danger_icon.gd`. `hold` is how firmly the Little Guy sits, and a
cart with a strong weapon needs a lower one. `CartBook.pick` decides who comes next: nobody twice before you met
all four. Whatever has a trigger is fired by `rivals/rival_pilot.gd`, once a ride.

Vary where the Little Guy sits. Up high or right at the front they get a car seat and a firm join under it by
themselves (`rivals/sturdy_seat.gd`), or every bump would launch them. Something solid above their head (`CartCover`) takes most of the thump of a wooden
arm, so at least two carts in each place are open from above, or the arm would be worth nothing. Watch how hard a cart is with
`-- --rounds=6 --rival=Jail_Wagon --level=17 --front=wooden_arm`, next to another `--front`. `--rival=none` is a
plain cart. `-- --computer` checks that all of them roll and that nobody sits inside a wall.

**Add a weapon.** Copy a file in `fighting/weapons` and write its model in `fighting/looks`, with the grip
in the middle and the business end up. `walker.arm("sword")` hands it out, to rivals and players alike.
`limb_chance` is how often a limb comes off someone it knocks out.

With `can_be_taken` it falls out of a rival's hand in a knockout, and your team can pick it up
(`fighting/dropped_weapon.gd`). `wads` is the cash that bursts out of it, and then its look needs a
`build_open()`. `fighting/spoils.gd` does both.

**Add something that flies.** Copy a file in `fighting/shots`. `scavenge.shots.fire()` sends it off. It flies
by plain sums, so every computer sees the same, and only the host decides whom it hits. With
`hugs_ground` it follows the ground and can be jumped over.

**Make crashes gentler or wilder.**

| Constant | File | Now |
| --- | --- | --- |
| `WEAR`: how fast parts wear out | `cart/cart_part.gd` | 0.8 |
| `RIDER_WEAR`: how easily people get thrown | `cart/cart_part.gd` | 1.4 |
| `FLING`: how far broken parts fly | `cart/cart_breakage.gd` | 0.6 |
| `PERSON_LIFT`: how high people fly | `cart/cart_riders.gd` | 0.75 |
| `MOST_SPEED`: where boosters stop helping, in m/s | `cart/cart_boosters.gd` | 40 |
| `LEVER`: how much a booster up high tips the cart | `cart/cart_boosters.gd` | 0.3 |
| `REACH`: how far in front of a scoop it grabs a cart, in metres | `cart/cart_scoops.gd` | 0.7 |
| `KICK`: how much of a scoop's push its own cart feels | `cart/cart_scoops.gd` | 0.35 |
| `SPEED`: how fast a swivel platform turns, in radians per second | `cart/cart_platform.gd` | 3.2 |
| `LIGHT`: with more kilograms than this on it, a platform turns slower | `cart/cart_platform.gd` | 62 |
| `WEIGHT`: how hard a swing hits, in kilograms behind it | `cart/cart_knocks.gd` | 130 |
| `chops`: how much the battle axe chops through, for each m/s | `parts/data/battle_axe.tres` | 150 |
| `THROUGH`: how much of its speed a platform keeps after a chop | `cart/cart_platform.gd` | 0.75 |
| `arm_power`: how much the wooden arm breaks | `parts/data/wooden_arm.tres` | 600 |
| `SHAKE`: how hard its thump shakes the people on the cart it lands on | `cart/cart_arms.gd` | 160 |
| `power`, `heft`, `recoil`: what a shot breaks, how hard it shoves, and how hard it kicks | `guns/data/*.tres` | cannon 1800, 10, 600 |
| `TEAR`, `STRONGEST`: when the harpoon's rope tears a part off, and how hard it pulls | `guns/rope_pull.gd` | 0.3, 14000 |
| `HEFT`: how hard the crane's ball hits | `guns/crane_ball.gd` | 170 |
| `COVERED`: the share of `SHAKE` that someone under a roof feels | `cart/cart_arms.gd` | 0.1 |
| `HOLD`: how firmly a Little Guy holds on at least, up high or right at the front | `rivals/sturdy_seat.gd` | 0.42 |
| `USUAL_WEIGHT`: on a cart heavier than this, the Little Guy sits looser | `rivals/level_carts.gd` | 300 |
| `LITTLE_GUY_HOLD`: how firmly the rival's Little Guy sits | `rivals/rival_carts.gd` | 0.5 |
| `RIVALS_PER_SEAT`: rivals beaten before they get better seats | `rivals/rival_carts.gd` | 2 |
| `DIG`: how much a dragging part slows the cart | `cart/cart_dig.gd` | 0.7 |
| `MOST_CARGO`: containers on a fresh rival | `fight_flow/duel.gd` | 7 |

**Add a cart base.** Copy `parts/data/aluminum_base.tres`. `holds` is how many kilograms it can
carry, and `toughness` is how many times as long everything on it lasts. Leave `strength` and
`size` as they are: a stronger base gives way less and passes a harder hit on to the rest of the
cart, and another size would leave parts hanging in the air. `basic_version` is the base itself,
because an upgraded base is never lost.

**Make a seat hold better or worse.** `keeps_in` in the seat's data file is how many times harder a
jolt it takes to throw someone out than on a metal pail. `strength` is how well the seat itself stays on,
and `has_belt` keeps people in when the cart rolls over. How firmly people hold on by themselves is
`strength` in `driver.tres`, `passenger.tres` and `little_guy.tres`. After a change, compare a few
dozen runs with `--seat=bucket` and `--seat=car_seat`.

**Change how much the driver can steer.** It is `steering` of the steering wheel times
`turning` of the wheels in front. Both are in the part's data file. `pot_lid_wheel.tres` is the
free start at 0.25, and `race_wheel.tres` is full control. To add a tier, copy one of those, and
build its model with `parts/looks/steering_column.gd`.

**Change how unruly a bad cart is.** `steadiness` in the data files of steering wheels and road
wheels goes from 0 to 1, and `Handling` adds them up. `cart/cart_steering.gd` turns that into slop
(`SLOP`), a late answer (`RESPONSE`) and a pull to the side (`PULL`). Each has a value for the
loosest cart and one for the steadiest. Raise `PULL` in small steps: a little more makes the free
wheels spin around on most rides. `-- --steering` shows how far each tier strays from the middle.

**Add a vanity item.** Write a function that builds it in one of the files in `hats/looks`, and add a
line with the same name to `FILES` in `hats/vanity.gd`. The booth, the mirror and online play do the
rest. Zero is the middle of a hat's rim, between the eyes for the face, the middle of the collar for
the neck, and between the shoulder blades for the back. `VanityLook` has helpers for bent shapes.

**Add a person.** Besides the model, they need their measures in `hats/fit.gd`, or hats float.
`tools/make_art/measure_fit.gd` prints them.

## How the lessons work

A new player sees one thing to do at a time, with an arrow that shows where. `Teacher` picks it, and
`LessonSlip` and `PointerArrow` in `screens` show it. Each part of the game has a `LessonSet`: building, the
ride and grabbing scrap. So a friend who joins in round ten gets the same lessons as someone in round one.
Each computer remembers in `LessonBook` what its own player learned.

- You learn something by doing it, also before you are told. Nothing waits for a lesson.
- Who ignores a lesson `TIMES` times (3) isn't told again. The "Tips" button in the pause menu turns all of
  them off, or starts them again.
- Say only what to do. Which key does it is up to the `KeyHints` at the bottom.
- To add one, put a `Lesson` in a set, and its name in `LessonBook.ALL`. It may only look at things that a
  friend's computer has too.

The very first rival is a `PracticeCart` (`rivals/practice_cart.gd`): bare, with a Little Guy who hardly holds on.
The starter cart wins about 8 of 10 crashes against it, and 1 of 4 against the other early rivals.

## How the test game works

`TestGame` is a third `SaveSlot`. `Progress` fills the shop up again after everything that changes it,
and swaps the wardrobe for a spare one until you are back at the menu. A friend who joins hears from
`Connection` that it is a test game, and gets a spare wardrobe too (`TestGame.visit()`). It is only for while the game
is being made. To take it out, delete `saving/test_game.gd` and whatever names `TestGame` or
`SaveSlot.TEST`.

## How the fortune teller and the wardrobe work

Vanity items only change how someone looks. Nothing in a run may ask what anyone wears.

`Earnings` gives you a token for a win, on each player's own computer. `Wardrobe.mine` has your
tokens, what you own and what you wear, and `WardrobeFile` keeps it in `user://wardrobe.save`. That
file is outside the saved games on purpose: items are yours forever, also after New Game, and also
when someone else hosts. `Prize.draw()` decides what a token gives.

`FortuneCorner` is the spot in the workshop with the `FortuneBooth`, the `LookingGlass` and the
`Dresser`. Cash and materials go to the team through `Blueprint.earn()`, which undo leaves alone.

`Outfits.of` has what every person wears. Each `PersonModel` of a player gets a `Clothes` node that
follows it, so an item shows up on the cart, on foot and in the mirror by itself. Online,
`OutfitLine` tells everyone else what you wear. The mirror is plain silver until you press E. Then a
second camera behind the glass shows you. Your own body is on a layer that only this camera sees
(`LookingGlass.LAYER`).

`PuppetTeller` is the professor. `PuppetShape` is the carved shape of the head, and `PuppetHead` cuts
the hair, the eyebrows and the jaw out of it. To change the face, change `BUMPS`.

| Constant | File | Now |
| --- | --- | --- |
| `ITEM_ODDS`: how often a prize is a vanity item | `hats/prize.gd` | 0.4 |
| `MOST_MISSES`: prizes in a row without a new item, before one is certain | `hats/prize.gd` | 3 |
| `TICKETS`: how likely common, rare and legendary items are, compared to each other | `hats/prize.gd` | 6, 3, 1 |
| `DOUBLE`: cash for an item you already have | `hats/prize.gd` | 25, 40, 80 |

## How winning the game works

Beating the boss of the last place (`Level.is_final()`) beats the game, whichever time around it is.
`Earnings` then puts the three trophies in the wardrobe of everyone who played, on their own computer.
Trophies are vanity items with the rarity `TROPHY`, and `Vanity.prizes()` keeps them out of the booth.

The next run is made as always, back in the first place, but its `RunSetup.is_party` is on. Whoever gets
such a run, host or friend, shows the `Ceremony` over it and puts on their trophies. It ends when the host
opens the workshop, which also turns `is_party` off. `Stage` has everything on the hilltop, `Winner` who
stands where, and `CeremonyView` what the camera does.

To see it without winning, start a Test game, pull the lever and press N until you are past the Mothership.

## How choosing a person works

`FrontDoor` shows the start menu (`StartMenu`), then the choice (`PersonPicker`). `Roster` has who
plays whom and keeps two players from being the same person. `Casting` keeps it the same on
every computer: the host decides, and friends ask. Both work for any number of players.

Before the choice comes `SaveMenu`, for playing alone and for hosting. Each has a `SaveSlot`, which
knows its files. `Progress` puts a slot into the `Duel` and saves it again while you play. A new
game only replaces the old save when the workshop opens, so going back from choosing a person
loses nothing. Pressing O to host from inside a game goes on with the save you are playing.

Esc opens `PauseMenu`. `PauseSwitch` stops Godot's tree when you play alone, and nothing else may
do that. A node that has to work during a pause needs `PROCESS_MODE_ALWAYS`. With a friend the
tree keeps going, so anything that reads held keys must listen to `KeyboardPilot.is_resting`,
`MouseLook.is_on()` or `Builder.has_control`.

Each run has a `cast` in its `RunSetup`: one person for each seat in `Crew.SEATS`, host first, or ""
for a seat that nobody has. You keep your seat when someone else leaves, and the next one to join
gets the free one. Until a newcomer has chosen, others can still take their person.

`Crew.SEATS` has four names, and each is also a part in `parts/data`. `Crew.is_passenger()` is true
for everyone but the driver. `online.casting.my_seat()` says which seat this computer has, and during a
run `run.my_seat` does. For a fifth player, add a seat and a person, and raise `MOST_FRIENDS` in
`connection.gd`. `CrewChanges` handles joining and leaving.

## What belongs to a run

Each run makes a `RunContext` from its `RunSetup`, and only that run uses it: the `Ground`, the `Patches` on the road,
and the `Crew`, which is who plays, their gear and who the rivals are. So two runs can exist at once, and the one that
was just replaced doesn't see the hill of the next. `-- --two-runs` plays two levels side by side to check it.

- A cart has it as `cart.context`, and so do `run`, `crowd` and `workshop`. Small things get only the piece they
  need when they are made, such as `Chicken.new(ground)`.
- The workshop uses the one of the run that waits behind it, so building changes that run's `crew`.
- Don't keep anything about a run in a `static var`. Static is for what is the same for the whole game, such as
  loaded files and `Teams.mine`.

## How places and levels work

The level is how many rivals you beat, and nothing else. `places/level.gd` turns that number into
the place, the length of the hill, whether it's a boss, and which kinds of rivals you meet. Obstacles,
patches and scenery are laid out from the same number, so the host only sends that one number and
every computer builds the same hill.

- Each place has five rivals, and the fifth is the boss. After the last place it starts over.
- `Ground` has the shape of a run's hill in plain sums, and `Hill` is that shape as something to stand on.
  `Surroundings` puts a new one there after a win.
- The stretch around the valley, `Course.LAST` metres on both sides, has nothing on the road. The
  carts need it to line up again, or they often miss each other.
- The host moves the obstacles, and sends where they are after the carts. Hitting one is a
  happening called `struck`, because it makes a sound and can cost money.
- Hitting an obstacle turns a cart off its course and takes a little speed, more for something
  heavy. The obstacle flies off and goes through the cart for a moment, because anything caught
  under the floor works like a brake. The numbers are at the top of `obstacles/obstacle.gd`.
- Parked cars and light posts are solid. `obstacles/roadside.gd` says where they stand, and
  `obstacles/smasher.gd` what hitting one does. They don't move until then, so only the hit is sent to friends.
- On the rival's side everything stands beside the road, traps are off, and rivals can't touch any of it.
- A rival cart slows down or speeds up a little, so that both sides reach the valley together even
  when you got stuck behind a cow.

## How building works

A cart plan is a list of `PlannedPart`. Each knows its type, place, turn, and which part it
hangs from. The first three rows are the deck and never move. Never remember a part by its
place in the list, because that changes. Use its `id`.

Nothing changes a plan directly. The workshop asks for one small edit, such as "move part 12
here", and `Blueprint` on the host checks it and does it. Then everyone is shown the new plan.
That is why two people can build at once. `Blueprint` also takes the payment from `Shop`, and
refuses a part the team can't pay for. The shop needs no turns either: each purchase is an edit, and the
host does them in order, so the same cash is never spent twice. A friend whose edit came too late hears why
(`TooLate`).

`Placement` works out where a held part goes, `FitRules` says why it can't, and `CartCheck`
gives the warnings. Those three are plain sums and know nothing about the screen.
`WheelSpot` is the part of `Placement` for wheels: they join at the hub, also when they lean, and
pointing at the top near an edge puts them beside it. Only far from any side does a wheel stand on its tread.

`SeatSwap` puts a new seat in the place of an old one, with whoever sits there, because people
can't be moved by themselves. `Swaps` has everything that takes the place of an old part like that,
and trades the old one in.

`DriverSeat` keeps the rule that a cart has one steering wheel, on the driver's seat. Adding one
replaces the old one, and putting it on another seat swaps the people. It also fixes carts saved
before this rule. `Target` finds the seat you point at.

`CartBase` does the same for the base, which is the first three rows of a plan. `WeightLimit`
adds up what is on it, without the base and the people, and `Blueprint` refuses what would go over.
A cart that already is over the limit keeps everything and can ride, but can't get heavier.

Selling is the edit `["sell", id]`. `Sale` works out what goes along and what it is worth,
`Seller` in the workshop notices that you hold a part up to the shopkeeper, and `SalePrompt` asks.
Throwing a part away gives nothing. A replaced base or steering wheel is sold by itself.

Selling the whole cart is the edit `["sell_all", person]`, from a button in the scrap shop. `BlankCart`
decides what stays: the base, and free seats with the same people. `ClearOut` asks first, in a
`SureBox`, which can ask about anything else too. Everyone hears who did it, because `Deals` counts
it in the shop, and friends get the shop after every change.

`ControlSeat` does the same for the control panel, which is optional. Without one nothing fires.
With friends aboard, one of them sits at it. `CartTriggers.operator()` says who fires during a ride: whoever sits
at the panel, or else the driver. `TriggerKeys` reads the keys, and `TriggerList` shows them.

Unlocking goes through `Blueprint` too, as `["unlock", type]`, though it doesn't change the cart.
That way undo gives the cash back, and a friend can unlock things, without any extra code.

Cash is one more kind of material, `cash`, so carrying, saving, prices and sending it to a friend
work like they do for wood. The free part that comes with unlocking is a spare in `Shop.spares`,
the same as a perfect part from a rival. Steering and bases don't come with one. That is why a rival's part works before it is unlocked.

`SpecialBuys` picks the two parts on sale. The next one you take of that kind has the special price,
locked or not, and then `Shop.sold` marks it as gone. Undo brings it back.

A wheel works wherever it is. In `cart_wheels.gd` each one finds the ground below its own rim,
holds up its share and rolls the way it faces.

The rolling ladder is three files. `LadderShape` has its measures and its model, `RollingLadder` stands
where it is told, and `LadderPusher` is you taking hold of it and walking. While you hold it, you and
the ladder move as one, so what stops the ladder stops you. Anything solid on the `WALKERS` layer
stops it. Online, `LadderLine` passes its place around, and the host says who holds it. E on the ladder
comes before the other uses of E, or setting it down near the lever would pull that. To make it higher, change `TOP`.

`FellowBuilders` shows your friends in the workshop, each as a `FellowBuilder`: their person, their name and
what they hold. Each computer says 20 times a second where its own player is (`BuilderPose`), and
`BuildersLine` passes it on. A part that someone took off the cart is hidden on everyone else's cart, and
nobody else can take it, until they put it back or leave. The plan itself doesn't change while you hold
something. You walk through each other, so nobody can block the way.

`SeatNames` shows who sits where on the cart. Putting the steering wheel on a friend's seat makes them the
driver. In the plan, the rows `driver` and `passenger` trade places, and `Blueprint.wheel_given` has the two
people trade those seats in the `Roster`, so on screen everyone stays where they sat. Undo does the same
trade again. `KeyboardPilot.act()` is what A, D and S do in each seat, for you and for friends. When the
driver leaves the game, the host drives.

`LeverCorner` ends building. Pulling the lever asks the host, like an edit does, and the host tells
everyone that the countdown starts or stops. Only the host's countdown ends building (`BuildTime.finish()`).
After that, `SetOff` starts the ride by itself. `StartLever` is what the lever looks like, and
`CountdownBox` the words.

| Constant | File | Now |
| --- | --- | --- |
| `COUNTDOWN`: seconds in which anyone can still stop it | `workshop/lever_corner.gd` | 3 |
| `PLACE`: where the lever stands | `workshop/lever_corner.gd` | in front, on the right |
| `MOMENT`: seconds on the hill before the cart leaves | `fight_flow/set_off.gd` | 2 |

## How scavenging works

`Scavenge` runs on the host and makes every decision. It has one `Scavenger` for each person on
foot, with what they carry (`Carrying`), how they fight (`Brawler`) and, for rivals, a
`ScavengerBrain`. Whoever decides for someone only fills in a `FootInput`, so a keyboard, a
friend and a brain all work the same way.

`Limbs.grips()` lists what someone can hold things with: two hands, one, or the teeth. Each holds
one thing. `Crowd.loads` has what everyone carries, for the boxes at the top right (`HandsBox`).

`Crowd` is the part that every computer has: the walkers, the bins and what happened to them. The
host calls its functions, and a friend's computer calls the same ones through `FootReplay`.

A walker has no animations. `WalkPose` works out where each piece of the body goes. When someone
is knocked out, a `Ragdoll` takes over from the same pose, and hands back when they get up.

| Constant | File | Now |
| --- | --- | --- |
| `SCAVENGE_TIME`: seconds to grab scrap | `fight_flow/crash_run.gd` | 60 |
| `OUT_TIME`: seconds a knockout lasts | `scavenging/scavenger.gd` | 5 |
| `power`: how much of a knockout one hit is | `fighting/weapons/*.tres` | fist 0.6, club 1.0 |
| `RIVAL_POWER`: how hard rivals hit compared to you | `fighting/brawler.gd` | 0.7 |
| `MERCY`: seconds rivals leave you alone after you get up | `scavenging/scavenger.gd` | 3 |
| `fury`: seconds a loose chicken chases rivals | `chickens/chicken.gd` | 12 |
| `PANIC`: seconds a pecked rival runs around | `rivals/scavenger_brain.gd` | 2.5 |
| `PACE`: how fast rivals walk compared to you | `rivals/scavenger_brain.gd` | 0.62 |
| `PIECE`, `PART`: what scrap is worth | `shop/scrap_value.gd` | 2, 0.5 |
| `START`: what you start with | `shop/shop.gd` | $30, 14 wood, 10 metal |
| `ON_SALE`, `UNLOCKED_ODDS`: special buys, and how often one is unlocked | `shop/special_buys.gd` | 0.5, 6 |
| `LIMB`: bones for a limb. About two limbs come off per run, and nothing else gives bones | `shop/scrap_value.gd` | 3 |
| `ARM_POP`, `LEG_POP`: the jolt that takes a limb off someone thrown. Lower comes off more easily | `players/ragdoll.gd` | 9.5, 10.5 |
| `CRAWL`, `HOP`, `RUN`: speed with the limbs that are left | `players/limbs.gd` | 0.8 to 1.5, 3.2, 4.8 |
| `PRIZE`, `PRIZE_STEP`, `MOST_PRIZE`: cash for beating a rival | `fight_flow/duel.gd` | 50, 8, 120 |
| `CASH_CHANCE`: how often loose scrap is cash | `cargo/scrap_looks.gd` | 0.07 |
| `PART`: the share of the price you get for selling | `shop/scrap_value.gd` | 0.5 |
| `CASH`: what one wad is worth | `shop/scrap_value.gd` | 8 |
| `SHARE`: the part of your cash that falls out with your Little Guy. 0 turns it off | `cargo/purse.gd` | 0.25 |
| `LEAST_ELECTRICAL`, `MOST_ELECTRICAL`, `RIVALS_TO_MOST`: the share of loose scrap that is electrical, and how many rivals you beat before it is the most | `rivals/rival_carts.gd` | 0.04, 0.3, 10 |
| `ELECTRIC_PARTS_FROM`: rivals beaten before they have electrical parts | `rivals/rival_carts.gd` | 3 |

`Coop` opens the cages in a crash and picks whom each chicken chases. A pecked rival drops
everything and runs: `get_pecked()` in `scavenger_brain.gd`.

## How gear works

Everyone has one slot. `Shop.gear` remembers it by person, as `{"hank": "bat"}`, so friends can join in
another order. `GearTrade` has the rules for buying and selling, and goes through `Blueprint` as
`["buy_gear", gear, person]` and `["sell_gear", person]`. That gives it undo, saving and friends for free.

For a run, `RunSetup.gear` has it by team and seat, and `run.context.crew.gear` is the copy that `Crew.person()`
puts on every model it makes: on the cart, on foot and as a floppy body. A rival can have gear too, by
filling in `"red"`. The air horn and the crossbow would also need a brain that presses `gadgets`.

On the host each `Scavenger` has a `GearUse`. A crossbow's `Bolt` is made along with the walkers, so
that `Movers` gives it the same number on every computer.

| Constant | File | Now |
| --- | --- | --- |
| `price` | `gear/data` | $35 to $150 |
| `BACK`: the share you get for selling | `shop/gear_trade.gd` | 0.5 |
| `FASTER`: what running shoes add | `gear/uses/shoes_use.gd` | 0.2 |
| `holds`: pieces in the vacuum cleaner | `gear/data/vacuum.tres` | 4 |
| `WIND_UP`: seconds before the crossbow shoots again | `gear/uses/crossbow_use.gd` | 25 |
| `REACH`: of the air horn, the magnet and the vacuum cleaner, in metres | `gear/uses` | 9, 5.5, 3.6 |

## How a hit works

A cart is one physics object plus a list of what is attached to what. In a hit, both carts
feel the same force, limited by the weaker of the two parts that touch. So the stronger
part wins, and weak parts work as a crumple zone. Hits wear a part down, and it only falls
off once it is worn out.

There is one way to hurt a cart: make a `Blow` and give it to `CartDamage.apply()`. It says which part is hit,
how hard, how fast, by what (`source`), and which kind of blow it is:

| Kind | What feels it | Used for |
| --- | --- | --- |
| `IMPACT` | The part, and every join from there to the middle of the cart | Crashes, obstacles, traps, swings, the crane's ball |
| `JOLT` | Only that part | The tug of a sudden stop on everything that wasn't hit, and the thump of a wooden arm |
| `CUT` | Only that part, however strong it is | Saws, the battle axe, the harpoon's rope |
| `SMASH` | Only that part, and what is left of the power goes on | Shells, blasts, wooden arms |

`apply()` returns what happened: the `wear` that was done, the parts that were `lost`, and the `power_left` of a
smash. When one hit lands on several parts, `apply_together()` lets all of them feel it before anything breaks off.
In the game only `CartDamage` calls `wear()` and `cut()` of a part. `-- --blows` checks each kind.

Keep `continuous_cd` off for carts. With it on, physics reports one contact per step, and
one cart takes about twice the damage of the other.

## How swivel platforms work

`building/swivel_platform.gd` has the rules: one seat, a weight limit, and no platform on a platform.
`Blueprint` compares the plan before and after each edit with them, and takes the edit back when
one is broken. Whoever sits there needs no special seat: `CrewSeats` and `welcome()` put a friend
on the platform's seat, first of all one who isn't at the control panel.

During a ride, `CartSwivel` has a `CartPlatform` for each platform with a friend on it, which turns
with that friend's A and D (`cart.leans`). Each `CartPart` on it
knows where it started (`rest_at`, `rest_tilt`) and where it is now (`at`, `tilt`), so balance, boosters
and breaking off need no extra code. The next run starts from where it started. `CartKnocks` works
out a hit, because physics doesn't know how fast something swings. A friend's computer is only told
where the platform itself is, and `follow()` places the rest.

`CartSweep` stops a swing that meets the cart it is on, and that counts as a hit too. While building,
`SwivelReach` says what is in the way.

Only a friend can turn one. Playing alone, it stands still.

## How the big weapons work

`Guns` belongs to a run and has everything that is fired or swings. `CartTriggers.who_fires()` says who
fires a weapon: whoever turns its platform, or else whoever has the control panel. `GunAim` picks how
high to aim, because the player only turns left and right.

- A `Shell` flies by itself and hits the first thing in its way, on either cart. `Smash` takes its power
  off each part it breaks, and it goes on with what is left.
- `RopePull` is the harpoon's rope. It only gets shorter, until the part it holds comes off.
- `CraneBall` works out its own swing, and hits both carts and everyone on them.

Only the host decides what gets hit. A friend's computer draws the shots, the ropes and the chains.

## The two teams

Every run has a `blue` and a `red` cart, and the same rules for both. `Teams` has the names. What belongs to a
side is a dictionary by team, such as `run.pilots`, `run.helpers`, `run.feet` and `run.context.crew.casts`.
`run.cart_of(team)` finds a cart.

- In the normal game blue is the players and red is the computer. Ask `run.context.crew.is_computer(team)`
  rather than assuming that red is.
- `Teams.mine` is the side that this computer plays, and `run.mine()` and `run.theirs()` are its carts. Use them only
  for what someone sees or hears. Whoever decides something uses the team, because the host decides for both.
- Only for blue, and only against the computer: the purse that falls out. Obstacles on red's side keep out of the
  way then, and in a versus match both sides have the same ones.

## How a versus match works

`RunSetup.versus` is filled in, and every computer tells by that whether a run is one. The host decides everything.

| File in `versus` | Its job |
| --- | --- |
| `bout.gd` | For a match what `Duel` is for the normal game: score, both carts, pay, and the next run |
| `versus_game.gd` | What comes after what: building, riding, the party, and someone leaving |
| `versus_lobby.gd`, `team_screen.gd` | Who is on which team, and where |
| `build_clock.gd`, `build_clock_sign.gd` | How long there is left to build, and who is ready |
| `marshal.gd`, `funnel.gd`, `rails.gd` | Help two people who both steer to meet, the same for both |
| `fair_keys.gd` | The host's keys count as late as a friend's when they fight on foot |
| `match_file.gd` | The match you can go on with later |
| `versus_words.gd` | What the screen says |

- `Duel.shops` has a shop for each team on the host. A friend only has their own team's, in `duel.shop`. `BuildTime` has a
  blueprint for each team, and sends each one only to that team.
- `VersusLine` carries the lobby and the clock to friends, and what friends want to the host.
- Each round starts with a run that nobody rides, so that there is a hill behind the workshop. `BuildTime.finished`
  then makes the real one.
- Two carts often throw both Little Guys at once, and then nobody wins. So `Bout.grip()` only loosens the seats while
  both keep holding on. When it also did that after both fell, they fell every time and a match never ended.
- **Both sides of the hill have to be exactly the same.** `Ground.is_mirrored` turns red's side into blue's, down to the
  bumps and the triangles, and `Course` and `Patches` do that too. Before that, blue met red 16 cm higher up and
  won 124 of 152 rounds with the same cart.
- Nothing is saved to your own game, and nobody earns tokens. `crew.is_battle()` is true when there are players on both
  carts.

`-- --versus-matches=3 --teams=1v2 --drivers=good,beginner` plays whole matches between pretend people, who shop, ride and
fight, and says who won. See `tests/versus_matches.gd` for more settings. Run it after changing anything that isn't
the same for both sides.
`-- --versus-host=24730`, and `-- --versus-join=127.0.0.1:24730 --as=dolores` with june and gus too, started together,
play a match between four copies.
`-- --versus-pictures --shots=/tmp/pictures` takes pictures of both sides.

## How online play works

One host and up to three friends play together. The host's computer runs all the physics. A friend's computer decides nothing: it builds the
same run (`RunSetup`), then repeats what the host tells it.

| What is sent | How | Files |
| --- | --- | --- |
| The run: both carts and the cargo | Once per run, always arrives | `run_codec.gd` |
| Happenings: a part broke, someone was thrown | In order, always arrives | `happenings.gd` writes, `replay.gd` repeats |
| Poses: where everything is | 30 times a second, may get lost | `run_witness.gd` looks, `pose_packet.gd`, `pose_history.gd` |
| Who plays which person | On every change, always arrives | `casting.gd`, `roster.gd` |
| The cart being built, and the changes a friend asks for | Always arrives | `game_line.gd` |
| What people do on foot | In order, always arrives | `foot_happenings.gd` writes, `foot_replay.gd` repeats |
| Who holds the ladder, and where it goes | Always arrives, up to 20 times a second while it moves | `ladder_line.gd` |
| Where everyone is in the workshop | 20 times a second, may get lost | `builders_line.gd`, `builder_pose.gd` |
| What everyone holds in the workshop | On every change, always arrives | `builders_line.gd` |
| What a friend fires | Always arrives | `game_line.gd` |
| How long a word to the host and back takes | Once a second, may get lost | `delay_meter.gd` |
| What a friend steers, brakes or leans, and their steps and clicks | 30 times a second, may get lost | `game_line.gd` |

- The friend sees everything about a tenth of a second late, which hides lost packets.
- **When something new can happen in a run,** add its name to `run_events.gd`, write it down in
  `happenings.gd`, and add a function for it to `replay.gd`. `-- --events` fails when one is missing. If it moves by itself,
  give it to `Movers` on both sides, in the same order.
- Both copies need the same version number, in `project.godot`. Raise it with every build.
- Carts and shops are squeezed before they are sent (`squeeze.gd`). Big messages arrive late on a bad
  connection, and a run that arrives late starts with a jump.
- `lines.gd` is the only file that knows how the computers reach each other. `connection.gd` lets
  friends in, and `meeting.gd` tells the player how it goes.
- `Lines.find_code()` finds a code in a whole message, and what is neither a code nor an address is refused
  at once. `InviteSlip` in the workshop tells the host where the code is, until the first friend is in.
- Between homes the game uses [Godot Iroh](https://github.com/tipragot/godot-iroh), in
  `addons/godot_iroh`. The host's code is the name of a random key. Iroh's free public servers help
  both computers find each other, and pass everything on, unreadable to them, when there is no straight way.
  They want recent versions of Iroh, so when codes stop working, first try a newer release of the add-on.
- A packet that may get lost has to stay under 1024 bytes, and any other message under 64 kilobytes.
- An exported game is one `.exe`, and only that has to be sent. `line_library.gd` has a copy of `godot_iroh.dll`
  inside, and always loads it from `user://godot_iroh`. Godot also exports the file next to the `.exe`, but that one
  isn't used. At startup Godot logs "Can't open dynamic library" (error 126), because Windows can't load the copy
  from inside the `.exe`. That is expected.
- Tests give `connection.port`, which keeps the game on this computer. `python3 tools/check_online.py --far`
  plays with codes instead. It needs internet, so `check.sh` leaves it out.

## How replays work

A replay is the online game, with a file in between. What a friend's computer would hear about a run goes into a
`Tape`, and `TapePlayer` repeats it with the same `ReplayRun`, `Replay` and `PoseHistory` that a friend uses. So
whatever is sent to friends is in replays too, and a new happening needs nothing extra.

- `Recorder` records every run. On the host, and when you play alone, it has a `RunWitness` of its own next to
  the one of `HostFeed`. A friend's computer records what the host says. Its clock counts physics ticks, so a
  pause isn't in the recording.
- Only crashes are kept, in `user://replays`. `TapeShelf` keeps the last `KEPT` (10) and everything with a star. The star
  is in the file's name.
- A `Tape` only plays in the version that made it, because parts, hills and happenings change. Others stay in
  the list and say so.
- `Theatre` is the screen and its keys, and `Projector` the picture. The picture has a world of its own
  (`own_world_3d`), so the game behind it goes on untouched, also online. When the host goes on, the theatre closes.
- What players wore is in the tape (`RunSetup.outfits`), because hats aren't part of a run.
- It only plays forwards, because what happened can't be undone. From the start means a new copy of the run. To jump
  to a moment later on, start a new copy and run it ahead to there.
- `Engine.time_scale` is the speed of the crash times the speed you chose (`SlowMotion.pace`). A pause only stops
  the run, so the camera still moves.
- To add a way to look, write a `CameraView` and add it to `views()` in `projector.gd`.

## Adding a test

Write it in `tests`, add its class to `kinds` in `tests/all_tests.gd`, and give it one line in
`tests/test_list.txt`: a name, the class and the flags. `tools/check.sh` plays what is in that list, and fails
when a class is missing from it. `bash tools/play_tests.sh gear` plays only the test with that name.

## Automatic test

`godot --headless --fixed-fps 60 -- --rounds=20 --seed=1 --cart=Brick --aim=0`

| Flag | Does |
| --- | --- |
| `--rounds=20` | How many runs to play |
| `--cart=Brick` | Box, Soapbox, Brick or Lancer |
| `--scavenge=60` | Seconds of grabbing scrap after each crash, 6 if left out. A brain plays your side |
| `--people=4` | How many people ride on your cart, 1 if left out |
| `--build=8` | Sticks this many random parts on before each run |
| `--boost=fireworks` | Puts this booster on before each run and fires it. Use a base that can carry it: `--base=banana_base` |
| `--front=big_saw` | Puts this part on the front before each run, or wheel spikes on the wheels. A scoop fires when the carts meet. With a wooden arm, `--still` takes the blow out of it, to compare |
| `--seed=1` | Same number, same rides and crashes, to the last digit. See "Does a seed repeat?" |
| `--track=/tmp/track` | Writes where everything is at every physics tick into this file |
| `--aim=0.5` | Shifts the hit sideways, in metres |
| `--base=junker_base` | Puts another base under your cart |
| `--seat=chair` | Puts your people on another seat, again after each run |
| `--turret=iron_swivel` | Rides with a friend on this platform, who swings a pole once the carts meet. `--still` stops the swinging, to compare |
| `--gun=pirate_cannon` | Rides with a friend behind this weapon, who aims and fires. `--still` stops that, to compare |
| `--level=12` | Starts as if you beat this many rivals. 4, 9, 14 and so on are bosses |
| `--wheel=race_wheel` | Puts another steering wheel on your cart. Later hills need one |
| `--kinds=pirate,granny` | Only these kinds of rivals |
| `--mirror` | Both sides get the same cart, to check neither has an edge |
| `--worn-rival` | The rival keeps its damage |
| `--first-person` | Uses the first-person view |

`-- --workshop` builds with a pretend mouse and keyboard, and `-- --rides` rolls odd carts down
the hill, such as one with 24 wheels. `-- --menu` goes
through the start menu and the choice of person. `-- --swivel` turns platforms and swings a pole at a
cart. `-- --guns` fires every big weapon at both carts. `-- --arms` sets off the wooden arm, and `-- --axe` swings the battle axe. `-- --harm` checks that your own side gets hurt too. `-- --junk` crashes with a gnome and a
caged chicken. `-- --ladder` rolls the ladder around and builds from on top of it. `-- --ladder-host=24660` and
`-- --ladder-join=127.0.0.1:24660`, started together, check that two players see it alike.
`-- --builders-host=24670`, `-- --builders-join=127.0.0.1:24670` and the same again with `--late`, started
together, check that three players see each other build. `-- --gear` buys gear and tries all of it. `-- --weapons` checks swords, purses and lasers, and `-- --rivals` what each kind of rival
does. `-- --vanity` tries the fortune teller, the wardrobe and the mirror. `-- --ceremony` beats the last boss and goes
to the party, and takes pictures of it with `--shots=/some/folder --people=4`. `-- --party-host=24700` and
`-- --party-join=127.0.0.1:24700`, started together, do that with a friend. `-- --visit-host=24680` and
`-- --visit-join=127.0.0.1:24680`, started together, check that a friend wins nothing real in a test game.
For hats online,
start `-- --outfits-host=24650` and `-- --outfits-join=127.0.0.1:24650` together. `-- --lessons` plays the first round as
a beginner, and `-- --lessons-host=24690` with `-- --lessons-join=127.0.0.1:24690` checks a friend who joins later. `-- --purse` checks electrical scrap and the cash that falls out. `-- --crew` checks carts with four people.
`-- --bumps` drives a cart into every obstacle, and checks that none of them stops it. `-- --levels` checks places, bosses and obstacles. `-- --level-pictures=/some/folder --places=winter,city` takes pictures of them, and needs a screen. `-- --parts` tries
every part there is, so a new one is tested without changing anything: its model has to fit its
box, and carts with it have to roll. These replace the flags above.

`-- --replays` records a crash and watches it again, and takes pictures with `--shots=/some/folder`. `-- --tapes` checks
the files. `-- --replays-host=24740` and `-- --replays-join=127.0.0.1:24740`, started together, do it with a friend.

`python3 tools/check_online.py` plays runs between two pairs and a group of four game copies, through
pretend slow connections, and fails if they disagree on a result. In the group, everyone joins while
the host is building, and one friend leaves during a ride. `--runs 4` plays more, and `--good`
uses a direct line.

## Does a seed repeat?

Yes, with `--fixed-fps`: both carts are in exactly the same place at every tick, until the last run.
`python3 tools/check_repeats.py` plays games twice and prints the first tick where they aren't. So after a
change that shouldn't change the game, compare the `ROUND` lines one by one. After one that should, or that rolls
the dice in another order, compare averages over a few dozen runs. To keep it that way:

- Whatever changes how a run goes rolls `run.luck` (`shared/luck.gd`, also `cart.luck` and `crowd.luck`), which
  starts from `RunSetup.luck_seed`. Only sounds, looks and the camera use `randf()`.
- Moves that count happen in `_physics_process()`. `_process()` is for what you see.
- Go through the contacts of a cart in the order of `CartContacts.in_order()`. Godot lists them in the order that
  its processor threads finish, which is different each time.

What still differs:

- Two frame rates of which one is below 120. Godot only looks at `Engine.time_scale` once a frame, so when slow
  motion starts, the ticks left in that frame still go at full speed. A person's game has no steady
  frame rate, so don't count on repeating a real ride exactly. That hasn't been tried.
- On foot after the crash, at two frame rates. What someone holds follows their hand, which moves in `_process()`.
- Another kind of processor, or Windows next to Linux, hasn't been tried.

## Remaking the art

The scripts in `tools/make_art` built the people and textures from free packages. `make_animals.py`
shapes the cow, camel and polar bear out of round forms, and needs nothing but the Python packages named at its top. To change
someone's clothes, hair or face, edit `PEOPLE` in `make_people.py`. Unpack the npm packages
`ara3d-data`, `aframe-enviropacks` and `@dgreenheck/ez-tree`, then run:

```
ARA3D_DATA=<ara3d-data>/assets python3 tools/make_art/make_people.py players/people
ENVIROPACKS=<aframe-enviropacks> EZ_TREE=<ez-tree> python3 tools/make_art/make_textures.py textures
```
