extends CanvasLayer
## In-flight HUD: score, lives, fuel/hull/energy bars, mission progress,
## objective, boss health and damage feedback. Built in code for reuse.

var _score_l: Label
var _lives_row: Control
var _lives := 0
var _bars: Dictionary = {}  # name -> {"bar": ProgressBar, "fill": StyleBoxFlat, "value": Label}
var _progress: Control
var _progress_t := 0.0
var _obj_l: Label
var _boss_bar: ProgressBar
var _boss_box: Control
var _vignette: TextureRect
var _lowfuel_l: Label
var _lowfuel_t := 0.0


func _ready() -> void:
	_build()
	EventBus.score_changed.connect(_on_score)
	EventBus.lives_changed.connect(_on_lives)
	EventBus.fuel_changed.connect(_on_fuel)
	EventBus.health_changed.connect(func(v): _set_bar("health", v))
	EventBus.energy_changed.connect(func(v): _set_bar("energy", v))
	EventBus.progress_changed.connect(_on_progress)
	EventBus.objective_changed.connect(_on_objective)
	EventBus.boss_state.connect(_on_boss)
	EventBus.player_damaged.connect(_on_damaged)
	_on_score(GameManager.score)
	_on_lives(GameManager.lives)


func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiKit.theme()
	add_child(root)

	_vignette = TextureRect.new()
	_vignette.texture = _vignette_texture()
	_vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vignette.modulate.a = 0.0
	root.add_child(_vignette)

	_build_score(root)
	_build_status(root)
	_build_top_center(root)
	_build_progress(root)

	_lowfuel_l = UiKit.title("COMBUSTÍVEL BAIXO", 30, UiKit.RED)
	_lowfuel_l.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
	_lowfuel_l.offset_top = 110.0
	_lowfuel_l.visible = false
	root.add_child(_lowfuel_l)


func _hud_panel(parent: Control, preset: int, at: Vector2) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",
		UiKit.box(Color(0.02, 0.07, 0.13, 0.6), Color(UiKit.CYAN, 0.4), 12, 2, 12))
	panel.set_anchors_preset(preset)
	panel.position = at
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(panel)
	if preset == Control.PRESET_TOP_RIGHT:
		panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		panel.offset_right = -18.0
		panel.offset_top = 16.0
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	panel.add_child(column)
	return column


func _build_score(root: Control) -> void:
	var box := _hud_panel(root, Control.PRESET_TOP_LEFT, Vector2(18, 16))
	box.add_child(UiKit.label("PONTOS", 13, UiKit.CYAN, 0))
	_score_l = UiKit.label("", 34, Color.WHITE, 6, true)
	_score_l.custom_minimum_size = Vector2(200, 0)
	box.add_child(_score_l)
	_lives_row = Control.new()
	_lives_row.custom_minimum_size = Vector2(200, 28)
	_lives_row.draw.connect(_draw_lives)
	box.add_child(_lives_row)


func _draw_lives() -> void:
	# One small top-down jet per remaining life.
	var jet := PackedVector2Array([Vector2(0, -12), Vector2(2.5, -4), Vector2(12, 3), Vector2(12, 6),
		Vector2(2.5, 3), Vector2(2, 7), Vector2(6, 11), Vector2(0, 9.5), Vector2(-6, 11), Vector2(-2, 7),
		Vector2(-2.5, 3), Vector2(-12, 6), Vector2(-12, 3), Vector2(-2.5, -4)])
	for i in clampi(_lives, 0, 7):
		var points := Transform2D(0.0, Vector2(15 + i * 32, 13)) * jet
		_lives_row.draw_colored_polygon(points, UiKit.ORANGE)
		points.append(points[0])
		_lives_row.draw_polyline(points, Color(1, 1, 1, 0.85), 1.0, true)


func _build_status(root: Control) -> void:
	var box := _hud_panel(root, Control.PRESET_TOP_RIGHT, Vector2.ZERO)
	for entry in [["fuel", "COMBUSTÍVEL", UiKit.GREEN], ["health", "INTEGRIDADE", UiKit.ORANGE],
			["energy", "ENERGIA", UiKit.CYAN]]:
		var head := HBoxContainer.new()
		box.add_child(head)
		var name_l := UiKit.label(entry[1], 13, Color(0.82, 0.9, 1.0), 0)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(name_l)
		var value_l := UiKit.label("100", 13, Color.WHITE, 0)
		head.add_child(value_l)
		var fill := UiKit.box(entry[2], Color(1, 1, 1, 0.35), 5, 1, 0)
		var bar := _bar(fill, Vector2(230, 13))
		box.add_child(bar)
		_bars[entry[0]] = {"bar": bar, "fill": fill, "value": value_l}


