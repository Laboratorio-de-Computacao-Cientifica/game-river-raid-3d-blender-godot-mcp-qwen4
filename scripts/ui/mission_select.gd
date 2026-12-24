extends Node
## Mission select: one card per biome with picture, objective, record and lock state.

const THUMBS := "res://assets/ui/biome_%d.jpg"


func _ready() -> void:
	var unlocked := SaveManager.get_unlocked_levels()
	var backdrop := MenuBackdrop.new()
	backdrop.level_index = unlocked - 1
	add_child(backdrop)

	var root := UiKit.screen(self)
	UiKit.dim(root, Color(0.01, 0.03, 0.07, 0.6))
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 28)
	root.add_child(column)
	column.add_child(UiKit.title("SELEÇÃO DE MISSÃO"))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	column.add_child(row)
	var focus: Button
	for i in LevelDatabase.total_levels():
		var start := _card(row, i, i >= unlocked)
		if i < unlocked:
			focus = start

	var back := UiKit.button("VOLTAR", func():
		get_tree().change_scene_to_file.call_deferred("res://scenes/menus/MainMenu.tscn"), Vector2(220, 46))
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(back)
	focus.grab_focus.call_deferred()


func _card(parent: Control, index: int, locked: bool) -> Button:
	var level := LevelDatabase.get_level(index)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",
		UiKit.panel_box(Color(0.5, 0.5, 0.55) if locked else UiKit.CYAN, 10))
	card.custom_minimum_size = Vector2(226, 0)
	parent.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)

	var picture := TextureRect.new()
	picture.texture = load(THUMBS % index)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.custom_minimum_size = Vector2(0, 150)
	if locked:
		picture.modulate = Color(0.28, 0.3, 0.36)
	box.add_child(picture)

	box.add_child(UiKit.label("MISSÃO %d" % (index + 1), 13, UiKit.ORANGE, 0))
	box.add_child(UiKit.label(level.display_name, 19, UiKit.TEXT, 4, true))
	# Sentence case: capitalize() would upper-case every word.
	var sentence := level.objective.left(1) + level.objective.substr(1).to_lower()
	var objective := UiKit.label(sentence, 13, Color(0.72, 0.82, 0.92), 0)
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective.custom_minimum_size = Vector2(200, 56)
	box.add_child(objective)

	var best := SaveManager.get_best(index)
	box.add_child(UiKit.stars(UiKit.rank_stars(str(best.get("rank", "-")))))
	var record := UiKit.label("Recorde  %d" % int(best.get("score", 0)), 14, UiKit.TEXT, 0)
	record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(record)

	var start := UiKit.button("BLOQUEADA" if locked else "DECOLAR",
		GameManager.start_mission.bind(index), Vector2(0, 44))
	start.disabled = locked
	box.add_child(start)
	return start
