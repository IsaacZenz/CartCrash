class_name SpaceshipCarts
## The troopers' machines from the Mothership, the biggest of all. See CartKit for how to read this.

const CARTS := {
	"Star Fighter": {
		trick = "rocket", hold = 0.65, little = [Vector3(0, 0.11, -0.75), 1], driver = [Vector3(0, 0.11, 0.35), 0],
		rows = [
			["turtle_shell #nose", Vector3(0, 0.56, -1.75), 1],
			["lance", Vector3(0, 0.1, -3.2), 1],
			["pair beam #frame", Vector3(0.45, 0.71, -0.3), 0, CartKit.UPRIGHT],
			["turtle_shell", Vector3(0, 1.5, -0.7), "frame", CartKit.UPRIGHT],
			["pair sheet_wall #wing", Vector3(1.5, 0.5, 0.3), 0, CartKit.UPRIGHT],
			["pair sheet_wall #tip", Vector3(2.2, 0.5, 0.3), "wing", CartKit.TO_RIGHT],
			["pair harpoon", Vector3(2.2, 0.15, -0.6), "tip"],
			["pair jet_engine", Vector3(0.45, 0.45, 2.15), 2],
			["pair torn_metal", Vector3(0.6, 1.0, 1.5), 2, CartKit.TO_RIGHT],
		],
	},
	"Moon Rover": {
		trick = "weight", hold = 0.4, front_wheels = "monster_tire", back_wheels = "monster_tire",
		little = [Vector3(0, 1.61, 0.9), "cabin"],
		rows = [
			["metal_wall", Vector3(0, 0.56, -1.55), 1],
			["wrecking_ball", Vector3(0, 0.45, -2.2), 1],
			["pair steel_beam", Vector3(0.72, 0.81, 0.45), 2, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.72, 0.81, 1.35), 2, CartKit.UPRIGHT],
			["floor_grate #cabin", Vector3(0, 1.56, 0.9), "post"],
			["pipe #antenna", Vector3(0.6, 2.31, 1.3), "cabin", CartKit.UPRIGHT],
			["lid", Vector3(0.6, 2.9, 1.2), "antenna"],
			["pair counterweight", Vector3(0.5, 0.36, -1.2), 1],
			["sheet_wall", Vector3(0, 0.49, 1.7), 2],
		],
	},
	"Flying Saucer": {
		trick = "saws", hold = 0.5, little = [Vector3(0, 0.11, -0.2), 0],
		rows = [
			["metal_wall #front", Vector3(0, 0.56, -1.55), 1],
			["pair saw_blade", Vector3(0.5, 0.5, -2.085), "front"],
			["pair sheet_wall #rim", Vector3(1.4, 0.55, -0.1), 0, CartKit.UPRIGHT],
			["pair saw_blade", Vector3(2.5, 0.55, -0.1), "rim", CartKit.TO_RIGHT],
			["pair saw_blade", Vector3(1.75, 0.55, -0.95), "rim", Vector3(0, -PI / 4.0, 0)],
			["pair saw_blade", Vector3(1.75, 0.55, 0.75), "rim", Vector3(0, -PI * 0.75, 0)],
			["pair steel_beam", Vector3(0.55, 0.81, -0.6), 0, CartKit.UPRIGHT],
			["pair steel_beam #strut", Vector3(0.55, 0.81, 0.2), 0, CartKit.UPRIGHT],
			["manhole_cover #dome", Vector3(0, 1.56, -0.2), "strut", CartKit.UPRIGHT],
			["disco_ball", Vector3(0, 1.91, -0.2), "dome"],
			["sheet_wall", Vector3(0, 0.49, 1.7), 2],
		],
	},
	"Laser Fort": {
		trick = "cannon", hold = 0.4, front_wheels = "tractor_tire", back_wheels = "tractor_tire",
		little = [Vector3(-0.42, 0.11, 0.45), 0], driver = [Vector3(0, 1.61, 1.05), "tower"],
		rows = [
			["vault_door", Vector3(0, 0.66, -1.78), 1],
			["pair pirate_cannon", Vector3(0.5, 0.41, -1.1), 1],
			["pair steel_beam", Vector3(0.64, 0.81, 0.85), 2, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.64, 0.81, 1.5), 2, CartKit.UPRIGHT],
			["floor_grate #tower", Vector3(0, 1.56, 1.05), "post"],
			["pair metal_side #side", Vector3(0.84, 0.46, 0.0), 0],
			["pair spike_row", Vector3(1.08, 0.4, 0.0), "side", CartKit.TO_RIGHT],
			["pair disco_ball", Vector3(0.45, 0.41, 1.2), 2],
		],
	},
	"boss": AdmiralCart.CART,
}
