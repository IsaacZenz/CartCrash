class_name WinterCarts
## Made for the snow on Winter Mountain. See CartKit for how to read this.

const CARTS := {
	"Snow Plow": {
		trick = "plow", hold = 0.45, front_wheels = "tractor_tire", back_wheels = "tractor_tire",
		little = [Vector3(0, 0.11, 1.05), 2], driver = [Vector3(0, 0.11, -0.2), 0],
		rows = [
			["metal_wall", Vector3(0, 0.56, -1.55), 1],
			["snow_plow", Vector3(0, 0.34, -1.96), 1],
			["pair steel_beam", Vector3(0.66, 0.71, 0.65), 2, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.66, 0.71, 1.45), 2, CartKit.UPRIGHT],
			["floor_grate #roof", Vector3(0, 1.46, 1.05), "post"],
			["pair sandbag", Vector3(0.4, 1.64, 1.05), "roof"],
			["maybe disco_ball", Vector3(0, 1.81, 1.05), "roof"],
		],
	},
	"Bobsled": {
		trick = "rocket", little = [Vector3(0, 0.11, -0.9), 1], driver = [Vector3(0, 0.11, 0.0), 0],
		rows = [
			["turtle_shell #nose", Vector3(0, 0.56, -1.75), 1],
			["pair steel_plank", Vector3(0.5, 0.0, -2.0), 1],
			["pair side_plank", Vector3(0.45, 0.36, -0.8), 1],
			["pair side_plank", Vector3(0.8, 0.36, 0.75), 2],
			["pair jet_engine", Vector3(0.4, 0.45, 2.15), 2],
			["pair extinguisher", Vector3(0.66, 0.24, -0.75), 1],
		],
	},
	"Whaler": {
		trick = "harpoon", hold = 0.35, little = [Vector3(0, 1.61, 0.0), "nest"],
		rows = [
			["harpoon_gun", Vector3(0, 0.41, -1.2), 1],
			["pair steel_beam", Vector3(0.6, 0.81, -0.35), 0, CartKit.UPRIGHT],
			["pair steel_beam #mast", Vector3(0.6, 0.81, 0.35), 0, CartKit.UPRIGHT],
			["floor_grate #nest", Vector3(0, 1.56, 0.0), "mast"],
			["swordfish", Vector3(0, 0.33, -2.45), 1],
			["pair side_plank", Vector3(0.8, 0.36, -0.8), 1],
			["pair side_plank", Vector3(0.8, 0.36, 0.8), 2],
			["sheet_wall", Vector3(0, 0.49, 1.68), 2],
		],
	},
	"Ice Cream Truck": {
		trick = "weight", hold = 0.3, little = [Vector3(0, 0.11, -0.3), 0],
		rows = [
			["metal_wall", Vector3(0, 0.56, -1.55), 1],
			["vending_machine", Vector3(0, 0.96, 2.02), 2],
			["pair fridge #fridge", Vector3(0.55, 0.71, -0.3), 0],
			["floor_grate #roof", Vector3(0, 1.36, -0.3), "fridge"],
			["disco_ball #ball", Vector3(0, 1.71, -0.3), "roof"],
			["pair cola_bottle", Vector3(0.45, 1.66, -0.3), "roof", CartKit.UPRIGHT],
		],
	},
	"boss": {
		hold = 0.42,
		back_wheels = "monster_tire", little = [Vector3(0, 0.11, 1.0), 2], driver = [Vector3(0, 0.11, -0.3), 0],
		rows = [
			["metal_wall", Vector3(0, 0.56, -1.55), 1],
			["digger_scoop", Vector3(0, 0.225, -2.2), 1],
			["pair steel_beam", Vector3(0.64, 0.81, 0.55), 2, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.64, 0.81, 1.45), 2, CartKit.UPRIGHT],
			["floor_grate #roof", Vector3(0, 1.56, 1.0), "post"],
			["disco_ball", Vector3(0, 1.91, 1.0), "roof"],
			["door", Vector3(0, 0.86, 1.72), 2],
			["pair metal_side", Vector3(0.82, 0.46, -0.5), 0],
			["pair stop_sign", Vector3(0.45, 0.66, -1.66), 1],
			["pair leaf_blower", Vector3(0.45, 1.78, 1.0), "roof"],
			["pair wheel_spikes", Vector3(1.2, -0.12, -1.2), 1, CartKit.TO_RIGHT],
		],
	},
}
