class_name CameraView
extends RefCounted
## One way of looking at a run. CameraRig picks which one is in use.


## `snap` means jump there instead of gliding.
func move(_camera: Camera3D, _run: CrashRun, _delta: float, _snap: bool) -> void:
	pass


## Called when the rig switches to another view.
func leave() -> void:
	pass


static func keep_above_ground(camera: Camera3D, run: CrashRun, gap: float) -> void:
	var ground := run.context.ground.height(camera.position.x, camera.position.z)
	camera.position.y = maxf(camera.position.y, ground + gap)


## How far to glide this frame. A higher speed catches up sooner.
static func glide(speed: float, delta: float) -> float:
	return 1.0 - exp(-delta * speed)
