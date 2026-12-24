extends Area3D
class_name Enemy
## Interceptor / Bomber / Drone with per-kind flight and attack patterns.

const ProjectileScene := preload("res://scenes/combat/Projectile.tscn")
const MESHES := {
	"interceptor": "res://assets/3d/exported/enemy_interceptor.glb",
	"bomber": "res://assets/3d/exported/enemy_bomber.glb",
	"drone": "res://assets/3d/exported/enemy_drone.glb",
}
## "size" is the hitbox, matched to the model footprint.
const STATS := {
	"interceptor": {"hp": 30.0, "speed": 12.0, "fire": 1.6, "score": 100, "size": Vector3(3.6, 1.6, 3.2)},
	"bomber": {"hp": 80.0, "speed": 8.0, "fire": 2.4, "score": 250, "size": Vector3(4.6, 1.8, 4.2)},
	"drone": {"hp": 15.0, "speed": 30.0, "fire": 0.0, "score": 75, "size": Vector3(1.8, 1.6, 1.4)},
}

var kind := "interceptor"
var hp_mult := 1.0
var hp := 30.0
var score := 100
var _speed := 12.0
var _fire_interval := 1.6

var _player: Node3D
var _mesh: Node3D
var _fire_t := 1.0
var _t := 0.0
var _seed := randf() * TAU


func setup(k: String, mult: float) -> void:
	kind = k
	hp_mult = mult


func _ready() -> void:
	add_to_group("enemies")
	collision_mask = 0xFFFFFFFF
	var st: Dictionary = STATS[kind]
	hp = float(st["hp"]) * hp_mult * float(GameManager.tuning()["enemy_hp"])
	score = int(st["score"])
	_speed = float(st["speed"])
	_fire_interval = float(st["fire"]) / float(GameManager.tuning()["enemy_rate"])
	_mesh = load(MESHES[kind]).instantiate()
	add_child(_mesh)
	var shape := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = st["size"]
	shape.shape = s
	add_child(shape)
	_player = get_tree().get_first_node_in_group("player")


func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
		if _player == null:
			return
	_t += delta
	match kind:
		"interceptor":
			_move_interceptor(delta)
		"bomber":
			_move_bomber(delta)
		"drone":
			_move_drone(delta)
	# The player cannot change altitude, so every enemy must come down (or up) to the line of fire.
	global_position.y = move_toward(global_position.y, _player.global_position.y, 3.0 * delta)
	if global_position.z > _player.global_position.z + 40.0:
		queue_free()


func _move_interceptor(delta: float) -> void:
	global_position.z += _speed * delta
	var dx := _player.global_position.x - global_position.x
	global_position.x += clampf(dx, -6.0 * delta, 6.0 * delta)
	rotation.z = -clampf(dx * 0.05, -0.4, 0.4)
	_try_fire(delta, 1)


func _move_bomber(delta: float) -> void:
	global_position.z += _speed * delta
	global_position.x += sin(_t * 0.6 + _seed) * 2.0 * delta
	_try_fire(delta, 3)


func _move_drone(delta: float) -> void:
	global_position.z += _speed * 0.4 * delta
	var to_player := _player.global_position - global_position
	var dist := to_player.length()
	if dist < 70.0:
		global_position += to_player.normalized() * _speed * delta
	else:
		global_position.x += sin(_t * 2.0 + _seed) * 6.0 * delta
	rotation.z = sin(_t * 3.0) * 0.3


func _try_fire(delta: float, shots: int) -> void:
	if _fire_interval <= 0.0:
		return
	_fire_t -= delta
	if _fire_t > 0.0:
		return
	var dist := global_position.distance_to(_player.global_position)
	if dist > 160.0 or dist < 20.0:
		return
	_fire_t = _fire_interval
	for i in shots:
		var p: Projectile = ProjectileScene.instantiate()
		var dir := (_player.global_position - global_position).normalized()
		if shots > 1:
			dir = dir.rotated(Vector3.UP, (i - (shots - 1) * 0.5) * 0.12)
		p.setup(dir, 70.0, 10.0, false)
		get_parent().add_child(p)
		p.global_position = global_position
		AudioManager.play_sfx("enemy_laser")


func damage(amount: float) -> void:
	hp -= amount
	var tw := create_tween()
	tw.tween_property(_mesh, "scale", Vector3.ONE * 1.25, 0.05)
	tw.tween_property(_mesh, "scale", Vector3.ONE, 0.08)
	if hp <= 0.0:
		_die()
	else:
		AudioManager.play_sfx("hit_enemy")


func ram_player() -> void:
	damage(50.0)


func _die() -> void:
	EffectsManager.explode(global_position, kind == "bomber")
	GameManager.register_kill(score, kind)
	queue_free()