extends Node
## Headless test suite: run with
##   godot --headless --path . res://tests/test_runner.tscn
## Exit code 0 = all checks pass.

const PlayerScene := preload("res://scenes/player/RaptorX.tscn")
const EnemyScene := preload("res://scenes/enemies/Enemy.tscn")
const ProjectileScene := preload("res://scenes/combat/Projectile.tscn")
const PickupScene := preload("res://scenes/collectibles/Pickup.tscn")
const ChunkScene := preload("res://scenes/level/RiverChunk.tscn")

var _passes := 0
var _failures := 0
var _player: PlayerController


func _ready() -> void:
	await get_tree().process_frame
	_check_autoloads()
	_check_level_database()
	_check_glb_import()
	await _check_player_movement()
	await _check_projectile_hits_enemy()
	_check_pickup()
	_check_save_roundtrip()
	_check_chunk_populate()
	_check_audio()
	print("----")
	print("PASS: %d  FAIL: %d" % [_passes, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func _check(name: String, cond: bool) -> void:
	if cond:
		_passes += 1
		print("PASS  %s" % name)
	else:
		_failures += 1
		print("FAIL  %s" % name)


func _check_autoloads() -> void:
	_check("autoload EventBus", get_node_or_null("/root/EventBus") != null)
	_check("autoload SaveManager", get_node_or_null("/root/SaveManager") != null)
	_check("autoload AudioManager", get_node_or_null("/root/AudioManager") != null)
	_check("autoload GameManager", get_node_or_null("/root/GameManager") != null)


func _check_level_database() -> void:
	_check("5 levels defined", LevelDatabase.total_levels() == 5)
	var ok := true
	for i in LevelDatabase.total_levels():
		var l := LevelDatabase.get_level(i)
		ok = ok and not l.terrain_path.is_empty() and not l.boss_scene_path.is_empty()
		for p in l.prop_paths + l.obstacle_paths + l.structure_paths:
			ok = ok and ResourceLoader.exists(p)
	_check("all level asset paths exist", ok)


func _check_glb_import() -> void:
	var node := load("res://assets/3d/exported/raptor_x.glb").instantiate() as Node3D
	var aabb := node.get_children()
	var ok := false
	# Bounding box from the first mesh child.
	for c in node.get_children():
		if c is MeshInstance3D:
			var b := (c as MeshInstance3D).get_aabb()
			ok = b.size.z > 3.0 and b.size.x > 3.0 and b.size.y < 2.5
			break
	_check("raptor_x GLB imports with expected proportions", ok)
	node.free()


func _check_player_movement() -> void:
	_player = PlayerScene.instantiate()
	_player.level = LevelDatabase.get_level(0)
	_player.global_position = Vector3(0, 6, 0)
	add_child(_player)
	await get_tree().physics_frame
	var x0 := _player.global_position.x
	var fuel0 := _player.fuel
	_player.integrate(Vector2(1.0, 0.0), 0.5)
	_check("player moves laterally", _player.global_position.x > x0 + 5.0)
	_check("player advances forward", _player.global_position.z < -5.0)
	_check("fuel drains", _player.fuel < fuel0)
	_player.integrate(Vector2(1.0, 0.0), 5.0)
	_check("lateral clamped to river", absf(_player.global_position.x) <= 10.51)
	# Add player to group manually? _ready already did add_to_group("player").
	_check("player registered in group", _player.is_in_group("player"))


func _check_projectile_hits_enemy() -> void:
	var enemy: Enemy = EnemyScene.instantiate()
	enemy.setup("interceptor", 1.0)
	enemy.global_position = Vector3(0, 6, -40)
	add_child(enemy)
	var hp0 := enemy.hp
	var p: Projectile = ProjectileScene.instantiate()
	p.setup(Vector3(0, 0, -1), 120.0, 30.0, true)
	p.global_position = Vector3(0, 6, 0)
	add_child(p)
	for i in 30:
		await get_tree().physics_frame
		if enemy.hp < hp0:
			break
	_check("projectile damages enemy", enemy.hp < hp0)
	p.queue_free()
	enemy.queue_free()
	await get_tree().physics_frame


func _check_pickup() -> void:
	var fuel_before := _player.fuel
	var pk: Pickup = PickupScene.instantiate()
	pk.kind = "fuel"
	pk.global_position = _player.global_position
	add_child(pk)
	await get_tree().physics_frame
	pk.collected()
	_check("fuel pickup adds fuel", _player.fuel > fuel_before)
	pk.queue_free()


func _check_save_roundtrip() -> void:
	SaveManager.submit_result(0, 12345, 61.0)
	var best := SaveManager.get_best(0)
	_check("save roundtrip score", int(best.get("score", 0)) == 12345)
	_check("save rank computed", best.get("rank", "-") in ["S", "A", "B", "C"])


func _check_chunk_populate() -> void:
	var chunk: RiverChunk = ChunkScene.instantiate()
	add_child(chunk)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/water.gdshader")
	chunk.setup(LevelDatabase.get_level(0), 0, mat, rng)
	_check("chunk has props", chunk.prop_count > 0)
	var banks_ok := true
	for c in chunk.get_children():
		if c is Node3D and not (c is Area3D) and c.get_class() != "MeshInstance3D":
			if absf((c as Node3D).position.x) < 12.0 and not c.name.begins_with("Terrain"):
				# terrain/water are MeshInstance3D; instanced props are Node3D
				if (c as Node3D).get_child_count() > 0 and (c as Node3D).get_child(0) is MeshInstance3D:
					banks_ok = false
	_check("props kept outside river channel", banks_ok)
	chunk.queue_free()


func _check_audio() -> void:
	var am := get_node("/root/AudioManager")
	_check("sfx streams loaded", am._sfx_streams.size() >= 10)