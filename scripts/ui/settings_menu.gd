extends Control
## Settings overlay: volumes, quality, sensitivity and key rebinding.
## Usable from the main menu and from pause (runs while paused).

const ACTIONS := {
	"move_left": "Mover à esquerda",
	"move_right": "Mover à direita",
	"move_forward": "Acelerar",
	"move_back": "Frear",
	"fire": "Canhão",
	"special": "Míssil",
	"pause": "Pausa",
}
const QUALITIES := ["low", "medium", "high", "ultra"]
const QUALITY_NAMES := ["Baixa", "Média", "Alta", "Ultra"]

var _capturing := ""
var _bind_buttons: Dictionary = {}
var _previous_focus: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UiKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_previous_focus = get_viewport().gui_get_focus_owner()
	UiKit.dim(self, Color(0.01, 0.03, 0.07, 0.8))

	var box := UiKit.centered_panel(self, UiKit.CYAN, 760)
	box.add_child(UiKit.title("CONFIGURAÇÕES", 34))

	var options := _grid(box, 2)
	for row in [["Volume geral", "master"], ["Música", "music"], ["Efeitos", "sfx"]]:
		_row_label(options, row[0])
		_slider(options, 0.0, 1.0, SaveManager.get_volume(row[1]),
			func(v): SaveManager.set_volume(row[1], v))
	_row_label(options, "Sensibilidade do controle")
	_slider(options, 0.25, 3.0, SaveManager.get_sensitivity(),
		func(v): SaveManager.set_sensitivity(v))
	_row_label(options, "Qualidade gráfica")
	var quality := OptionButton.new()
	for name in QUALITY_NAMES:
		quality.add_item(name)
	quality.select(maxi(0, QUALITIES.find(SaveManager.get_quality())))
	quality.item_selected.connect(func(i): SaveManager.set_quality(QUALITIES[i]))
	quality.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	quality.custom_minimum_size = Vector2(200, 36)
	options.add_child(quality)

	box.add_child(HSeparator.new())
	box.add_child(UiKit.label("Controles (clique para remapear)", 16, UiKit.CYAN, 0))
	var binds := _grid(box, 4)
	for action in ACTIONS:
		_row_label(binds, ACTIONS[action])
		var b := Button.new()
		b.custom_minimum_size = Vector2(190, 36)
		b.pressed.connect(_start_capture.bind(action))
		binds.add_child(b)
		_bind_buttons[action] = b
	_refresh_bindings()

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 16)
	box.add_child(footer)
	footer.add_child(UiKit.button("RESTAURAR CONTROLES", func():
		SaveManager.reset_bindings()
		GameManager.refresh_bindings()
		_refresh_bindings()))
	var close := UiKit.button("FECHAR", _close)
	footer.add_child(close)
	close.grab_focus.call_deferred()


func _grid(parent: Control, columns: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 8)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(g)
	return g


func _row_label(parent: Control, text: String) -> void:
	parent.add_child(UiKit.label(text, 16, UiKit.TEXT, 0))


func _slider(parent: Control, low: float, high: float, value: float, changed: Callable) -> void:
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(320, 24)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(changed)
	parent.add_child(s)


func _key_names(action: String) -> String:
	var names := PackedStringArray()
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			names.append(OS.get_keycode_string(event.physical_keycode))
	return " / ".join(names)


func _start_capture(action: String) -> void:
	_refresh_bindings()
	_capturing = action
	_bind_buttons[action].text = "pressione a tecla..."


# _input (not _unhandled_input) so the focused button does not swallow Space or Enter.
func _input(event: InputEvent) -> void:
	if _capturing == "":
		return
	if event is InputEventKey and event.pressed:
		GameManager.rebind(_capturing, event.physical_keycode)
		_capturing = ""
		_refresh_bindings()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		_capturing = ""
		_refresh_bindings()


func _refresh_bindings() -> void:
	for action in _bind_buttons:
		_bind_buttons[action].text = _key_names(action)


func _close() -> void:
	if is_instance_valid(_previous_focus):
		_previous_focus.grab_focus.call_deferred()
	queue_free()
