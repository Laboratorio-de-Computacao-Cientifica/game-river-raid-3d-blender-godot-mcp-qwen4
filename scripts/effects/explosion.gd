extends Node3D
class_name Explosion
## Pooled one-shot explosion: sparks + smoke + light flash. Emits `finished` when done.

signal finished

var _t := 0.0
var _dur := 1.0
var _sparks: GPUParticles3D
var _smoke: GPUParticles3D
var _light: OmniLight3D


func _ready() -> void:
	_sparks = _make_particles(Color(1.0, 0.6, 0.1), 48, 0.5, 14.0, -6.0, 0.5)
	_smoke = _make_particles(Color(0.15, 0.15, 0.15, 0.7), 24, 1.1, 4.0, 1.5, 0.9)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.7, 0.3)
	add_child(_sparks)
	add_child(_smoke)
	add_child(_light)
	set_process(false)


func _make_particles(color: Color, amount: int, lifetime: float, v_min: float, v_max: float, scale_max: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.one_shot = true
	p.explosiveness = 1.0
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 180.0
	pm.gravity = Vector3(0, v_max * 0.4, 0)
	pm.initial_velocity_min = v_min
	pm.initial_velocity_max = v_max
	pm.scale_min = scale_max * 0.4
	pm.scale_max = scale_max
	pm.color = color
	p.process_material = pm
	return p


func trigger(pos: Vector3, big: bool) -> void:
	global_position = pos
	_dur = 1.3 if big else 0.7
	_sparks.amount = 72 if big else 40
	_smoke.amount = 36 if big else 18
	_light.omni_range = 18.0 if big else 9.0
	_light.light_energy = 8.0 if big else 4.0
	_sparks.restart()
	_smoke.restart()
	_t = 0.0
	set_process(true)
	AudioManager.play_sfx("explosion_big" if big else "explosion_small")
	EventBus.camera_shake.emit(0.5 if big else 0.2)


func _process(delta: float) -> void:
	_t += delta
	_light.light_energy = lerpf(_light.light_energy, 0.0, 6.0 * delta)
	if _t > _dur:
		set_process(false)
		finished.emit()