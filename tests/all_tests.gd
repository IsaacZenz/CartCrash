class_name AllTests
## Every way to play the game without a person. One takes over when its flag is on the command line.

static var kinds: Array[Script] = [
	TestRunner, OnlineTest, WorkshopTest, RideTest, ShopTest, SwivelTest, GunTest, HarmTest, UnlockTest,
	SpecialTest, BaseTest, PurseTest, FootTest, MenuTest, SteeringTest, BoosterTest, TriggerTest,
	SeatTest, SaveTest, JunkTest, PartTest, GadgetTest, MountTest, CrewTest, WeaponTest, GearTest, RivalTest, LevelTest,
	LevelPictures, HudPictures, MenuPictures, SignTest, VanityTest, OutfitTest, BumpTest, LadderTest, LadderPairTest,
	BuildersTest, DriverTest, SharedShopTest,
	VisitTest, ClearTest, ArmTest, AxeTest, LessonTest, LessonPairTest, ComputerTest,
	CeremonyTest, CeremonyPairTest, VersusMatches, VersusPairTest, VersusPictures, EventTest, TwoRunsTest, BlowTest,
	ReplayTest, ReplayPairTest, TapeTest,
]


## Null when a person plays.
static func from_command_line(game: Node) -> Node:
	for kind in kinds:
		var test: Node = kind.from_command_line(game)
		if test:
			return test
	return null
