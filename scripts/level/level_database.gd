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


static func _emerald_river() -> LevelResource:
	var l := LevelResource.new()
	l.id = 0
	l.display_name = "EMERALD RIVER"
	l.biome = "jungle"
	l.level_length = 2600.0
	l.fuel_drain = 1.6
	l.objective = "ALCANCE A INSTALAÇÃO DE COMUNICAÇÃO"
	l.music_path = MUSIC + "biome_jungle.wav"
	l.water_deep = Color(0.02, 0.25, 0.27)
	l.water_shallow = Color(0.15, 0.78, 0.72)
	l.fog_color = Color(0.55, 0.8, 0.72)
	l.sun_color = Color(1.0, 0.96, 0.85)
	l.sun_angle = 55.0
	l.terrain_path = EXPORTED + "terrain_jungle.glb"
	l.prop_paths = [
		EXPORTED + "tree_jungle_a.glb", EXPORTED + "tree_jungle_b.glb",
		EXPORTED + "palm_tree.glb", EXPORTED + "rock_a.glb",
	]
	l.obstacle_paths = [EXPORTED + "rock_a.glb", EXPORTED + "buoy.glb"]
	l.structure_paths = [
		EXPORTED + "bridge_wood.glb", EXPORTED + "tower_comms.glb",
		EXPORTED + "radar_dish.glb", EXPORTED + "fuel_depot.glb",
	]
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
	l.music_path = MUSIC + "biome_desert.wav"
	l.water_deep = Color(0.02, 0.2, 0.3)
	l.water_shallow = Color(0.12, 0.55, 0.75)
	l.fog_color = Color(0.85, 0.6, 0.4)
	l.fog_density = 0.0035
	l.sun_color = Color(1.0, 0.85, 0.6)
	l.sun_energy = 1.3
	l.sun_angle = 65.0
	l.terrain_path = EXPORTED + "terrain_desert.glb"
	l.prop_paths = [
		EXPORTED + "desert_shrub.glb", EXPORTED + "rock_b.glb",
		EXPORTED + "mesa_rock.glb", EXPORTED + "rock_a.glb",
	]
	l.obstacle_paths = [EXPORTED + "rock_b.glb", EXPORTED + "buoy.glb"]
	l.structure_paths = [
		EXPORTED + "bridge_metal.glb", EXPORTED + "tower_comms.glb",
		EXPORTED + "fuel_depot.glb", EXPORTED + "radar_dish.glb",
	]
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
	l.music_path = MUSIC + "biome_ice.wav"
	l.water_deep = Color(0.05, 0.25, 0.4)
	l.water_shallow = Color(0.4, 0.75, 0.95)
	l.fog_color = Color(0.75, 0.85, 0.95)
	l.fog_density = 0.008
	l.sun_color = Color(0.85, 0.92, 1.0)
	l.sun_energy = 0.95
	l.sun_angle = 40.0
	l.terrain_path = EXPORTED + "terrain_ice.glb"
	l.prop_paths = [
		EXPORTED + "tree_pine.glb", EXPORTED + "ice_rock.glb",
		EXPORTED + "ice_spike.glb", EXPORTED + "rock_a.glb",
	]
	l.obstacle_paths = [EXPORTED + "ice_rock.glb", EXPORTED + "buoy.glb"]
	l.structure_paths = [
		EXPORTED + "bridge_metal.glb", EXPORTED + "radar_dish.glb",
		EXPORTED + "fuel_depot.glb", EXPORTED + "tower_comms.glb",
	]
	l.enemy_weights = {"interceptor": 4, "bomber": 3, "drone": 4}
	l.enemy_hp_mult = 1.2
	l.boss_scene_path = "res://scenes/bosses/BossCanyonGuardian.tscn"
	return l


static func _industrial_frontier() -> LevelResource:
	var l := LevelResource.new()
	l.id = 3
	l.display_name = "INDUSTRIAL FRONTIER"
	l.biome = "industrial"
	l.level_length = 3400.0
	l.fuel_drain = 2.1
	l.objective = "DESTRUA O REATOR CENTRAL"
	l.music_path = MUSIC + "biome_industrial.wav"
	l.water_deep = Color(0.08, 0.15, 0.18)
	l.water_shallow = Color(0.2, 0.45, 0.5)
	l.fog_color = Color(0.4, 0.42, 0.45)
	l.fog_density = 0.007
	l.sun_color = Color(0.9, 0.9, 0.95)
	l.sun_energy = 0.9
	l.sun_angle = 35.0
	l.terrain_path = EXPORTED + "terrain_industrial.glb"
	l.prop_paths = [
		EXPORTED + "factory_block.glb", EXPORTED + "tower_comms.glb",
		EXPORTED + "rock_a.glb", EXPORTED + "radar_dish.glb",
	]
	l.obstacle_paths = [EXPORTED + "rock_a.glb", EXPORTED + "buoy.glb"]
	l.structure_paths = [
		EXPORTED + "bridge_metal.glb", EXPORTED + "factory_block.glb",
		EXPORTED + "fuel_depot.glb", EXPORTED + "tower_comms.glb",
	]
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
	l.music_path = MUSIC + "biome_neon.wav"
	l.water_deep = Color(0.05, 0.05, 0.2)
	l.water_shallow = Color(0.2, 0.4, 0.9)
	l.fog_color = Color(0.1, 0.05, 0.2)
	l.fog_density = 0.006
	l.sun_color = Color(0.7, 0.5, 1.0)
	l.sun_energy = 0.8
	l.sun_angle = 30.0
	l.terrain_path = EXPORTED + "terrain_neon.glb"
	l.prop_paths = [
		EXPORTED + "crystal_neon.glb", EXPORTED + "neon_sign.glb",
		EXPORTED + "rock_a.glb", EXPORTED + "crystal_neon.glb",
	]
	l.obstacle_paths = [EXPORTED + "rock_a.glb", EXPORTED + "buoy.glb"]
	l.structure_paths = [
		EXPORTED + "neon_sign.glb", EXPORTED + "tower_comms.glb",
		EXPORTED + "fuel_depot.glb", EXPORTED + "bridge_metal.glb",
	]
	l.enemy_weights = {"interceptor": 5, "bomber": 3, "drone": 5}
	l.enemy_hp_mult = 1.4
	l.boss_scene_path = "res://scenes/bosses/BossLeviathanCore.tscn"
	return l