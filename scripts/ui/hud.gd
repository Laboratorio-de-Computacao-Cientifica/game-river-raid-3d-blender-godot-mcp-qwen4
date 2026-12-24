extends CanvasLayer
## In-flight HUD: score, lives, fuel/hull/energy bars, mission progress,
## objective, boss health and damage feedback. Built in code for reuse.

var _score_l: Label
var _lives_l: Label
var _fuel_fg: ColorRect
var _health_fg: ColorRect
var _energy_fg: ColorRect
var _prog_fg: ColorRect
var _obj_l: Label
var _boss_fg: ColorRect
var _boss_box: Control
var _vignette: ColorRect
var _lowfuel_l: Label
var _lowfuel_t := 0.0


func _ready() -> void:
	_build()
	EventBus.score_changed.connect(_on_score)
	EventBus.lives_changed.connect(_on_lives)
	EventBus.fuel_changed.connect(_on_fuel)
	EventBus.health_changed.connect(_on_health)
	EventBus.energy_changed.connect(_on_energy)
	EventBus.progress_changed.connect(_on_progress)
	EventBus.objective_changed.connect(_on_objective)
	EventBus.boss_state.connect(_on_boss)
	EventBus.player_damaged.connect(_on_damaged)
	_on_score(GameManager.score)
	_on_lives(GameManager.lives)


func _label(size: int, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_score_l = _label(30)
	_score_l.position = Vector2(24, 16)
	root.add_child(_score_l)
	_lives_l = _label(22, Color(1.0, 0.75, 0.2))
	_lives_l.position = Vector2(24, 56)
	root.add_child(_lives_l)

	_obj_l = _label(20, Color(0.7, 0.95, 1.0))
	_obj_l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_obj_l.position += Vector2(0, 12)
	_obj_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_obj_l.custom_minimum_size = Vector2(700, 0)
	root.add_child(_obj_l)

	_boss_box = Control.new()
	_boss_box.visible = false
	_boss_box.position = Vector2(340, 64)
	root.add_child(_boss_box)
	var boss_bg := ColorRect.new()
	boss_bg.color = Color(0, 0, 0, 0.55)
	boss_bg.size = Vector2(600, 18)
	_boss_box.add_child(boss_bg)
	_boss_fg = ColorRect.new()
	_boss_fg.color = Color(1.0, 0.25, 0.35)
	_boss_fg.size = Vector2(600, 18)
	_boss_box.add_child(_boss_fg)
	var boss_lbl := _label(14, Color(1, 0.6, 0.65))
	boss_lbl.text = "AMEAÇA CRÍTICA"
	boss_lbl.position = Vector2(0, -18)
	_boss_box.add_child(boss_lbl)

	var bars := [
		["COMBUSTÍVEL", Color(0.3, 0.9, 0.4)],
		["INTEGRIDADE", Color(0.9, 0.5, 0.2)],
		["ENERGIA", Color(0.3, 0.8, 1.0)],
	]
	var y := 16.0
	for b in bars:
		var name_l := _label(13, Color(0.8, 0.9, 1.0))
		name_l.text = b[0]
		name_l.position = Vector2(1030, y)
		root.add_child(name_l)
		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.55)
		bg.position = Vector2(1030, y + 16)
		bg.size = Vector2(220, 14)
		root.add_child(bg)
		var fg := ColorRect.new()
		fg.color = b[1]
		fg.position = bg.position
		fg.size = Vector2(220, 14)
		root.add_child(fg)
		match b[0]:
			"COMBUSTÍVEL":
				_fuel_fg = fg
			"INTEGRIDADE":
				_health_fg = fg
			_:
				_energy_fg = fg
		y += 44

	var prog_bg := ColorRect.new()
	prog_bg.color = Color(0, 0, 0, 0.55)
	prog_bg.position = Vector2(440, 690)
	prog_bg.size = Vector2(400, 10)
	root.add_child(prog_bg)
	_prog_fg = ColorRect.new()
	_prog_fg.color = Color(0.3, 0.85, 1.0)
	_prog_fg.position = prog_bg.position
	_prog_fg.size = Vector2(0, 10)
	root.add_child(_prog_fg)

	_lowfuel_l = _label(26, Color(1, 0.3, 0.2))
	_lowfuel_l.text = "COMBUSTÍVEL BAIXO"
	_lowfuel_l.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_lowfuel_l.position += Vector2(-160, 120)
	_lowfuel_l.visible = false
	root.add_child(_lowfuel_l)

	_vignette = ColorRect.new()
	_vignette.color = Color(1, 0, 0, 0)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(_vignette)


func _on_score(v: int) -> void:
	_score_l.text = "SCORE %07d" % v


func _on_lives(v: int) -> void:
	_lives_l.text = "VIDAS  " + "▲ ".repeat(clampi(v, 0, 9))


func _on_fuel(v: float) -> void:
	_fuel_fg.size.x = 220.0 * clampf(v / 100.0, 0, 1)
	_fuel_fg.color = Color(0.3, 0.9, 0.4) if v > 50 else (Color(0.95, 0.8, 0.2) if v > 25 else Color(0.95, 0.25, 0.15))
	_lowfuel_l.visible = v <= 25.0 and v > 0.0


func _on_health(v: float) -> void:
	_health_fg.size.x = 220.0 * clampf(v / 100.0, 0, 1)


func _on_energy(v: float) -> void:
	_energy_fg.size.x = 220.0 * clampf(v / 100.0, 0, 1)


func _on_progress(t: float) -> void:
	_prog_fg.size.x = 400.0 * t


func _on_objective(text: String) -> void:
	_obj_l.text = "OBJETIVO: " + text


func _on_boss(active: bool, hp: float) -> void:
	_boss_box.visible = active
	_boss_fg.size.x = 600.0 * clampf(hp, 0, 1)


func _on_damaged(_amount: float) -> void:
	var tw := create_tween()
	_vignette.color = Color(1, 0.1, 0.1, 0.4)
	tw.tween_property(_vignette, "color:a", 0.0, 0.5)


func _process(delta: float) -> void:
	if _lowfuel_l.visible:
		_lowfuel_t += delta
		_lowfuel_l.modulate.a = 0.4 + 0.6 * absf(sin(_lowfuel_t * 5.0))