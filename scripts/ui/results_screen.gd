extends Node
## Post-mission results: rank stars, stats and next actions.


func _ready() -> void:
	var s: Dictionary = GameManager.last_stats
	var victory: bool = s.get("victory", false)
	var index := int(s.get("level", 0))
	var backdrop := MenuBackdrop.new()
	backdrop.level_index = index
	add_child(backdrop)

	var root := UiKit.screen(self)
	UiKit.dim(root, Color(0.01, 0.04, 0.08, 0.5) if victory else Color(0.14, 0.01, 0.02, 0.6))
	var accent := UiKit.GREEN if victory else UiKit.RED
	var box := UiKit.centered_panel(root, accent, 540)
	box.add_child(UiKit.title("MISSÃO CONCLUÍDA" if victory else "MISSÃO FRACASSADA", 40, accent))
	var name_l := UiKit.label(LevelDatabase.get_level(index).display_name, 18, UiKit.CYAN)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(name_l)

	if victory:
		var rank := str(s.get("rank", "-"))
		box.add_child(UiKit.stars(UiKit.rank_stars(rank), 3, 24.0))
		box.add_child(UiKit.title("CLASSIFICAÇÃO %s" % rank, 26, UiKit.GOLD))
	box.add_child(HSeparator.new())

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 60)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	for row in [
		["Dificuldade", GameManager.tuning()["name"]],
		["Pontuação", "%d" % int(s.get("score", 0))],
		["Tempo", "%d:%02d" % [int(s.get("time", 0.0)) / 60, int(s.get("time", 0.0)) % 60]],
		["Inimigos destruídos", "%d" % int(s.get("kills", 0))],
		["Recursos coletados", "%d" % int(s.get("pickups", 0))],
	]:
		grid.add_child(UiKit.label(row[0], 19, Color(0.72, 0.82, 0.92), 0))
		var value := UiKit.label(row[1], 22, UiKit.TEXT, 4, true)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(value)

	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(HSeparator.new())
	box.add_child(buttons)
	var first: Button
	if victory and index + 1 < LevelDatabase.total_levels():
		first = UiKit.button("PRÓXIMA MISSÃO", GameManager.start_mission.bind(index + 1))
		buttons.add_child(first)
	var retry := UiKit.button("TENTAR NOVAMENTE", GameManager.start_mission.bind(index))
	buttons.add_child(retry)
	buttons.add_child(UiKit.button("MENU PRINCIPAL", GameManager.return_to_menu))
	# Delayed, so a player still firing does not skip the results by accident.
	var focus := first if first else retry
	get_tree().create_timer(1.0).timeout.connect(func():
		if is_instance_valid(focus):
			focus.grab_focus())

	AudioManager.play_music("res://assets/audio/music/menu_theme.ogg")
	AudioManager.play_sfx("victory" if victory else "defeat", 0.0)
