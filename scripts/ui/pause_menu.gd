extends Control
## Pause overlay: resume / restart / settings / main menu.
## Runs while the tree is paused (PROCESS_MODE_ALWAYS).

var _settings: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(360, 0)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var title := Label.new()
	title.text = "PAUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	box.add_child(title)

	for entry in [
		["Continuar", _resume],
		["Reiniciar Missão", _restart],
		["Configurações", _open_settings],
		["Menu Principal", _menu],
	]:
		var b := Button.new()
		b.text = entry[0]
		b.pressed.connect(entry[1])
		box.add_child(b)


func _resume() -> void:
	AudioManager.play_sfx("ui_confirm")
	GameManager.resume_game()


func _restart() -> void:
	AudioManager.play_sfx("ui_confirm")
	GameManager.restart_mission()


func _open_settings() -> void:
	AudioManager.play_sfx("ui_click")
	if _settings == null:
		_settings = load("res://scenes/menus/SettingsMenu.tscn").instantiate()
		add_child(_settings)
	_settings.visible = true


func _menu() -> void:
	AudioManager.play_sfx("ui_confirm")
	GameManager.return_to_menu()