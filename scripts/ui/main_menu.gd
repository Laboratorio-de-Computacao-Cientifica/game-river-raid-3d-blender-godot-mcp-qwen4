extends Node
## Main menu over a live 3D river (biome of the furthest unlocked mission).

var _root: Control
var _credits: Control


func _ready() -> void:
	AudioManager.play_music("res://assets/audio/music/menu_theme.ogg")
	var backdrop := MenuBackdrop.new()
	backdrop.level_index = SaveManager.get_unlocked_levels() - 1
	add_child(backdrop)
	_build_ui()


func _build_ui() -> void:
	_root = UiKit.screen(self)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	column.offset_left = 64.0
	column.offset_right = 484.0
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	_root.add_child(column)

	var logo := VBoxContainer.new()
	logo.add_theme_constant_override("separation", -18)
	column.add_child(logo)
	logo.add_child(UiKit.label("RIVER", 74, Color.WHITE, 14, true))
	logo.add_child(UiKit.label("RAIDERS 3D", 62, UiKit.ORANGE, 14, true))
	column.add_child(UiKit.label("Voe baixo, gerencie o combustível e domine o rio.", 17, UiKit.CYAN))

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	column.add_child(spacer)

	var unlocked := SaveManager.get_unlocked_levels()
	var first := _button(column, "NOVO JOGO", func(): GameManager.start_mission(0))
	if unlocked > 1:
		first = _button(column, "CONTINUAR  —  MISSÃO %d" % unlocked,
			func(): GameManager.start_mission(unlocked - 1))
	_button(column, "SELEÇÃO DE MISSÃO", func():
		get_tree().change_scene_to_file.call_deferred("res://scenes/menus/MissionSelect.tscn"))
	var difficulty := _button(column, _difficulty_text(), func():
		SaveManager.set_difficulty((SaveManager.get_difficulty() + 1) % GameManager.DIFFICULTIES.size()))
	difficulty.pressed.connect(func(): difficulty.text = _difficulty_text())
	_button(column, "CONFIGURAÇÕES", _settings)
	_button(column, "CRÉDITOS", func(): _credits.visible = true)
	_button(column, "SAIR", func(): get_tree().quit())
	_build_credits()
	first.grab_focus.call_deferred()


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := UiKit.button(text, action, Vector2(340, 48))
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	parent.add_child(b)
	return b


func _difficulty_text() -> String:
	return "DIFICULDADE: %s" % GameManager.tuning()["name"]


func _build_credits() -> void:
	_credits = Control.new()
	_credits.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_credits.visible = false
	_root.add_child(_credits)
	UiKit.dim(_credits, Color(0, 0, 0, 0.6))
	var box := UiKit.centered_panel(_credits, UiKit.ORANGE, 520)
	box.add_child(UiKit.title("CRÉDITOS", 34))
	var text := UiKit.label("""Projeto original inspirado no clássico arcade River Raid (Atari).

Design, código, arte low-poly e áudio gerados
proceduralmente para este projeto
(tools/build_assets.py e tools/gen_audio.py).

Engine: Godot 4  •  Modelagem: Blender
Nenhum asset protegido foi reproduzido.""", 17, UiKit.TEXT, 0)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(text)
	box.add_child(UiKit.button("FECHAR", func(): _credits.visible = false))


func _settings() -> void:
	_root.add_child(load("res://scenes/menus/SettingsMenu.tscn").instantiate())
