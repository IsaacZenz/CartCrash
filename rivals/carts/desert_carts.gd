class_name DesertCarts
## Prisoners' work from the Sahara. See CartKit for how to read this.

const CARTS := {
	"Cactus Garden": {
		trick = "spikes", hold = 0.33, little = [Vector3(-0.4, 0.11, 0.3), 0], driver = [Vector3(0.4, 0.11, 1.0), 2],
		rows = [
			["plank_wall #front", Vector3(0, 0.49, -1.55), 1],
			["pair cactus", Vector3(0.5, 0.45, -2.05), "front"],
			["cactus", Vector3(0, 0.45, -2.05), "front"],
			["pair side_plank #side", Vector3(0.8, 0.36, -0.1), 0],
			["pair cactus", Vector3(1.3, 0.4, -0.35), "side", CartKit.TO_RIGHT],
			["pair cactus", Vector3(1.3, 0.4, 0.3), "side", CartKit.TO_RIGHT],
			["pair cactus", Vector3(0.45, 0.56, -1.1), 1, CartKit.UPRIGHT],
			["maybe cactus", Vector3(-0.45, 0.56, 1.3), 2, CartKit.UPRIGHT],
		],
	},
	"Jail Wagon": {
		trick = "roof", hold = 0.42,
		rows = [
			["sheet_wall", Vector3(0, 0.49, -1.55), 1],
			["pair pipe", Vector3(0.62, 0.81, -0.6), 0, CartKit.UPRIGHT],
			["pair pipe", Vector3(0.22, 0.81, -0.6), 0, CartKit.UPRIGHT],
			["pair pipe", Vector3(0.62, 0.81, -0.15), 0, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.62, 0.81, 0.3), 0, CartKit.UPRIGHT],
			["pair pipe", Vector3(0.22, 0.81, 0.3), 0, CartKit.UPRIGHT],
			["floor_grate #roof", Vector3(0, 1.56, -0.15), "post"],
			["pair cinder_block", Vector3(0.5, 0.21, -1.2), 1],
			["maybe wrecking_ball", Vector3(0, 0.42, -2.2), 1],
		],
	},
	"Sand Fort": {
		trick = "cannon", hold = 0.32, little = [Vector3(0, 0.11, 1.1), 2], driver = [Vector3(0, 0.11, 0.1), 0],
		rows = [
			["pirate_cannon", Vector3(0, 0.41, -1.35), 1],
			["pair sandbag #bag", Vector3(0.6, 0.24, -0.7), 0, CartKit.TO_RIGHT],
			["pair sandbag", Vector3(0.6, 0.5, -0.7), "bag", CartKit.TO_RIGHT],
			["pair side_plank", Vector3(0.8, 0.36, -0.1), 0],
			["maybe flamingo", Vector3(0.6, 0.56, 0.4), 0],
		],
	},
	"Camel": {
		trick = "arm", hold = 0.4, little = [Vector3(0.28, 0.86, 0.1), "hump"],
		rows = [
			["wooden_arm", Vector3(0, 0.51, -1.3), 1],
			["pair barrel #hump", Vector3(0.28, 0.485, 0.1), 0],
			["pair side_plank", Vector3(0.8, 0.36, -0.1), 0],
			["low_board", Vector3(0, 0.26, -1.62), 1, CartKit.TO_RIGHT],
		],
	},
	"boss": {
		hold = 0.5,
		little = [Vector3(0, 0.11, -0.2), 0],
		rows = [
			["metal_wall", Vector3(0, 0.56, -1.55), 1],
			["ram_skull", Vector3(0, 0.4, -1.9), 1],
			["pair pipe", Vector3(0.3, 0.81, -0.65), 0, CartKit.UPRIGHT],
			["pair steel_beam", Vector3(0.66, 0.81, -0.65), 0, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.66, 0.81, 0.25), 0, CartKit.UPRIGHT],
			["floor_grate #roof", Vector3(0, 1.56, -0.2), "post"],
			["wrecking_ball", Vector3(0, 2.01, -0.2), "roof", CartKit.UPRIGHT],
			["pair metal_side #side", Vector3(0.82, 0.46, -0.1), 0],
			["pair cactus", Vector3(1.32, 0.4, -0.5), "side", CartKit.TO_RIGHT],
			["pair cactus", Vector3(1.32, 0.4, 0.3), "side", CartKit.TO_RIGHT],
			["pair wheel_spikes", Vector3(1.2, -0.12, -1.2), 1, CartKit.TO_RIGHT],
			["pair wheel_spikes", Vector3(1.2, -0.12, 1.2), 2, CartKit.TO_RIGHT],
		],
	},
}
