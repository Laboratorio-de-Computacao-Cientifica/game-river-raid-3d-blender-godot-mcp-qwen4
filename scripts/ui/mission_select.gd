extends Node
## Mission select: five biome cards with lock state and best results.

var _biome_colors := [
	Color(0.2, 0.7, 0.35), Color(0.85, 0.4, 0.15), Color(0.5, 0.75, 0.95),
	Color(0.55, 0.55, 0.6), Color(0.6, 0.3, 0.9),
]


func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.1, 0.14)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	layer.add_child(root)

	var title := Label.new()
	title.text = "SELEÇÃO DE MISSÃO"
	title.add_theme_font_size_override("font_size", 40)
	title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	title.position += Vector2(-220, 40)
	root.add_child(title)

	var grid := HBoxContainer.new()
	grid.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	grid.add_theme_constant_override("separation", 18)
	root.add_child(grid)

	var unlocked := SaveManager.get_unlocked_levels()
	for i in LevelDatabase.total_levels():
		var level := LevelDatabase.get_level(i)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(210, 320)
		grid.add_child(card)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 10)
		card.add_child(box)

		var stripe := ColorRect.new()
		stripe.color = _biome_colors[i]
		stripe.custom_minimum_size = Vector2(0, 60)
		box.add_child(stripe)

		var name_l := Label.new()
		name_l.text = "%d. %s" % [i + 1, level.display_name]
		name_l.add_theme_font_size_override("font_size", 20)
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(name_l)

		var best := SaveManager.get_best(i)
		var info := Label.new()
		info.text = "Recorde: %d\nClassificação: %s" % [int(best.get("score", 0)), best.get("rank", "-")]
		info.add_theme_font_size_override("font_size", 15)
		box.add_child(info)

		var locked := i >= unlocked
		var b := Button.new()
		b.text = "BLOQUEADO" if locked else "INICIAR"
		b.disabled = locked
		b.pressed.connect(GameManager.start_mission.bind(i))
		b.custom_minimum_size = Vector2(0, 44)
		box.add_child(b)

	var back := Button.new()
	back.text = "Voltar"
	back.position = Vector2(40, 640)
	back.pressed.connect(func(): get_tree().change_scene_to_file.call_deferred("res://scenes/menus/MainMenu.tscn"))
	root.add_child(back)