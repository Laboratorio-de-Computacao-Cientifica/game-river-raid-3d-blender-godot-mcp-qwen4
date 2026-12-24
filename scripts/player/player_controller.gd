extends Node3D
class_name PlayerController
## Raptor-X flight model: lateral/forward movement, fuel, health, energy, weapons.
## Movement integration is split into integrate() so tests can drive it without input.

signal player_state_changed

const MESH_PATH := "res://assets/3d/exported/raptor_x.glb"
const ProjectileScene := preload("res://scenes/combat/Projectile.tscn")

const MAX_FUEL := 100.0
const MAX_HEALTH := 100.0
const MAX_ENERGY := 100.0
const RIVER_HALF_WIDTH := 10.5
const BASE_SPEED := 24.0
const SPEED_BONUS := 9.0
const LATERAL_SPEED := 17.0
const FIRE_COOLDOWN := 0.16
const SPECIAL_COOLDOWN := 0.9
const SPECIAL_COST := 25.0

var level: LevelResource
var fuel := MAX_FUEL
var health := MAX_HEALTH
var energy := MAX_ENERGY
var engine_off := false
var invulnerable := 0.0
var dead := false

var _speed := BASE_SPEED
var _fire_cd := 0.0
var _special_cd := 0.0
var _roll := 0.0
var _bob_t := 0.0
var _mesh: Node3D
var _hit_area: Area3D
var _muzzle: Node3D
var _exhaust_l: GPUParticles3D
var _exhaust_r: GPUParticles3D


func _ready() -> void:
	add_to_group("player")
	_build_visuals()
	EventBus.fuel_changed.emit(fuel)
	EventBus.health_changed.emit(health)
	EventBus.energy_changed.emit(energy)
	EventBus.lives_changed.emit(GameManager.lives)
	AudioManager.start_engine()


func _build_visuals() -> void:
	_mesh = load(MESH_PATH).instantiate()
	add_child(_mesh)

	_hit_area = Area3D.new()
	_hit_area.collision_mask = 0xFFFFFFFF
	add_child(_hit_area)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 1.2, 4.0)
	shape.shape = box
	_hit_area.add_child(shape)
	_hit_area.area_entered.connect(_on_area_entered)

	_muzzle = Node3D.new()
	_muzzle.position = Vector3(0, -0.1, -2.6)
	add_child(_muzzle)

	_exhaust_l = make_exhaust(Vector3(-0.62, 0, 2.6))
	_exhaust_r = make_exhaust(Vector3(0.62, 0, 2.6))
	add_child(_exhaust_l)
	add_child(_exhaust_r)


