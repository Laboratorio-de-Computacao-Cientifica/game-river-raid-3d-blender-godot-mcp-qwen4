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
	await _check_player_missile()
	_check_pickup()
	_check_save_roundtrip()
	_check_chunk_populate()
	_check_audio()
	await _check_big_targets_are_hittable()
	_check_difficulty()
	await _check_game_scene_smoke()
	await _check_boss_phases()
	await _check_menu_scenes()
	if is_instance_valid(_player):
		_player.free()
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
		ok = ok and l.terrain_paths.size() == 2 and not l.boss_scene_path.is_empty()
		for p in l.terrain_paths + l.prop_paths + l.obstacle_paths + l.structure_paths:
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
	_check("raptor_x nose points forward (-Z)", _nose_is_forward(node))
	node.free()
	_check_terrain_is_horizontal()


## The narrow tip of the fighter must be at -Z, Godot's flight direction.
func _nose_is_forward(node: Node) -> bool:
	var tip := Vector3.ZERO
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mesh := (c as MeshInstance3D).mesh
		for s in mesh.get_surface_count():
			for v in mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				if v.z < tip.z:
					tip = v
	return tip.z < -2.9 and absf(tip.x) < 0.2


## Regression: the terrain was once exported standing up, as a wall across the river.
func _check_terrain_is_horizontal() -> void:
	var clear_channel := true
	for i in LevelDatabase.total_levels():
		for path in LevelDatabase.get_level(i).terrain_paths:
			var node: Node = load(path).instantiate()
			for c in node.find_children("*", "MeshInstance3D", true, false):
				var mesh := (c as MeshInstance3D).mesh
				for s in mesh.get_surface_count():
					if mesh.surface_get_material(s).resource_name != "rr_terrain":
						continue
					for v in mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
						# Flight corridor: |x| <= 10.5 + 3.1 half wingspan, y >= 4.
						if absf(v.x) < 13.6 and v.y > 4.0:
							clear_channel = false
			node.free()
	_check("terrain leaves the flight corridor clear", clear_channel)


func _check_player_movement() -> void:
	_player = PlayerScene.instantiate()
	_player.level = LevelDatabase.get_level(0)
	_player.position = Vector3(0, 6, 0)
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
	enemy.position = _player.global_position + Vector3(0, 0, -50)
	add_child(enemy)
	var hp0 := enemy.hp
	var p: Projectile = ProjectileScene.instantiate()
	p.setup(Vector3(0, 0, -1), 120.0, 10.0, true)
	p.position = _player.global_position + Vector3(0, 0, -10)
	add_child(p)
	for i in 30:
		await get_tree().physics_frame
		if not is_instance_valid(enemy):
			break
		if enemy.hp < hp0:
			break
	_check("projectile damages enemy", is_instance_valid(enemy) and enemy.hp < hp0)
	if is_instance_valid(p):
		p.queue_free()
	if is_instance_valid(enemy):
		enemy.queue_free()
	await get_tree().physics_frame


func _check_player_missile() -> void:
	var bomber: Enemy = EnemyScene.instantiate()
	bomber.setup("bomber", 5.0)
	bomber.position = _player.global_position + Vector3(0, 0, -55)
	add_child(bomber)
	await get_tree().physics_frame
	var hp0 := bomber.hp

	_player.energy = PlayerController.MAX_ENERGY
	Input.action_press("special")
	_player._update_weapons(1.0 / 60.0)
	Input.action_release("special")
	_check("missile consumes 25 energy", is_equal_approx(
		_player.energy, PlayerController.MAX_ENERGY - PlayerController.SPECIAL_COST))
	var missile: Projectile
	for projectile in get_tree().get_nodes_in_group("projectiles"):
		if projectile is Projectile and projectile.is_missile:
			missile = projectile
			break

	var has_visual := false
	if missile != null:
		var hit_shape := missile.get_node("HitShape") as CollisionShape3D
		var visual := missile.get_node("ProjectileVisual") as MeshInstance3D
		var shell := visual.mesh as CapsuleMesh
		has_visual = hit_shape.shape is SphereShape3D and \
			(hit_shape.shape as SphereShape3D).radius > 0.35 and \
			shell != null and shell.radius > 0.11 and \
			missile.get_node_or_null("Trail") is GPUParticles3D
	_check("special input creates a visible missile", has_visual)

	for i in 80:
		await get_tree().physics_frame
		if bomber.hp < hp0:
			break
	_check("missile deals 45 damage", is_instance_valid(bomber) and is_equal_approx(bomber.hp, hp0 - 45.0))

	if missile != null and is_instance_valid(missile):
		missile.queue_free()
	bomber.queue_free()
	await get_tree().physics_frame


func _check_pickup() -> void:
	var fuel_before := _player.fuel
	var pk: Pickup = PickupScene.instantiate()
	pk.kind = "fuel"
	pk.position = _player.global_position
	add_child(pk)
	await get_tree().physics_frame
	pk.collected()
	_check("fuel pickup adds fuel", _player.fuel > fuel_before)
	_check("engine stays on after refuel", not _player.engine_off)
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
		if c.is_in_group("deco") and absf((c as Node3D).position.x) < 12.0:
			banks_ok = false
	_check("props kept outside river channel", banks_ok)
	var pickups_ok := true
	for c in chunk.get_children():
		if c is Pickup and c._base_y < 4.0:
			pickups_ok = false
	_check("pickups float at flight height", pickups_ok)
	chunk.queue_free()


