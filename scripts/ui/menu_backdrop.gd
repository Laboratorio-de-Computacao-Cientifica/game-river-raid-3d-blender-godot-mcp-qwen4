class_name MenuBackdrop
extends Node3D
## Live 3D background for the menus: the Raptor-X cruising over a real mission river.

const ChunkScene := preload("res://scenes/level/RiverChunk.tscn")
const CHUNK_COUNT := 6
const SPEED := 18.0

var level_index := 0

var _chunks: Array[RiverChunk] = []
var _ship: Node3D
var _cam: Camera3D
var _t := 0.0


func _ready() -> void:
	var level := LevelDatabase.get_level(level_index)
	LevelManager.build_environment(level, self)
	var water := LevelManager.water_material(level)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in CHUNK_COUNT:
		var chunk: RiverChunk = ChunkScene.instantiate()
		add_child(chunk)
		chunk.setup(level, i, water, rng)
		chunk.position.z = -i * RiverChunk.CHUNK_LEN
		# Scenery only: no collectibles or hazards in front of the camera.
		for child in chunk.get_children():
			if child is Area3D:
				child.queue_free()
		_chunks.append(chunk)

	_ship = Node3D.new()
	add_child(_ship)
	var mesh: Node3D = load(PlayerController.MESH_PATH).instantiate()
	_ship.add_child(mesh)
	for side in [-0.62, 0.62]:
		_ship.add_child(PlayerController.make_exhaust(Vector3(side, 0, 2.6)))

	_cam = Camera3D.new()
	_cam.fov = 66.0
	_cam.far = 600.0
	add_child(_cam)
	_process(0.0)


func _process(delta: float) -> void:
	_t += delta
	var z := -_t * SPEED
	_ship.position = Vector3(-0.7 + sin(_t * 0.45) * 0.9, 7.0 + sin(_t * 1.3) * 0.3, z)
	_ship.rotation = Vector3(0.0, 0.3 + sin(_t * 0.3) * 0.06, -0.12 - cos(_t * 0.45) * 0.22)
	# Camera to the left of the ship, so the menu column does not cover it.
	_cam.position = Vector3(-3.5, 9.4, z + 7.5)
	_cam.look_at(Vector3(-2.2, 5.6, z - 10.0), Vector3.UP)
	for chunk in _chunks:
		if chunk.position.z - RiverChunk.CHUNK_LEN * 0.5 > _cam.position.z + 20.0:
			chunk.position.z -= CHUNK_COUNT * RiverChunk.CHUNK_LEN