func _bar(fill: StyleBoxFlat, size: Vector2) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = size
	bar.value = 100.0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", UiKit.box(Color(0, 0, 0, 0.55), Color(1, 1, 1, 0.1), 5, 1, 0))
	bar.add_theme_stylebox_override("fill", fill)
	return bar


func _build_top_center(root: Control) -> void:
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.offset_top = 14.0
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 10)
	root.add_child(column)

	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel",
		UiKit.box(Color(0.02, 0.07, 0.13, 0.55), Color(UiKit.CYAN, 0.3), 16, 1, 6))
	pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(pill)
	_obj_l = UiKit.label("", 16, Color(0.82, 0.96, 1.0), 4)
	pill.add_child(_obj_l)

	_boss_box = VBoxContainer.new()
	_boss_box.visible = false
	_boss_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_boss_box)
	var boss_l := UiKit.title("AMEAÇA CRÍTICA", 18, UiKit.RED)
	_boss_box.add_child(boss_l)
	_boss_bar = _bar(UiKit.box(UiKit.RED, Color(1, 0.8, 0.8, 0.6), 5, 1, 0), Vector2(520, 14))
	_boss_box.add_child(_boss_bar)


func _build_progress(root: Control) -> void:
	_progress = Control.new()
	_progress.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_progress.offset_left = -220.0
	_progress.offset_right = 220.0
	_progress.offset_top = -44.0
	_progress.offset_bottom = -12.0
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress.draw.connect(_draw_progress)
	root.add_child(_progress)


## Mission track: a jet marker flying towards the boss diamond.
func _draw_progress() -> void:
	var w := _progress.size.x - 24.0
	var y := 20.0
	_progress.draw_line(Vector2(0, y), Vector2(w, y), Color(0, 0, 0, 0.55), 8.0)
	_progress.draw_line(Vector2(0, y), Vector2(w * _progress_t, y), UiKit.CYAN, 4.0)
	var goal := Vector2(w + 12.0, y)
	var diamond := PackedVector2Array([goal + Vector2(0, -9), goal + Vector2(9, 0), goal + Vector2(0, 9),
		goal + Vector2(-9, 0)])
	_progress.draw_colored_polygon(diamond, UiKit.RED)
	var at := Vector2(w * _progress_t, y)
	var marker := PackedVector2Array([at + Vector2(12, 0), at + Vector2(-8, -10), at + Vector2(-3, 0),
		at + Vector2(-8, 10)])
	_progress.draw_colored_polygon(marker, UiKit.ORANGE)
	marker.append(marker[0])
	_progress.draw_polyline(marker, Color.WHITE, 1.5, true)


## Red glow that only tints the screen edges.
func _vignette_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.55, 1.0])
	gradient.colors = PackedColorArray([Color(1, 0.05, 0.05, 0.0), Color(1, 0.05, 0.05, 0.85)])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.05, 0.95)
	return tex


func _set_bar(key: String, v: float) -> void:
	_bars[key].bar.value = v
	_bars[key].value.text = "%d" % ceili(v)


func _on_score(v: int) -> void:
	_score_l.text = "%07d" % v


func _on_lives(v: int) -> void:
	_lives = v
	_lives_row.queue_redraw()


func _on_fuel(v: float) -> void:
	_set_bar("fuel", v)
	_bars["fuel"].fill.bg_color = UiKit.GREEN if v > 50 else (UiKit.GOLD if v > 25 else UiKit.RED)
	_lowfuel_l.visible = v <= 25.0 and v > 0.0


func _on_progress(t: float) -> void:
	_progress_t = t
	_progress.queue_redraw()


func _on_objective(text: String) -> void:
	_obj_l.text = "OBJETIVO: " + text


func _on_boss(active: bool, hp: float) -> void:
	_boss_box.visible = active
	_boss_bar.value = 100.0 * clampf(hp, 0, 1)


func _on_damaged(_amount: float) -> void:
	_vignette.modulate.a = 1.0
	create_tween().tween_property(_vignette, "modulate:a", 0.0, 0.6)


func _process(delta: float) -> void:
	if _lowfuel_l.visible:
		_lowfuel_t += delta
		var pulse := 0.4 + 0.6 * absf(sin(_lowfuel_t * 5.0))
		_lowfuel_l.modulate.a = pulse
		_bars["fuel"].bar.modulate.a = pulse
	else:
		_bars["fuel"].bar.modulate.a = 1.0
