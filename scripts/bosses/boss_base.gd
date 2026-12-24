extends Node3D
class_name BossBase
## Two-phase boss: destructible parts (turrets/pylons) then vulnerable core.
## Part/core nodes are Area3D (BossPart) in the "enemies" group.

signal defeated

const ProjectileScene := preload("res://scenes/combat/Projectile.tscn")
const PartScene := preload("res://scenes/bosses/BossPart.tscn")

@export var boss_kind := "canyon_guardian"
@export var core_hp := 320.0
@export var part_hp := 60.0
@export var part_count := 4

var core: BossPart
var parts: Array[BossPart] = []
var core_vulnerable := false
var _defeating := false

var _player: Node3D
var _t := 0.0
var _attack_t := 1.5
var _summon_t := 8.0
var _shield: Node3D


func _ready() -> void:
	add_to_group("boss")
	var mesh_path := "res://assets/3d/exported/boss_canyon_guardian.glb"
	if boss_kind == "leviathan_core":
		mesh_path = "res://assets/3d/exported/boss_leviathan_core.glb"
	var mesh: Node3D = load(mesh_path).instantiate()
	add_child(mesh)  # cannons already face +Z (toward the player) as exported
	_player = get_tree().get_first_node_in_group("player")
	core_hp *= float(GameManager.tuning()["enemy_hp"])
	part_hp *= float(GameManager.tuning()["enemy_hp"])

	core = PartScene.instantiate()
	core.setup("", core_hp)  # invisible trigger; the body mesh contains the core visual
	core.vulnerable = false
	if boss_kind == "leviathan_core":
		core.hit_size.x = 5.2  # matches its larger glowing sphere
	add_child(core)
	core.position = Vector3(0, 2.5, 0)
	core.destroyed.connect(_on_core_destroyed)

	_shield = _make_shield()
	add_child(_shield)
	_shield.position = Vector3(0, 2.5, 0)

	for i in part_count:
		var part := PartScene.instantiate()
		part.setup("res://assets/3d/exported/boss_turret_pod.glb" if boss_kind == "canyon_guardian" else "res://assets/3d/exported/boss_pylon.glb", part_hp)
		add_child(part)
		part.position = _part_position(i)
		part.destroyed.connect(_on_part_destroyed)
		parts.append(part)


func _part_position(i: int) -> Vector3:
	if boss_kind == "canyon_guardian":
		var sx := -1.0 if i % 2 == 0 else 1.0
		var sy := -1.0 if i < 2 else 1.0
		return Vector3(sx * 7.0, 2.0, sy * 3.5)
	var sx2 := -1.0 if i % 2 == 0 else 1.0
	var sy2 := -1.0 if i < 2 else 1.0
	return Vector3(sx2 * 8.0, 1.5, sy2 * 3.0)


func _make_shield() -> Node3D:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 4.0
	sph.height = 8.0
	mi.mesh = sph
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.4, 0.7, 1.0, 0.18)
	m.emission_enabled = true
	m.emission = Color(0.3, 0.6, 1.0)
	m.emission_energy_multiplier = 1.5
	mi.material_override = m
	return mi


func _physics_process(delta: float) -> void:
	if _defeating:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
		if _player == null:
			return
	_t += delta
	# Hold station ahead of the player.
	var target_z := _player.global_position.z - 90.0
	global_position.z = lerpf(global_position.z, target_z, 0.8 * delta)
	global_position.x = sin(_t * 0.5) * 6.0
	global_position.y = 6.0 + sin(_t * 0.8) * 0.5

	_attack_t -= delta
	if _attack_t <= 0.0:
		_attack()
	if core_vulnerable and boss_kind == "leviathan_core":
		_summon_t -= delta
		if _summon_t <= 0.0:
			_summon_t = 9.0
			_summon_drones()


func _attack() -> void:
	var rate := float(GameManager.tuning()["enemy_rate"])
	var alive := parts.filter(func(p): return not p.is_dead())
	if alive.is_empty():
		_attack_t = 0.55 / rate
		# Core spiral burst, at flight height so it can actually reach the player.
		var origin := Vector3(core.global_position.x, _player.global_position.y, core.global_position.z)
		for i in 6:
			var dir := Vector3(sin(_t * 2.0 + i * TAU / 6.0), 0, 1).normalized()
			_fire_from(origin, dir)
		return
	_attack_t = (1.3 if boss_kind == "canyon_guardian" else 1.0) / rate
	for p in alive:
		_fire_from(p.global_position, (_player.global_position - p.global_position).normalized())


func _fire_from(pos: Vector3, dir: Vector3) -> void:
	var p: Projectile = ProjectileScene.instantiate()
	p.setup(dir, 55.0, 14.0, false)
	get_parent().add_child(p)
	p.global_position = pos
	AudioManager.play_sfx("enemy_laser", 0.1)


func _summon_drones() -> void:
	var scene := load("res://scenes/enemies/Enemy.tscn")
	for i in 3:
		var e: Enemy = scene.instantiate()
		e.setup("drone", 1.0)
		e.position = global_position + Vector3((i - 1) * 6.0, 3.0, 6.0)
		get_parent().add_child(e)


func _on_part_destroyed(_part: BossPart) -> void:
	AudioManager.play_sfx("explosion_big")
	EventBus.camera_shake.emit(0.5)
	report_health()
	if parts.all(func(p): return p.is_dead()):
		core_vulnerable = true
		core.vulnerable = true
		_shield.visible = false
		AudioManager.play_sfx("boss_alarm")
		EventBus.objective_changed.emit("DESTRUA O NÚCLEO CENTRAL")


func _on_core_destroyed(_part: BossPart = null) -> void:
	if _defeating:
		return
	_defeating = true
	EventBus.boss_state.emit(false, 0.0)
	EventBus.objective_changed.emit("ALVO ELIMINADO")
	Engine.time_scale = 0.35
	get_tree().create_timer(1.0).timeout.connect(_end_defeat)
	for i in 6:
		get_tree().create_timer(0.25 * i).timeout.connect(
			EffectsManager.explode.bind(global_position + Vector3(
				randf_range(-6, 6), randf_range(0, 5), randf_range(-4, 4)), true))
	AudioManager.play_sfx("explosion_big")


func _end_defeat() -> void:
	Engine.time_scale = 1.0
	EffectsManager.explode(global_position, true)
	defeated.emit()


## The bar covers turrets and core, so every hit on the boss shows up.
func report_health() -> void:
	var left := maxf(core.hp, 0.0)
	for p in parts:
		left += maxf(p.hp, 0.0)
	EventBus.boss_state.emit(true, clampf(left / (core_hp + part_hp * parts.size()), 0.0, 1.0))