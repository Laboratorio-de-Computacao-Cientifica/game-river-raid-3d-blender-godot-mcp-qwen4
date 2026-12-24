class_name UiKit
extends RefCounted
## Shared arcade look for the menus and the HUD: theme, labels, buttons and layout.

const ORANGE := Color(1.0, 0.56, 0.14)
const CYAN := Color(0.35, 0.88, 1.0)
const GOLD := Color(1.0, 0.8, 0.25)
const RED := Color(1.0, 0.3, 0.28)
const GREEN := Color(0.35, 0.93, 0.5)
const NAVY := Color(0.03, 0.08, 0.14, 0.84)
const TEXT := Color(0.94, 0.97, 1.0)
const INK := Color(0.02, 0.05, 0.1, 0.9)

static var _theme: Theme
static var _display: FontVariation


static func box(bg: Color, border: Color, radius := 10, border_width := 2, padding := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(padding)
	return s


static func panel_box(accent := CYAN, padding := 24) -> StyleBoxFlat:
	var s := box(NAVY, Color(accent, 0.55), 16, 2, padding)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 14
	return s


## Heavy slanted face for titles and numbers.
static func display_font() -> FontVariation:
	if _display == null:
		_display = FontVariation.new()
		_display.base_font = ThemeDB.fallback_font
		_display.variation_embolden = 0.9
		_display.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.18, 1), Vector2.ZERO)
		_display.spacing_glyph = 2
	return _display


static func theme() -> Theme:
	if _theme != null:
		return _theme
	_theme = Theme.new()
	var normal := box(Color(0.05, 0.13, 0.22, 0.92), Color(CYAN, 0.35), 8)
	var hover := box(Color(0.86, 0.4, 0.06, 0.96), Color(1, 0.92, 0.75), 8)
	var disabled := box(Color(0.08, 0.1, 0.13, 0.75), Color(1, 1, 1, 0.08), 8)
	var focus := box(Color(0, 0, 0, 0), ORANGE, 8, 3)
	focus.draw_center = false
	for type in ["Button", "OptionButton"]:
		_theme.set_stylebox("normal", type, normal)
		_theme.set_stylebox("hover", type, hover)
		_theme.set_stylebox("pressed", type, hover)
		_theme.set_stylebox("disabled", type, disabled)
		_theme.set_stylebox("focus", type, focus)
		_theme.set_color("font_color", type, TEXT)
		_theme.set_color("font_hover_color", type, Color.WHITE)
		_theme.set_color("font_focus_color", type, Color.WHITE)
		_theme.set_color("font_disabled_color", type, Color(1, 1, 1, 0.35))
		_theme.set_font_size("font_size", type, 18)
	_theme.set_color("font_color", "Label", TEXT)
	_theme.set_stylebox("panel", "PanelContainer", panel_box())
	var track := box(Color(1, 1, 1, 0.14), Color(0, 0, 0, 0), 4, 0, 4)
	var filled := box(CYAN, Color(0, 0, 0, 0), 4, 0, 4)
	_theme.set_stylebox("slider", "HSlider", track)
	_theme.set_stylebox("grabber_area", "HSlider", filled)
	_theme.set_stylebox("grabber_area_highlight", "HSlider", box(ORANGE, Color(0, 0, 0, 0), 4, 0, 4))
	return _theme


static func label(text: String, size: int, color := TEXT, outline := 6, display := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", outline)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if display:
		l.add_theme_font_override("font", display_font())
	return l


static func title(text: String, size := 44, color := ORANGE) -> Label:
	var l := label(text, size, color, 12, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Button with hover and confirm sounds.
static func button(text: String, action: Callable, min_size := Vector2(300, 48)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.pressed.connect(func():
		AudioManager.play_sfx("ui_confirm", 0.0)
		action.call())
	var hover := func():
		if not b.disabled:
			AudioManager.play_sfx("ui_hover", 0.0)
	b.mouse_entered.connect(hover)
	b.focus_entered.connect(hover)
	return b


## Full-screen themed root inside its own CanvasLayer.
static func screen(parent: Node) -> Control:
	var layer := CanvasLayer.new()
	parent.add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = theme()
	layer.add_child(root)
	return root


static func dim(parent: Control, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = color
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(rect)
	return rect


## Panel centred on screen at any resolution; returns its content column.
static func centered_panel(parent: Control, accent := CYAN, min_width := 0.0) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", panel_box(accent))
	panel.custom_minimum_size = Vector2(min_width, 0)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	return column


## Row of `total` stars with `filled` of them lit (drawn, so no font glyph needed).
static func stars(filled: int, total := 3, radius := 12.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(total * radius * 2.4, radius * 2.2)
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		for i in total:
			var origin := Vector2(radius * 1.2 + i * radius * 2.4, radius * 1.15)
			var points := PackedVector2Array()
			for k in 10:
				var r := radius if k % 2 == 0 else radius * 0.45
				points.append(origin + Vector2.from_angle(k * PI / 5.0 - PI / 2.0) * r)
			c.draw_colored_polygon(points, GOLD if i < filled else Color(1, 1, 1, 0.14))
			points.append(points[0])
			c.draw_polyline(points, INK, 1.5, true))
	return c


static func rank_stars(rank: String) -> int:
	return {"S": 3, "A": 2, "B": 1, "C": 1}.get(rank, 0)
