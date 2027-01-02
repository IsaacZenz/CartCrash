class_name RunEvents
## The name of everything that can happen in a run and is told to friends. Happenings and
## FootHappenings write these down on the host, Replay and FootReplay repeat them.
## The names are sent to the other computers, so changing one needs a new version number.

# The ride and the crash, in Happenings and Replay.
const GO := "go"
const HIT := "hit"
const BUMP := "bump"
const BROKE := "broke"
const WORN := "worn"
const CHUNK := "chunk"
const SHATTER := "shatter"
const THROWN := "thrown"
const ARM := "arm"
const FIRED := "fired"
const SAWED := "sawed"
const BLOW := "blow"
const STRUCK := "struck"
const CHICKEN := "chicken"
const PECK := "peck"
const CARGO := "cargo"
const PURSE := "purse"
const FINISH := "finish"

# The scramble for scrap, in FootHappenings and FootReplay.
const ASSEMBLE := "assemble"
const CLOCK := "clock"
const KNOCK := "knock"
const POPPED := "popped"
const RISE := "rise"
const SWING := "swing"
const BONK := "bonk"
const HAT := "hat"
const GRAB := "grab"
const HOLD := "hold"
const CARRY := "carry"
const HINT := "hint"
const GEAR := "gear"
const SHOOT := "shoot"
const END_SHOT := "end_shot"
const SPOILS := "spoils"
const PERFECT := "perfect"
const BANK := "bank"


## Every name above. It reads them from this file, so a new one can't be left out.
static func all() -> Array:
	return (RunEvents as Script).get_script_constant_map().values()
