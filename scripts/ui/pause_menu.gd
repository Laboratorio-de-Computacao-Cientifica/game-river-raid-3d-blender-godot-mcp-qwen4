extends Control
## Pause overlay: resume / restart / settings / main menu.
## Runs while the tree is paused (PROCESS_MODE_ALWAYS).

var _resume_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UiKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UiKit.dim(self, Color(0.01, 0.03, 0.07, 0.6))

	var box := UiKit.centered_panel(self, UiKit.CYAN, 380)
	box.add_child(UiKit.title("PAUSA", 40))
	for entry in [
		["CONTINUAR", GameManager.resume_game],
		["REINICIAR MISSÃO", GameManager.restart_mission],
		["CONFIGURAÇÕES", _open_settings],
		["MENU PRINCIPAL", GameManager.return_to_menu],
	]:
		box.add_child(UiKit.button(entry[0], entry[1]))
		if _resume_button == null:
			_resume_button = box.get_child(-1)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			_resume_button.grab_focus.call_deferred())


func _open_settings() -> void:
	add_child(load("res://scenes/menus/SettingsMenu.tscn").instantiate())
