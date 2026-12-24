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

@export var terrain_path: String
@export var prop_paths: PackedStringArray
@export var obstacle_paths: PackedStringArray
@export var structure_paths: PackedStringArray
@export var enemy_weights: Dictionary = {"interceptor": 5, "bomber": 2, "drone": 3}
@export var enemy_hp_mult: float = 1.0
@export var boss_scene_path: String