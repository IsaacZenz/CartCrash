class_name AdmiralCart
## The last boss: a flagship on wheels. Saws in front, two cannons, two rockets, and the Little Guy on
## a throne in the command tower at the back. See CartKit for how to read this.

const CART := {
	front_wheels = "monster_tire", back_wheels = "monster_tire", seat = "bone_throne",
	little = [Vector3(0, 0.11, 2.15), "stern"], driver = [Vector3(0, 0.11, 0.75), 2],
	rows = [
		["scrap_deck #stern", Vector3(0, 0.03, 2.15), 2],
		["pair tractor_tire", Vector3(1.06, 0.08, 2.5), "stern"],
		["metal_wall #bow", Vector3(0, 0.56, -1.55), 1],
		["big_saw", Vector3(0, 0.6, -2.35), "bow"],
		["pair saw_blade", Vector3(0.55, 0.6, -2.1), "bow"],
		["pair pirate_cannon", Vector3(0.5, 0.41, -0.8), 1],
		["pair steel_beam #gate", Vector3(0.68, 0.81, 1.68), 2, CartKit.UPRIGHT],
		["pair steel_beam #post", Vector3(0.68, 0.81, 2.62), 2, CartKit.UPRIGHT],
		["floor_grate #tower", Vector3(0, 1.56, 2.15), "post"],
		["turtle_shell #dome", Vector3(0, 1.79, 2.15), "tower", CartKit.UPRIGHT],
		["disco_ball", Vector3(0, 2.27, 2.15), "dome"],
		["pair pipe #antenna", Vector3(0.66, 2.31, 2.6), "tower", CartKit.UPRIGHT],
		["pair metal_side", Vector3(0.84, 0.46, 2.0), 2],
		["pair rocket_engine", Vector3(0.45, 0.5, 3.5), 2],
		["pair sheet_wall #wing", Vector3(1.5, 1.0, 0.0), 0, CartKit.UPRIGHT],
		["pair spike_row", Vector3(1.5, 1.0, -0.57), "wing"],
		["pair torn_metal #fin", Vector3(2.25, 1.3, 0.0), "wing", CartKit.TO_RIGHT],
		["pair lance", Vector3(2.25, 0.9, -0.9), "wing"],
	],
}
