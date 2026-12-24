class_name LevelDatabase
extends RefCounted
## Single source of truth for the five campaign biomes/missions.

const EXPORTED := "res://assets/3d/exported/"
const MUSIC := "res://assets/audio/music/"


static func total_levels() -> int:
	return 5


static func get_level(i: int) -> LevelResource:
	match i:
		0:
			return _emerald_river()
		1:
			return _red_canyon()
		2:
			return _frozen_passage()
		3:
			return _industrial_frontier()
		_:
			return _neon_delta()


static func _paths(names: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for n in names:
		out.append(EXPORTED + n + ".glb")
	return out


static func _emerald_river() -> LevelResource:
	var l := LevelResource.new()
	l.id = 0
	l.display_name = "EMERALD RIVER"
	l.biome = "jungle"
	l.level_length = 2600.0
	l.fuel_drain = 1.6
	l.objective = "ALCANCE A INSTALAÇÃO DE COMUNICAÇÃO"
	l.music_path = MUSIC + "biome_jungle.ogg"
	l.water_deep = Color(0.01, 0.2, 0.3)
	l.water_shallow = Color(0.08, 0.66, 0.6)
	l.fog_color = Color(0.62, 0.82, 0.86)
	l.fog_density = 0.0022
	l.sun_color = Color(1.0, 0.94, 0.82)
	l.sun_energy = 1.05
	l.sun_angle = 48.0
	l.sky_top = Color(0.1, 0.38, 0.82)
	l.sky_horizon = Color(0.55, 0.78, 0.95)
	l.cloud_cover = 0.5
	l.mote_color = Color(1.0, 0.95, 0.55, 0.75)
	l.mote_fall = 0.2
	l.terrain_paths = _paths(["terrain_jungle_0", "terrain_jungle_1"])
	l.prop_paths = _paths(["palm_tree", "palm_tree", "tree_jungle_b", "tree_jungle_a", "bush", "rock_a"])
	l.obstacle_paths = _paths(["rock_a", "buoy"])
	l.structure_paths = _paths(["bridge_stone", "bridge_wood", "watchtower", "tower_comms", "radar_dish", "fuel_depot"])
	l.enemy_weights = {"interceptor": 5, "bomber": 2, "drone": 3}
	l.boss_scene_path = "res://scenes/bosses/BossCanyonGuardian.tscn"
	return l


static func _red_canyon() -> LevelResource:
	var l := LevelResource.new()
	l.id = 1
	l.display_name = "RED CANYON"
	l.biome = "desert"
	l.level_length = 3000.0
	l.fuel_drain = 1.8
	l.objective = "DESTRUA A BASE INIMIGA NO CÂNION"
	l.music_path = MUSIC + "biome_desert.ogg"
	l.water_deep = Color(0.01, 0.17, 0.32)
	l.water_shallow = Color(0.07, 0.52, 0.62)
	l.fog_color = Color(0.93, 0.68, 0.48)
	l.fog_density = 0.0028
	l.sun_color = Color(1.0, 0.82, 0.58)
	l.sun_energy = 1.2
	l.sun_angle = 42.0
	l.sky_top = Color(0.11, 0.3, 0.66)
	l.sky_horizon = Color(0.96, 0.74, 0.52)
	l.cloud_color = Color(1.0, 0.9, 0.8)
	l.cloud_cover = 0.3
	l.mote_color = Color(0.95, 0.7, 0.4, 0.5)
	l.mote_fall = 0.1
	l.terrain_paths = _paths(["terrain_desert_0", "terrain_desert_1"])
	l.prop_paths = _paths(["cactus", "desert_shrub", "rock_b", "palm_tree", "desert_shrub", "bush"])
	l.obstacle_paths = _paths(["rock_b", "buoy"])
	l.structure_paths = _paths(["bridge_stone", "bridge_metal", "watchtower", "tower_comms", "fuel_depot", "radar_dish"])
	l.enemy_weights = {"interceptor": 6, "bomber": 3, "drone": 2}
	l.enemy_hp_mult = 1.1
	l.boss_scene_path = "res://scenes/bosses/BossCanyonGuardian.tscn"
	return l


static func _frozen_passage() -> LevelResource:
	var l := LevelResource.new()
	l.id = 2
	l.display_name = "FROZEN PASSAGE"
	l.biome = "ice"
	l.level_length = 3200.0
	l.fuel_drain = 2.0
	l.objective = "DESATIVE A ESTAÇÃO DE CONTROLE"
	l.music_path = MUSIC + "biome_ice.ogg"
	l.water_deep = Color(0.02, 0.16, 0.34)
	l.water_shallow = Color(0.2, 0.6, 0.82)
	l.fog_color = Color(0.64, 0.76, 0.91)
	l.fog_density = 0.0045
	l.sun_color = Color(0.92, 0.94, 1.0)
	l.sun_energy = 0.7
	l.sun_angle = 34.0
	l.sky_top = Color(0.14, 0.34, 0.66)
	l.sky_horizon = Color(0.68, 0.8, 0.93)
	l.cloud_cover = 0.62
	l.mote_color = Color(1.0, 1.0, 1.0, 0.9)
	l.mote_fall = 2.5
	l.terrain_paths = _paths(["terrain_ice_0", "terrain_ice_1"])
	l.prop_paths = _paths(["tree_pine", "tree_pine", "ice_rock", "ice_spike", "rock_a"])
	l.obstacle_paths = _paths(["ice_rock", "buoy"])
	l.structure_paths = _paths(["bridge_metal", "bridge_stone", "radar_dish", "fuel_depot", "tower_comms"])
	l.enemy_weights = {"interceptor": 4, "bomber": 3, "drone": 4}
	l.enemy_hp_mult = 1.2
	l.boss_scene_path = "res://scenes/bosses/BossCanyonGuardian.tscn"
	l.sky_ambient = 0.55
	return l


static func _industrial_frontier() -> LevelResource:
	var l := LevelResource.new()
	l.id = 3
	l.display_name = "INDUSTRIAL FRONTIER"
	l.biome = "industrial"
	l.level_length = 3400.0
	l.fuel_drain = 2.1
	l.objective = "DESTRUA O REATOR CENTRAL"
	l.music_path = MUSIC + "biome_industrial.ogg"
	l.water_deep = Color(0.03, 0.09, 0.11)
	l.water_shallow = Color(0.12, 0.3, 0.3)
	l.fog_color = Color(0.56, 0.5, 0.45)
	l.fog_density = 0.0055
	l.sun_color = Color(1.0, 0.8, 0.62)
	l.sun_energy = 1.1
	l.sun_angle = 26.0
	l.sky_top = Color(0.2, 0.26, 0.36)
	l.sky_horizon = Color(0.78, 0.58, 0.42)
	l.cloud_color = Color(0.55, 0.48, 0.45)
	l.cloud_cover = 0.66
	l.mote_color = Color(1.0, 0.5, 0.15, 0.8)
	l.mote_fall = -0.8
	l.terrain_paths = _paths(["terrain_industrial_0", "terrain_industrial_1"])
	l.prop_paths = _paths(["rock_b", "bush", "radar_dish"])
	l.obstacle_paths = _paths(["rock_b", "buoy"])
	l.structure_paths = _paths(["bridge_metal", "tower_comms", "fuel_depot", "radar_dish"])
	l.enemy_weights = {"interceptor": 4, "bomber": 4, "drone": 4}
	l.enemy_hp_mult = 1.3
	l.boss_scene_path = "res://scenes/bosses/BossLeviathanCore.tscn"
	return l


static func _neon_delta() -> LevelResource:
	var l := LevelResource.new()
	l.id = 4
	l.display_name = "NEON DELTA"
	l.biome = "neon"
	l.level_length = 3600.0
	l.fuel_drain = 2.2
	l.objective = "DESTRUA A CENTRAL DE COMANDO"
	l.music_path = MUSIC + "biome_neon.ogg"
	l.water_deep = Color(0.01, 0.03, 0.14)
	l.water_shallow = Color(0.02, 0.55, 0.85)
	l.fog_color = Color(0.2, 0.08, 0.34)
	l.fog_density = 0.004
	l.sun_color = Color(0.62, 0.55, 1.0)
	l.sun_energy = 1.5
	l.sun_angle = 38.0
	l.sky_top = Color(0.008, 0.012, 0.055)
	l.sky_horizon = Color(0.26, 0.08, 0.4)
	l.cloud_color = Color(0.2, 0.1, 0.32)
	l.cloud_cover = 0.35
	l.stars = 1.0
	l.mote_color = Color(0.4, 0.85, 1.0, 0.8)
	l.mote_fall = -0.3
	l.terrain_paths = _paths(["terrain_neon_0", "terrain_neon_1"])
	l.prop_paths = _paths(["crystal_neon", "crystal_neon", "rock_b", "neon_sign"])
	l.obstacle_paths = _paths(["rock_b", "buoy"])
	l.structure_paths = _paths(["bridge_metal", "neon_sign", "tower_comms", "fuel_depot"])
	l.enemy_weights = {"interceptor": 5, "bomber": 3, "drone": 5}
	l.enemy_hp_mult = 1.4
	l.boss_scene_path = "res://scenes/bosses/BossLeviathanCore.tscn"
	l.sky_ambient = 0.1
	l.ambient_color = Color(0.5, 0.4, 0.95)
	l.water_glow = 0.6
	return l