func _check_audio() -> void:
	var am := get_node("/root/AudioManager")
	_check("sfx streams loaded", am._sfx_streams.size() >= 18)
	var engine := am._engine_player.stream as AudioStreamWAV
	_check("engine loop covers the whole file",
		engine.loop_end == int(engine.get_length() * engine.mix_rate) and engine.loop_end > 100000)
	var tracks_ok := true
	for name in ["menu_theme", "boss_theme"]:
		tracks_ok = tracks_ok and ResourceLoader.exists(am.MUS_DIR + name + ".ogg")
	for i in LevelDatabase.total_levels():
		var l := LevelDatabase.get_level(i)
		tracks_ok = tracks_ok and ResourceLoader.exists(l.music_path) \
			and ResourceLoader.exists(am.AMB_DIR + "ambient_%s.ogg" % l.biome)
	_check("music and biome ambience exist", tracks_ok)


func _check_menu_scenes() -> void:
	GameManager.last_stats = {
		"level": 0, "score": 10, "time": 1.0, "kills": 1,
		"pickups": 1, "victory": true, "rank": "C",
	}
	for path in [
		"res://scenes/menus/MainMenu.tscn",
		"res://scenes/menus/MissionSelect.tscn",
		"res://scenes/menus/SettingsMenu.tscn",
		"res://scenes/ui/PauseMenu.tscn",
		"res://scenes/ui/ResultsScreen.tscn",
	]:
		var n: Node = load(path).instantiate()
		add_child(n)
		await get_tree().process_frame
		_check("menu scene builds: %s" % path.get_file(), n.get_child_count() > 0)
		n.free()


func _check_boss_phases() -> void:
	var boss: Node = load("res://scenes/bosses/BossCanyonGuardian.tscn").instantiate()
	add_child(boss)
	await get_tree().physics_frame
	_check("boss has 4 destructible parts", boss.parts.size() == 4)
	_check("boss core starts shielded", boss.core.vulnerable == false)
	for part in boss.parts:
		part.damage(9999.0)
	_check("boss core vulnerable after parts destroyed", boss.core.vulnerable == true)
	boss.core.damage(999999.0)
	_check("boss defeat sequence started", boss._defeating == true)
	Engine.time_scale = 1.0
	boss.free()


func _check_difficulty() -> void:
	var saved := SaveManager.get_difficulty()
	var taken: Array[float] = []
	var toughness: Array[float] = []
	for level in 3:
		SaveManager.set_difficulty(level)
		_player.health = 100.0
		_player.invulnerable = 0.0
		_player.damage_player(10.0)
		taken.append(100.0 - _player.health)
		var enemy: Enemy = EnemyScene.instantiate()
		enemy.setup("bomber", 1.0)
		add_child(enemy)
		toughness.append(enemy.hp)
		enemy.free()
	SaveManager.set_difficulty(saved)
	_check("difficulty scales damage taken", taken[0] < taken[1] and taken[1] < taken[2])
	_check("difficulty scales enemy health", toughness[0] < toughness[1] and toughness[1] < toughness[2])


## A real cannon shot from flight height, as the player fires it.
func _fire_at(x: float) -> void:
	var p: Projectile = ProjectileScene.instantiate()
	p.setup(Vector3(0, 0, -1), 130.0, 12.0, true)
	p.position = Vector3(x, _player.global_position.y - 0.1, _player.global_position.z - 5.0)
	add_child(p)
	for i in 40:
		await get_tree().physics_frame


func _check_big_targets_are_hittable() -> void:
	var bomber: Enemy = EnemyScene.instantiate()
	bomber.setup("bomber", 1.0)
	bomber.position = Vector3(0, 9.0, _player.global_position.z - 45.0)
	add_child(bomber)
	for i in 80:
		await get_tree().physics_frame
	var hp0 := bomber.hp
	await _fire_at(bomber.global_position.x + 2.0)
	_check("bomber spawned high is hit on the wing", bomber.hp < hp0)
	bomber.free()

	for kind in ["BossCanyonGuardian", "BossLeviathanCore"]:
		var boss: BossBase = load("res://scenes/bosses/%s.tscn" % kind).instantiate()
		add_child(boss)
		for i in 2:
			await get_tree().physics_frame
		boss.set_physics_process(false)
		boss.global_position = Vector3(0, boss.global_position.y, _player.global_position.z - 40.0)
		# Parts 2 and 0 share a column: front one first, then the one behind it.
		boss.parts[2].damage(9999.0)
		await _fire_at(boss.parts[0].global_position.x)
		_check("%s: rear part is hit after the front one falls" % kind, boss.parts[0].hp < boss.part_hp)
		for part in boss.parts:
			part.damage(9999.0)
		await _fire_at(boss.core.global_position.x)
		_check("%s: exposed core is hit" % kind, boss.core.hp < boss.core_hp)
		boss.free()


func _check_game_scene_smoke() -> void:
	GameManager.current_level = 0
	GameManager.state = GameManager.State.PLAYING
	var game: Node = load("res://scenes/gameplay/Game.tscn").instantiate()
	add_child(game)
	for i in 120:
		await get_tree().physics_frame
	var lm = game.get("level_manager")
	var pl = game.get("player")
	_check("game scene: chunks streamed", lm != null and lm._chunks.size() >= 4)
	_check("game scene: player advances", pl != null and pl.global_position.z < -20.0)
	_check("game scene: HUD built", game.get("hud") is CanvasLayer)
	game.free()