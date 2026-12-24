extends Node
## Boot entry: hands control to the main menu.
## Deferred: the scene tree is busy adding children while _ready() runs.

func _ready() -> void:
	get_tree().change_scene_to_file.call_deferred("res://scenes/menus/MainMenu.tscn")