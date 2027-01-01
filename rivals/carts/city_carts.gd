class_name CityCarts
## What drives around Downtown. See CartKit for how to read this.

const CARTS := {
	"Taxi": {
		trick = "roof", hold = 0.34, little = [Vector3(0.3, 0.11, 0.75), 2], driver = [Vector3(-0.3, 0.11, -0.05), 0],
		rows = [
			["metal_wall #hood", Vector3(0, 0.56, -1.55), 1],
			["chrome_bumper", Vector3(0, 0.14, -1.75), 1],
			["pair steel_beam", Vector3(0.7, 0.86, -0.1), 0, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.7, 0.86, 1.1), 2, CartKit.UPRIGHT],
			["floor_grate #roof", Vector3(0, 1.61, 0.5), "post"],
			["short_plank", Vector3(0, 1.75, 0.5), "roof", Vector3(0, PI / 2.0, PI / 2.0)],
			["pair car_door", Vector3(0.84, 0.5, 0.45), 2, CartKit.TO_RIGHT],
			["maybe tire_stack", Vector3(0, 0.47, 1.85), 2],
		],
	},
	"Snack Van": {
		trick = "rocket", hold = 0.38, little = [Vector3(0, 0.11, -0.45), 0],
		rows = [
			["pair fridge", Vector3(0.56, 0.71, -0.45), 0],
			["plank_wall", Vector3(0, 0.49, -1.55), 1],
			["log_ram", Vector3(0, 0.1, -2.4), 1],
			["jet_engine", Vector3(0, 0.45, 2.15), 2],
			["pair cola_bottle", Vector3(0.55, 1.56, -0.45), 0, CartKit.UPRIGHT],
		],
	},
	"Digger": {
		trick = "scoop", hold = 0.3, back_wheels = "tractor_tire",
		little = [Vector3(-0.42, 0.11, -0.2), 0], driver = [Vector3(0.42, 0.11, -0.2), 0],
		rows = [
			["sheet_wall", Vector3(0, 0.49, -1.55), 1],
			["digger_scoop", Vector3(0, 0.225, -2.01), 1],
			["pair pipe", Vector3(0.7, 0.81, 0.7), 2, CartKit.UPRIGHT],
			["pair pipe #pole", Vector3(0.7, 0.81, 1.5), 2, CartKit.UPRIGHT],
			["plank_wall", Vector3(0, 1.57, 1.1), "pole", CartKit.UPRIGHT],
			["pair cinder_block", Vector3(0.45, 0.21, -1.2), 1],
		],
	},
	"Grand Piano": {
		trick = "weight", hold = 0.3, little = [Vector3(0, 1.26, -1.1), "piano"],
		rows = [
			["piano #piano", Vector3(0, 0.685, -1.1), 1],
			["pair metal_side", Vector3(0.82, 0.46, -0.1), 0],
			["maybe disco_ball", Vector3(0, 0.41, 1.95), 2],
		],
	},
	"boss": {
		hold = 0.5,
		little = [Vector3(0, 0.11, 2.15), "trunk"], driver = [Vector3(0, 0.11, -0.5), 0],
		rows = [
			["scrap_deck #trunk", Vector3(0, 0.03, 2.15), 0],
			["pair wheel", Vector3(0.95, -0.12, 2.3), "trunk"],
			["pair wheel", Vector3(0.95, -0.12, 0.0), 0],
			["metal_wall", Vector3(0, 0.56, -1.55), 0],
			["chrome_bumper", Vector3(0, 0.14, -1.95), 0],
			["pair steel_beam", Vector3(0.66, 0.71, 1.7), 0, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.66, 0.71, 2.6), 0, CartKit.UPRIGHT],
			["floor_grate #roof", Vector3(0, 1.46, 2.15), "post"],
			["pair car_door", Vector3(0.84, 0.5, -0.5), 0, CartKit.TO_RIGHT],
			["pair car_door", Vector3(0.84, 0.5, 2.15), 0, CartKit.TO_RIGHT],
			["pair sheet_wall", Vector3(0.84, 0.49, 0.9), 0, CartKit.TO_RIGHT],
			["disco_ball", Vector3(0, 1.81, 2.15), "roof"],
			["pair stop_sign", Vector3(0.45, 0.6, -1.66), 0],
		],
	},
}
