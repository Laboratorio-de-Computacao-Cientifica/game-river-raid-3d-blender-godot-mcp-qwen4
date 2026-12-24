extends Control
## Settings overlay: volumes, quality, sensitivity and key rebinding.
## Usable from the main menu and from pause (runs while paused).

const ACTIONS := ["move_left", "move_right", "move_forward", "move_back", "fire", "special", "pause"]

var _capturing := ""
var _bind_buttons: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(560, 0)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var title := Label.new()
	title.text = "CONFIGURAÇÕES"
	title.add_theme_font_size_override("font_size", 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	box.add_child(_slider_row("Volume geral", "master", SaveManager.get_volume("master")))
	box.add_child(_slider_row("Música", "music", SaveManager.get_volume("music")))
	box.add_child(_slider_row("Efeitos", "sfx", SaveManager.get_volume("sfx")))

	var sens := HBoxContainer.new()
	sens.add_child(_row_label("Sensibilidade"))
	var s := HSlider.new()
	s.min_value = 0.25
	s.max_value = 3.0
	s.value = SaveManager.get_sensitivity()
	s.custom_minimum_size = Vector2(240, 0)
	s.value_changed.connect(func(v): SaveManager.set_sensitivity(v))
	sens.add_child(s)
	box.add_child(sens)

	var qual := HBoxContainer.new()
	qual.add_child(_row_label("Qualidade"))
	var q := OptionButton.new()
	for name in ["low", "medium", "high", "ultra"]:
		q.add_item(name)
	q.select(maxi(0, ["low", "medium", "high", "ultra"].find(SaveManager.get_quality())))
	q.item_selected.connect(func(i): SaveManager.set_quality(["low", "medium", "high", "ultra"][i]))
	qual.add_child(q)
	box.add_child(qual)

	var bind_title := Label.new()
	bind_title.text = "Controles (clique para remapear)"
	box.add_child(bind_title)
	for action in ACTIONS:
		var row := HBoxContainer.new()
		row.add_child(_row_label(action))
		var b := Button.new()
		b.text = _key_name(SaveManager.get_binding(action))
		b.custom_minimum_size = Vector2(200, 0)
		b.pressed.connect(_start_capture.bind(action, b))
		row.add_child(b)
		_bind_buttons[action] = b
		box.add_child(row)

	var reset := Button.new()
	reset.text = "Restaurar controles padrão"
	reset.pressed.connect(func():
		SaveManager.reset_bindings()
		GameManager.refresh_bindings()
		_refresh_bindings())
	box.add_child(reset)

	var close := Button.new()
	close.text = "Fechar"
	close.pressed.connect(_close)
	box.add_child(close)


func _row_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(180, 0)
	return l


func _slider_row(label: String, bus: String, value: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_child(_row_label(label))
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(240, 0)
	s.value_changed.connect(func(v): SaveManager.set_volume(bus, v))
	row.add_child(s)
	return row


func _key_name(keycode: int) -> String:
	if keycode < 0:
		return "padrão"
	return OS.get_keycode_string(keycode)


func _start_capture(action: String, b: Button) -> void:
	_capturing = action
	b.text = "pressione tecla..."


func _unhandled_input(event: InputEvent) -> void:
	if _capturing == "" or not visible:
		return
	if event is InputEventKey and event.pressed:
		GameManager.rebind(_capturing, event.physical_keycode)
		_bind_buttons[_capturing].text = _key_name(event.physical_keycode)
		_capturing = ""
	elif event is InputEventMouseButton and event.pressed:
		_capturing = ""
		_refresh_bindings()


func _refresh_bindings() -> void:
	for action in _bind_buttons:
		_bind_buttons[action].text = _key_name(SaveManager.get_binding(action))


func _close() -> void:
	AudioManager.play_sfx("ui_click")
	visible = false