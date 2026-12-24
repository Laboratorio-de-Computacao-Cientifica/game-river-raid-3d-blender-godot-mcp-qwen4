class_name LevelResource
extends Resource
## Data-driven biome/mission definition. One instance per mission.

@export var id: int
@export var display_name: String
@export var biome: String
@export var level_length: float = 3000.0
@export var fuel_drain: float = 1.8
@export var objective: String
@export var music_path: String

@export var water_deep: Color = Color(0.03, 0.22, 0.28)
@export var water_shallow: Color = Color(0.16, 0.72, 0.78)
@export var fog_color: Color = Color(0.55, 0.75, 0.8)
@export var fog_density: float = 0.0045
@export var sun_color: Color = Color(1.0, 0.95, 0.85)
@export var sun_energy: float = 1.15
@export var sun_angle: float = 52.0

## How much of the ambient light comes from the sky (dark night skies need less).
@export var sky_ambient: float = 0.75
@export var ambient_color: Color = Color(0.6, 0.65, 0.75)
@export var water_glow: float = 0.05
@export var sky_top: Color = Color(0.13, 0.38, 0.8)
@export var sky_horizon: Color = Color(0.68, 0.84, 0.95)
@export var cloud_color: Color = Color(1.0, 0.98, 0.95)
@export var cloud_cover: float = 0.45
@export var stars: float = 0.0
## Ambient drifting particles (snow, pollen, dust, embers).
@export var mote_color: Color = Color(1.0, 0.95, 0.6, 0.7)
@export var mote_fall: float = 0.4

@export var terrain_paths: PackedStringArray
@export var prop_paths: PackedStringArray
@export var obstacle_paths: PackedStringArray
@export var structure_paths: PackedStringArray
@export var enemy_weights: Dictionary = {"interceptor": 5, "bomber": 2, "drone": 3}
@export var enemy_hp_mult: float = 1.0
@export var boss_scene_path: String