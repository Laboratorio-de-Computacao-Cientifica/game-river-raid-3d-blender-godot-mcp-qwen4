extends Node3D
class_name LevelManager
## Streams modular river chunks, configures the biome environment,
## runs the wave director and triggers/finishes the boss fight.

const ChunkScene := preload("res://scenes/level/RiverChunk.tscn")
const WaterShader := preload("res://assets/shaders/water.gdshader")
const SkyShader := preload("res://assets/shaders/sky.gdshader")
const CHUNK_LEN := 80.0
const AHEAD := 6

var level: LevelResource
var player: PlayerController
var director: WaveDirector
var boss: BossBase
var distance := 0.0
var boss_spawned := false
var mission_done := false

var _chunks: Array[RiverChunk] = []
var _pool: Array[RiverChunk] = []
var _water_mat: ShaderMaterial
var _motes: GPUParticles3D
var _rng := RandomNumberGenerator.new()
var _next_index := 0
var _health_t := 0.5


func setup(level: LevelResource, player_node: PlayerController) -> void:
	_rng.seed = randi()
	self.level = level
	self.player = player_node
	_water_mat = water_material(level)
	build_environment(level, self)
	_setup_motes()
	director = WaveDirector.new()
	director.level = level
	director.player = player
	add_child(director)
	AudioManager.play_music(level.music_path)
	AudioManager.play_ambience(level.biome)
	AudioManager.start_engine()
	EventBus.objective_changed.emit(level.objective)
	for i in AHEAD:
		_spawn_chunk()


static func water_material(level: LevelResource) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = WaterShader
	m.set_shader_parameter("deep_color", level.water_deep)
	m.set_shader_parameter("shallow_color", level.water_shallow)
	m.set_shader_parameter("sky_color", level.sky_horizon)
	m.set_shader_parameter("glow", level.water_glow)
	if level.water_glow > 0.2:
		m.set_shader_parameter("foam_color", level.water_shallow.lightened(0.35))
	return m


## Sky, fog, post-processing and sun of a biome, also used by the menu backdrop.
static func build_environment(level: LevelResource, parent: Node) -> void:
	var quality: String = SaveManager.get_quality()
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = SkyShader
	sky_mat.set_shader_parameter("top_color", level.sky_top)
	sky_mat.set_shader_parameter("horizon_color", level.sky_horizon)
	sky_mat.set_shader_parameter("cloud_color", level.cloud_color)
	sky_mat.set_shader_parameter("cloud_cover", level.cloud_cover)
	sky_mat.set_shader_parameter("stars", level.stars)
	var sky := Sky.new()
	sky.sky_material = sky_mat

	var we := Environment.new()
	we.background_mode = Environment.BG_SKY
	we.sky = sky
	we.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	we.ambient_light_sky_contribution = level.sky_ambient
	we.ambient_light_color = level.ambient_color
	we.ambient_light_energy = 1.0
	we.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.tonemap_white = 4.0
	we.glow_enabled = quality != "low"
	we.glow_intensity = 0.7
	we.glow_bloom = 0.05
	we.glow_hdr_threshold = 1.1
	we.ssao_enabled = quality == "high" or quality == "ultra"  # Forward+ only
	we.fog_enabled = true
	we.fog_light_color = level.fog_color
	we.fog_density = level.fog_density
	we.fog_aerial_perspective = 0.2
	we.fog_sun_scatter = 0.2
	we.fog_sky_affect = 0.08
	we.adjustment_enabled = true
	we.adjustment_saturation = 1.12
	we.adjustment_contrast = 1.06
	var env := WorldEnvironment.new()
	env.environment = we
	parent.add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-level.sun_angle, -55.0, 0.0)
	sun.light_color = level.sun_color
	sun.light_energy = level.sun_energy
	sun.shadow_enabled = quality != "low"
	sun.directional_shadow_max_distance = 130.0
	parent.add_child(sun)


## Drifting ambient particles that travel with the player (snow, pollen, embers).
func _setup_motes() -> void:
	var p := GPUParticles3D.new()
	p.amount = 90 if SaveManager.get_quality() == "low" else 350
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-60, -30, -110), Vector3(120, 70, 170))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(20, 9, 55)
	pm.gravity = Vector3(0, -level.mote_fall * 0.4, 0)
	pm.direction = Vector3(0.3, -signf(level.mote_fall), 0.2)
	pm.initial_velocity_min = 0.3
	pm.initial_velocity_max = 0.3 + absf(level.mote_fall)
	pm.scale_min = 0.5
	pm.scale_max = 1.4
	pm.color = level.mote_color
	p.process_material = pm
	p.draw_pass_1 = ArtKit.sprite_mesh(0.16, false)
	p.position = Vector3(0, 8, -45)
	player.add_child(p)
	p.top_level = true
	_motes = p


func _physics_process(delta: float) -> void:
	if player == null or mission_done:
		return
	_motes.global_position = Vector3(0, 8, player.global_position.z - 45.0)
	distance = maxf(distance, -player.global_position.z)
	var prog := clampf(distance / level.level_length, 0.0, 1.0)
	EventBus.progress_changed.emit(prog)
	director.progress = prog

	while _farthest_z() > player.global_position.z - AHEAD * CHUNK_LEN:
		_spawn_chunk()
	for c in _chunks.duplicate():
		if c.position.z > player.global_position.z + CHUNK_LEN:
			_recycle(c)

	if not boss_spawned and distance >= level.level_length - 140.0:
		_spawn_boss()
	if boss != null:
		_health_t -= delta
		if _health_t <= 0.0:
			_health_t = 0.5
			boss.report_health()


func _farthest_z() -> float:
	var z := INF
	for c in _chunks:
		z = minf(z, c.position.z)
	return z


func _spawn_chunk() -> void:
	var chunk: RiverChunk
	if _pool.is_empty():
		chunk = ChunkScene.instantiate()
		add_child(chunk)
	else:
		chunk = _pool.pop_back()
		add_child(chunk)
	chunk.setup(level, _next_index, _water_mat, _rng)
	chunk.position = Vector3(0, 0, -_next_index * CHUNK_LEN)
	_next_index += 1
	_chunks.append(chunk)


func _recycle(c: RiverChunk) -> void:
	_chunks.erase(c)
	remove_child(c)
	_pool.append(c)


func _spawn_boss() -> void:
	boss_spawned = true
	director.enabled = false
	var boss_node: BossBase = load(level.boss_scene_path).instantiate()
	boss_node.position = Vector3(0, 6, player.global_position.z - 130.0)
	add_child(boss_node)
	boss = boss_node
	boss.defeated.connect(_on_boss_defeated)
	AudioManager.play_music("res://assets/audio/music/boss_theme.ogg")
	AudioManager.play_sfx("boss_alarm")
	EventBus.boss_state.emit(true, 1.0)
	EventBus.objective_changed.emit("DESTRUA O NÚCLEO CENTRAL")
	EventBus.camera_shake.emit(0.4)


func _on_boss_defeated() -> void:
	if mission_done:
		return
	mission_done = true
	GameManager.finish_mission(true)