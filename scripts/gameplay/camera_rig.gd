extends Node3D
class_name CameraRig
## Smooth chase camera with explosion shake. Follows the player via lerp.

@export var target: Node3D

var _cam: Camera3D
var _shake := 0.0
var _t := 0.0


func _ready() -> void:
	_cam = Camera3D.new()
	_cam.fov = 72.0
	_cam.far = 600.0
	add_child(_cam)
	EventBus.camera_shake.connect(add_shake)


func add_shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


func _physics_process(delta: float) -> void:
	_t += delta
	if target == null:
		return
	var desired := target.global_position + Vector3(0, 5.5, 11.0)
	global_position = global_position.lerp(desired, 1.0 - exp(-6.0 * delta))
	_cam.look_at(target.global_position + Vector3(0, -2.0, -30.0), Vector3.UP)
	if _shake > 0.001:
		_shake = maxf(0.0, _shake - delta * 1.8)
		var s := _shake * 0.35
		_cam.rotation.z += sin(_t * 47.0) * s * 0.12
		_cam.rotation.x += sin(_t * 39.0) * s * 0.08
		_cam.position = Vector3(sin(_t * 53.0), cos(_t * 44.0), 0) * s * 0.3
	else:
		_cam.position = Vector3.ZERO