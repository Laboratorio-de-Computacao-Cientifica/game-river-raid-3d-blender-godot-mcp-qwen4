extends Node3D
class_name RiverChunk
## One recyclable river segment: terrain banks, water strip, props, hazards,
## structures and pickups. Populated by LevelManager with a seeded RNG.

const CHUNK_LEN := 80.0
const ObstacleScript := preload("res://scripts/level/obstacle.gd")
const PickupScene := preload("res://scenes/collectibles/Pickup.tscn")

var level: LevelResource
var index := 0
var prop_count := 0


func setup(level: LevelResource, idx: int, water_material: ShaderMaterial, rng: RandomNumberGenerator) -> void:
	clear()
	self.level = level
	index = idx
	prop_count = 0

	var terrain: Node3D = load(level.terrain_path).instantiate()
	add_child(terrain)

	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(26.0, CHUNK_LEN)
	pm.subdivide_width = 12
	pm.subdivide_depth = 40
	water.mesh = pm
	water.material_override = water_material
	add_child(water)

	_scatter_props(rng)
	_place_structures(rng)
	_place_obstacles(rng)
	_place_pickups(rng)


func _scatter_props(rng: RandomNumberGenerator) -> void:
	for i in 26:
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var inst: Node3D = load(level.prop_paths[rng.randi_range(0, level.prop_paths.size() - 1)]).instantiate()
		inst.add_to_group("deco")
		add_child(inst)
		inst.position = Vector3(
			side * rng.randf_range(13.5, 46.0),
			2.2,
			rng.randf_range(-CHUNK_LEN * 0.5, CHUNK_LEN * 0.5))
		inst.rotation.y = rng.randf() * TAU
		var s := rng.randf_range(0.8, 1.7)
		inst.scale = Vector3(s, s, s)
		prop_count += 1


func _place_structures(rng: RandomNumberGenerator) -> void:
	for i in rng.randi_range(1, 2):
		var path := level.structure_paths[rng.randi_range(0, level.structure_paths.size() - 1)]
		var inst: Node3D = load(path).instantiate()
		if not path.contains("bridge"):
			inst.add_to_group("deco")
		add_child(inst)
		if path.contains("bridge"):
			inst.position = Vector3(0, 2.6, rng.randf_range(-20, 20))
		else:
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			inst.position = Vector3(side * rng.randf_range(17.0, 30.0), 2.2,
				rng.randf_range(-30, 30))
			inst.rotation.y = rng.randf() * TAU
		prop_count += 1


func _place_obstacles(rng: RandomNumberGenerator) -> void:
	for i in rng.randi_range(2, 4):
		var ob := Area3D.new()
		ob.set_script(ObstacleScript)
		ob.mesh_path = level.obstacle_paths[rng.randi_range(0, level.obstacle_paths.size() - 1)]
		ob.sink_on_hit = ob.mesh_path.contains("buoy")
		add_child(ob)
		ob.position = Vector3(rng.randf_range(-8.5, 8.5), 0.4,
			rng.randf_range(-CHUNK_LEN * 0.5, CHUNK_LEN * 0.5))
		ob.rotation.y = rng.randf() * TAU


func _place_pickups(rng: RandomNumberGenerator) -> void:
	var fuel := PickupScene.instantiate()
	fuel.kind = "fuel"
	fuel.position = Vector3(rng.randf_range(-8.0, 8.0), 5.5,
		rng.randf_range(-CHUNK_LEN * 0.5, CHUNK_LEN * 0.5))
	add_child(fuel)
	if rng.randf() < 0.4:
		var energy := PickupScene.instantiate()
		energy.kind = "energy"
		energy.position = Vector3(rng.randf_range(-8.0, 8.0), 5.5,
			rng.randf_range(-CHUNK_LEN * 0.5, CHUNK_LEN * 0.5))
		add_child(energy)


func clear() -> void:
	for c in get_children():
		remove_child(c)
		c.free()