class_name ChaseView
extends CameraView
## Follows behind your cart on the way down.


func move(camera: Camera3D, run: CrashRun, delta: float, snap: bool) -> void:
	var cart := run.player.global_transform if snap else run.player.get_global_transform_interpolated()
	var ahead := -cart.basis.z
	ahead.y *= 0.6
	var want := cart.origin - ahead.normalized() * 6.4 + Vector3.UP * 3.3
	camera.position = want if snap else camera.position.lerp(want, glide(9.0, delta))
	keep_above_ground(camera, 1.0)
	camera.look_at(cart.origin + ahead * 7.0 + Vector3.UP * 0.9)