static func make_exhaust(pos: Vector3) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 24
	p.lifetime = 0.3
	p.one_shot = false
	p.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 0, 1)
	pm.spread = 6.0
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 5.0
	pm.initial_velocity_max = 9.0
	pm.scale_min = 0.7
	pm.scale_max = 1.3
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.08
	pm.color = Color(0.3, 0.8, 1.0, 0.85)
	var fade := Gradient.new()
	fade.set_color(1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	pm.color_ramp = ramp
	p.process_material = pm
	p.draw_pass_1 = ArtKit.sprite_mesh(0.55, true)
	p.position = pos
	return p


func get_input_vector() -> Vector2:
	var v := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var joy_x := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	var joy_y := Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	if absf(joy_x) > 0.15:
		v.x = joy_x * SaveManager.get_sensitivity()
	if absf(joy_y) > 0.15:
		v.y = -joy_y * SaveManager.get_sensitivity()
	return v


func _physics_process(delta: float) -> void:
	if GameManager.state != GameManager.State.PLAYING or dead:
		return
	var input := get_input_vector()
	integrate(input, delta)
	_update_weapons(delta)


## Pure-ish integration used by both the game loop and the tests.
func integrate(input: Vector2, dt: float) -> void:
	var drain_mult := 1.0
	if engine_off:
		drain_mult = 0.0
	_speed = lerpf(_speed, BASE_SPEED - input.y * SPEED_BONUS, 4.0 * dt)
	global_position.x = clampf(global_position.x + input.x * LATERAL_SPEED * dt,
		-RIVER_HALF_WIDTH, RIVER_HALF_WIDTH)
	global_position.z -= _speed * dt
	_bob_t += dt
	global_position.y = 6.0 + sin(_bob_t * 2.2) * 0.18

	var target_roll := -input.x * 0.55
	_roll = lerpf(_roll, target_roll, 8.0 * dt)
	rotation.z = _roll
	rotation.x = clampf((_speed - BASE_SPEED) * -0.012, -0.2, 0.2)

	fuel = maxf(0.0, fuel - level_fuel_drain() * dt)
	if fuel <= 0.0 and not engine_off:
		engine_off = true
		AudioManager.play_sfx("alarm_low_fuel")
	if engine_off:
		health = maxf(0.0, health - 6.0 * dt)
		if health <= 0.0:
			_death()
	energy = minf(MAX_ENERGY, energy + 3.0 * dt)
	invulnerable = maxf(0.0, invulnerable - dt)
	EventBus.fuel_changed.emit(fuel)
	EventBus.health_changed.emit(health)
	EventBus.energy_changed.emit(energy)
	AudioManager.set_engine_intensity(clampf(_speed / BASE_SPEED, 0.2, 1.4))


func level_fuel_drain() -> float:
	return (level.fuel_drain if level != null else 1.8) * float(GameManager.tuning()["fuel"])


func _update_weapons(delta: float) -> void:
	_fire_cd = maxf(0.0, _fire_cd - delta)
	_special_cd = maxf(0.0, _special_cd - delta)
	if Input.is_action_pressed("fire") and _fire_cd <= 0.0:
		_fire_cd = FIRE_COOLDOWN
		_spawn_projectile(130.0, 12.0, false)
		AudioManager.play_sfx("laser")
	if Input.is_action_pressed("special") and _special_cd <= 0.0 and energy >= SPECIAL_COST:
		_special_cd = SPECIAL_COOLDOWN
		energy -= SPECIAL_COST
		EventBus.energy_changed.emit(energy)
		_spawn_projectile(95.0, 45.0, true)
		AudioManager.play_sfx("missile")
		EventBus.camera_shake.emit(0.12)


func _spawn_projectile(speed: float, damage: float, is_missile: bool) -> void:
	var p: Projectile = ProjectileScene.instantiate()
	p.setup(Vector3(0, 0, -1), speed, damage, true, is_missile)
	get_parent().add_child(p)
	p.global_position = _muzzle.global_position


func add_fuel(amount: float) -> void:
	fuel = minf(MAX_FUEL, fuel + amount)
	engine_off = fuel <= 0.0
	EventBus.fuel_changed.emit(fuel)


func add_energy(amount: float) -> void:
	energy = minf(MAX_ENERGY, energy + amount)
	EventBus.energy_changed.emit(energy)


func damage_player(amount: float) -> void:
	if invulnerable > 0.0 or dead:
		return
	health = maxf(0.0, health - amount * float(GameManager.tuning()["damage"]))
	EventBus.health_changed.emit(health)
	EventBus.player_damaged.emit(amount)
	AudioManager.play_sfx("hit_player")
	EventBus.camera_shake.emit(0.25)
	if health <= 0.0:
		_death()


func _death() -> void:
	if dead:
		return
	dead = true
	EffectsManager.explode(global_position, true)
	AudioManager.play_sfx("explosion_big")
	_mesh.visible = false
	var game_over: bool = GameManager.register_death()
	dead = false
	_mesh.visible = true
	if game_over:
		GameManager.finish_mission(false)
	else:
		health = MAX_HEALTH
		invulnerable = 2.5
		fuel = maxf(fuel, 25.0)
		engine_off = false
		global_position.x = 0.0
		EventBus.health_changed.emit(health)


func _on_area_entered(area: Area3D) -> void:
	if area.is_in_group("enemy_projectiles"):
		area.consume()
		damage_player(12.0)
	elif area.is_in_group("pickups"):
		area.collected()
	elif area.is_in_group("obstacles"):
		area.consume()
		EffectsManager.explode(global_position, false)
		AudioManager.play_sfx("splash")
		damage_player(20.0)
	elif area.is_in_group("enemies"):
		area.ram_player()
		damage_player(25.0)


func set_mesh_visible(v: bool) -> void:
	_mesh.visible = v