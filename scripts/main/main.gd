extends Node
## Boot entry: hands control to the main menu.

func _ready() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/MainMenu.tscn")