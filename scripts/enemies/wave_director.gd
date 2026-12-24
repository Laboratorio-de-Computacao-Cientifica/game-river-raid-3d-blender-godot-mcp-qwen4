extends Node
class_name WaveDirector
## Spawns enemies ahead of the player. Rate and HP scale with mission progress.

const EnemyScene := preload("res://scenes/enemies/Enemy.tscn")

var level: LevelResource
var player: Node3D
var progress := 0.0  # 0..1
var enabled := true

var _spawn_t := 2.0
var _formation_t := 10.0


func _physics_process(delta: float) -> void:
	if not enabled or player == null:
		return
	var diff := (1.0 + progress * 2.5) * float(GameManager.tuning()["enemy_rate"])
	_spawn_t -= delta
	if _spawn_t <= 0.0:
		_spawn_t = randf_range(1.4, 2.6) / diff
		_spawn_single()
	_formation_t -= delta
	if _formation_t <= 0.0:
		_formation_t = randf_range(13.0, 19.0) / diff
		_spawn_formation()


func _pick_kind() -> String:
	var weights: Dictionary = level.enemy_weights if level != null else {"interceptor": 5, "bomber": 2, "drone": 3}
	var total := 0
	for k in weights:
		total += int(weights[k])
	var roll := randf() * float(total)
	var acc := 0
	for k in weights:
		acc += int(weights[k])
		if roll <= acc:
			return String(k)
	return "interceptor"


func _spawn_single() -> void:
	var e: Enemy = EnemyScene.instantiate()
	e.setup(_pick_kind(), level.enemy_hp_mult if level != null else 1.0)
	e.position = _spawn_point()
	get_parent().add_child(e)


func _spawn_formation() -> void:
	for i in 3:
		var e: Enemy = EnemyScene.instantiate()
		e.setup("drone", level.enemy_hp_mult if level != null else 1.0)
		var p := _spawn_point()
		p.x += (i - 1) * 5.0
		p.y += absf(i - 1) * 1.5
		e.position = p
		get_parent().add_child(e)


func _spawn_point() -> Vector3:
	return Vector3(
		randf_range(-9.0, 9.0),
		randf_range(4.5, 9.0),
		player.global_position.z - randf_range(200.0, 260.0))