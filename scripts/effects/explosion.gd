extends Node3D
class_name Explosion
## Pooled one-shot explosion: sparks + smoke + light flash. Emits `finished` when done.

signal finished

var _t := 0.0
var _dur := 1.0
var _sparks: GPUParticles3D
var _smoke: GPUParticles3D
var _light: OmniLight3D
var _flash: MeshInstance3D
var _ring: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _big := false


func _ready() -> void:
	_sparks = _make_particles(Color(1.0, 0.6, 0.1), 48, 0.5, 4.0, 14.0, 0.5)
	_smoke = _make_particles(Color(0.15, 0.15, 0.15, 0.55), 24, 1.1, 1.0, 4.0, 0.9)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.7, 0.3)
	_flash = ArtKit.glow(1.0, Color(1.0, 0.72, 0.35))
	_make_ring()
	add_child(_sparks)
	add_child(_smoke)
	add_child(_light)
	add_child(_flash)
	add_child(_ring)
	set_process(false)


## Thin shockwave that expands and fades.
func _make_ring() -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 0.9
	torus.outer_radius = 1.0
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_ring = MeshInstance3D.new()
	_ring.mesh = torus
	_ring.material_override = _ring_mat
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.rotation.x = 0.35


func _make_particles(color: Color, amount: int, lifetime: float, v_min: float, v_max: float, scale_max: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.one_shot = true
	p.emitting = false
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
	var fade := Gradient.new()
	fade.set_color(1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	pm.color_ramp = ramp
	p.process_material = pm
	p.draw_pass_1 = ArtKit.sprite_mesh(2.6, v_max > 0.0 and color.r > 0.5)  # fire adds, smoke blends
	return p


func trigger(pos: Vector3, big: bool, sound: bool = true) -> void:
	global_position = pos
	_dur = 1.3 if big else 0.7
	_sparks.amount = 72 if big else 40
	_smoke.amount = 36 if big else 18
	_light.omni_range = 18.0 if big else 9.0
	_light.light_energy = 8.0 if big else 4.0
	_sparks.restart()
	_smoke.restart()
	_big = big
	_t = 0.0
	_update_blast()
	set_process(true)
	if sound:
		AudioManager.play_sfx("explosion_big" if big else "explosion_small")
	EventBus.camera_shake.emit(0.5 if big else 0.2)


func _process(delta: float) -> void:
	_t += delta
	_light.light_energy = lerpf(_light.light_energy, 0.0, 6.0 * delta)
	_update_blast()
	if _t > _dur:
		set_process(false)
		finished.emit()


func _update_blast() -> void:
	var flash := clampf(1.0 - _t / 0.22, 0.0, 1.0)
	_flash.scale = Vector3.ONE * (9.0 if _big else 4.0) * (1.2 - flash * 0.5)
	_flash.transparency = 1.0 - flash
	_flash.visible = flash > 0.0
	var wave := clampf(_t / 0.45, 0.0, 1.0)
	_ring.scale = Vector3.ONE * lerpf(0.5, 9.0 if _big else 2.2, sqrt(wave))
	_ring_mat.albedo_color = Color(1.0, 0.75, 0.45, (0.6 if _big else 0.35) * (1.0 - wave))
	_ring.visible = wave < 1.0