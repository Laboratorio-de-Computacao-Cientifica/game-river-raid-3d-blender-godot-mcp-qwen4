extends Node3D
class_name Game
## Mission runtime: player, streamed level, HUD, camera and pause overlay.

const PlayerScene := preload("res://scenes/player/RaptorX.tscn")
const HudScene := preload("res://scenes/ui/Hud.tscn")
const PauseScene := preload("res://scenes/ui/PauseMenu.tscn")
const CameraRigScript := preload("res://scripts/gameplay/camera_rig.gd")

var player: PlayerController
var level_manager: LevelManager
var hud: CanvasLayer
var pause_menu: Control


func _ready() -> void:
	Engine.time_scale = 1.0
	var level := LevelDatabase.get_level(GameManager.current_level)

	level_manager = LevelManager.new()
	add_child(level_manager)

	player = PlayerScene.instantiate()
	player.level = level
	player.global_position = Vector3(0, 6, 0)
	add_child(player)
	level_manager.setup(level, player)

	var rig := Node3D.new()
	rig.set_script(CameraRigScript)
	rig.global_position = Vector3(0, 11.5, 11.0)
	add_child(rig)
	rig.target = player

	hud = HudScene.instantiate()
	add_child(hud)

	pause_menu = PauseScene.instantiate()
	add_child(pause_menu)
	pause_menu.visible = false
	GameManager.state_changed.connect(_on_state_changed)


func _on_state_changed(s: int) -> void:
	if pause_menu != null:
		pause_menu.visible = s == GameManager.State.PAUSED