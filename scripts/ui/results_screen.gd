extends Node
## Post-mission results: stats, rank and next actions.

func _ready() -> void:
	var s: Dictionary = GameManager.last_stats
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.09, 0.12) if s.get("victory", false) else Color(0.12, 0.04, 0.04)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	layer.add_child(root)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(520, 0)
	root.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var title := Label.new()
	title.text = "MISSÃO CONCLUÍDA" if s.get("victory", false) else "MISSÃO FRACASSADA"
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color",
		Color(0.4, 1.0, 0.6) if s.get("victory", false) else Color(1.0, 0.4, 0.35))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var level_name := LevelDatabase.get_level(int(s.get("level", 0))).display_name
	var lines := [
		"Missão: %s" % level_name,
		"Pontuação: %d" % int(s.get("score", 0)),
		"Tempo: %.1f s" % float(s.get("time", 0.0)),
		"Inimigos destruídos: %d" % int(s.get("kills", 0)),
		"Recursos coletados: %d" % int(s.get("pickups", 0)),
	]
	if s.get("victory", false):
		lines.append("Classificação: %s" % str(s.get("rank", "-")))
	for line in lines:
		var l := Label.new()
		l.text = line
		l.add_theme_font_size_override("font_size", 20)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)

	if s.get("victory", false) and int(s.get("level", 0)) + 1 < LevelDatabase.total_levels():
		var nb := Button.new()
		nb.text = "Próxima Missão"
		nb.pressed.connect(GameManager.start_mission.bind(int(s.get("level", 0)) + 1))
		box.add_child(nb)
	var retry := Button.new()
	retry.text = "Tentar Novamente"
	retry.pressed.connect(func(): GameManager.start_mission(int(s.get("level", 0))))
	box.add_child(retry)
	var menu := Button.new()
	menu.text = "Menu Principal"
	menu.pressed.connect(GameManager.return_to_menu)
	box.add_child(menu)

	AudioManager.play_music("res://assets/audio/music/menu_theme.wav")
	AudioManager.play_sfx("ui_confirm" if s.get("victory", false) else "hit_player")