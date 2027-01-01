class_name ValleyCarts
## What the neighbors in the Green Valley built from their sheds. See CartKit for how to read this.

const CARTS := {
	"Lawnmower": {
		trick = "plow", little = [Vector3(0, 0.11, 1.1), 2], driver = [Vector3(0, 0.11, -0.15), 0],
		rows = [
			["metal_wall", Vector3(0, 0.56, -1.55), 1],
			["pair metal_side", Vector3(0.82, 0.46, -0.1), 0],
			["snow_plow", Vector3(0, 0.34, -1.96), 1],
		],
	},
	"Picket Fence": {
		trick = "spikes", little = [Vector3(0.4, 0.11, -0.95), 1],
		rows = [
			["plank_wall #gate", Vector3(0, 0.49, -1.55), 1],
			["pair side_plank #fence", Vector3(0.8, 0.36, -0.1), 0],
			["spike_row", Vector3(0, 0.3, -1.78), "gate"],
			["spike_row", Vector3(0, 0.7, -1.78), "gate"],
			["pair spike_row", Vector3(1.02, 0.4, -0.1), "fence", CartKit.TO_RIGHT],
			["spike_row", Vector3(0, 0.0, 1.84), 2, CartKit.BACKWARDS],
			["maybe garden_gnome", Vector3(-0.5, 0.385, -1.1), 1],
		],
	},
	"Outhouse": {
		trick = "tower", hold = 0.3, little = [Vector3(0, 2.01, -0.3), "house"],
		rows = [
			["outhouse #house", Vector3(0, 1.06, -0.3), 0],
			["plank_wall", Vector3(0, 0.49, -1.55), 1],
			["maybe flamingo", Vector3(0.55, 0.56, -1.15), 1],
		],
	},
	"boss": {
		hold = 0.5,
		little = [Vector3(0, 0.11, 1.1), 2], driver = [Vector3(0, 0.11, -0.2), 0],
		rows = [
			["metal_wall", Vector3(0, 0.56, -1.55), 1],
			["log_ram", Vector3(0, 0.13, -2.5), 1],
			["pair metal_side", Vector3(0.82, 0.46, -0.1), 0],
			["pair beam", Vector3(0.66, 0.71, 0.75), 2, CartKit.UPRIGHT],
			["pair beam #post", Vector3(0.66, 0.71, 1.45), 2, CartKit.UPRIGHT],
			["fortified_wall #porch", Vector3(0, 1.37, 1.1), "post", CartKit.UPRIGHT],
			["pair stop_sign", Vector3(0.5, 0.56, -1.66), 1],
			["garden_gnome", Vector3(0, 1.705, 1.1), "porch"],
		],
	},
}
