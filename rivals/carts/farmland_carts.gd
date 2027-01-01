class_name FarmlandCarts
## Farm machines, more or less. See CartKit for how to read this.

const CARTS := {
	"Chicken Coop": {
		trick = "roof",
		rows = [
			["plank_wall", Vector3(0, 0.49, -1.55), 1],
			["pair beam", Vector3(0.66, 0.71, -0.55), 0, CartKit.UPRIGHT],
			["pair beam #post", Vector3(0.66, 0.71, 0.3), 0, CartKit.UPRIGHT],
			["fortified_wall #roof", Vector3(0, 1.37, -0.15), "post", CartKit.UPRIGHT],
			["pair chicken_cage", Vector3(0.45, 1.68, -0.15), "roof"],
			["pair side_plank", Vector3(0.82, 0.36, -0.1), 0],
			["maybe chicken_cage", Vector3(0.5, 0.36, -1.2), 1],
		],
	},
	"Hay Wagon": {
		trick = "tower", hold = 0.35, back_wheels = "tractor_tire",
		little = [Vector3(0, 1.21, 1.0), "top"], driver = [Vector3(0, 0.11, -0.3), 0],
		rows = [
			["pair crate #hay", Vector3(0.28, 0.385, 1.0), 2],
			["crate #top", Vector3(0, 0.935, 1.0), "hay"],
			["plank_wall #front", Vector3(0, 0.49, -1.55), 1],
			["pair sharp_stick", Vector3(0.5, 0.5, -1.95), "front"],
			["sharp_stick", Vector3(0, 0.5, -1.95), "front"],
			["maybe pole", Vector3(0.7, 1.41, 1.5), 2, CartKit.UPRIGHT],
		],
	},
	"Thresher": {
		trick = "saws", hold = 0.4, back_wheels = "tractor_tire",
		little = [Vector3(-0.42, 0.11, 1.1), 2], driver = [Vector3(0.42, 0.11, 1.1), 2],
		rows = [
			["plank_wall #front", Vector3(0, 0.49, -1.55), 1],
			["pair saw_blade", Vector3(0.5, 0.5, -2.085), "front"],
			["pair side_plank #side", Vector3(0.8, 0.36, -0.1), 0],
			["pair saw_blade", Vector3(1.31, 0.4, -0.1), "side", CartKit.TO_RIGHT],
			["barrel", Vector3(0, 0.485, 0), 0],
		],
	},
	"Pitchfork Tractor": {
		trick = "spikes", hold = 0.4, back_wheels = "tractor_tire",
		little = [Vector3(0, 0.11, -0.95), 1], driver = [Vector3(0, 0.11, 0.9), 2],
		rows = [
			["plank_wall #front", Vector3(0, 0.49, -1.55), 1],
			["tusks", Vector3(0, 0.45, -2.06), "front"],
			["pair spike", Vector3(0.62, 0.5, -1.88), "front"],
			["pair barrel #engine", Vector3(0.45, 0.485, -0.1), 0],
			["pipe", Vector3(0.45, 1.56, -0.1), "engine", CartKit.UPRIGHT],
			["pair wheel_spikes", Vector3(1.43, 0.08, 1.2), 2, CartKit.TO_RIGHT],
		],
	},
	"boss": {
		hold = 0.6, back_wheels = "tractor_tire", little = [Vector3(0, 0.11, -0.15), 0],
		rows = [
			["metal_wall", Vector3(0, 0.56, -1.55), 1],
			["cow_catcher", Vector3(0, 0.25, -2.1), 1],
			["pair spike", Vector3(0.62, 0.72, -1.88), 1],
			["pair steel_beam", Vector3(0.6, 0.66, -0.55), 0, CartKit.UPRIGHT],
			["pair steel_beam #post", Vector3(0.6, 0.66, 0.25), 0, CartKit.UPRIGHT],
			["floor_grate #roof", Vector3(0, 1.37, -0.15), "post"],
			["pair disco_ball", Vector3(0.5, 1.07, -0.9), 1],
			["disco_ball", Vector3(0, 1.72, -0.15), "roof"],
			["pair flamingo", Vector3(0.6, 1.87, -0.15), "roof"],
			["pair metal_side #side", Vector3(0.82, 0.46, -0.1), 0],
			["pair spike_row", Vector3(1.05, 0.4, -0.1), "side", CartKit.TO_RIGHT],
			["jukebox", Vector3(0, 0.76, 1.93), 2],
		],
	},
}
