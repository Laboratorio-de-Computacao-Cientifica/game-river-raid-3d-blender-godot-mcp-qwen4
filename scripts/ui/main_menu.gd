extends Node
## Main menu with an animated 3D backdrop (Raptor-X flying over the river).

const WaterShader := preload("res://assets/shaders/water.gdshader")

var _t := 0.0
var _ship: Node3D
var _cam: Camera3D
var _credits: Control


func _ready() -> void:
	AudioManager.play_music("res://assets/audio/music/menu_theme.wav")
	_build_background()
	_build_ui()


func _build_background() -> void:
	var we := Environment.new()
	we.background_mode = Environment.BG_COLOR
	we.background_color = Color(0.05, 0.16, 0.2)
	we.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.ambient_light_color = Color(0.4, 0.7, 0.7)
	we.ambient_light_energy = 0.8
	we.fog_enabled = true
	we.fog_light_color = Color(0.3, 0.6, 0.6)
	we.fog_density = 0.006
	var env := WorldEnvironment.new()
	env.environment = we
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.light_energy = 1.2
	add_child(sun)

	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(300, 500)
	pm.subdivide_width = 24
	pm.subdivide_depth = 64
	water.mesh = pm
	var wm := ShaderMaterial.new()
	wm.shader = WaterShader
	water.material_override = wm
	water.position = Vector3(0, 0, -150)
	add_child(water)

	_ship = load("res://assets/3d/exported/raptor_x.glb").instantiate()
	_ship.scale = Vector3.ONE * 1.6
	add_child(_ship)

	for i in 10:
		var tree: Node3D = load("res://assets/3d/exported/palm_tree.glb").instantiate()
		add_child(tree)
		var side := 1.0 if i % 2 == 0 else -1.0
		tree.position = Vector3(side * randf_range(12, 30), 0, -randf_range(10, 120))

	_cam = Camera3D.new()
	_cam.fov = 70
	_cam.far = 500
	_cam.position = Vector3(0, 7, 16)
	add_child(_cam)


func _process(delta: float) -> void:
	_t += delta
	if _ship:
		_ship.position = Vector3(sin(_t * 0.5) * 6.0, 5.0 + sin(_t * 1.3) * 0.4, 0)
		_ship.rotation.z = -cos(_t * 0.5) * 0.35
		_ship.rotation.y = sin(_t * 0.31) * 0.12
	if _cam:
		_cam.look_at(Vector3(sin(_t * 0.2) * 2.0, 4.5, -60.0), Vector3.UP)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var title := Label.new()
	title.text = "RIVER RAIDERS 3D"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.98, 0.55, 0.15))
	title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	title.position += Vector2(-330, 60)
	root.add_child(title)

	var sub := Label.new()
	sub.text = "Uma aventura clássica sobre rios, com gráficos de última geração."
	sub.add_theme_font_size_override("font_size", 20)
	sub.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	sub.position += Vector2(-330, 130)
	root.add_child(sub)

	var panel := PanelContainer.new()
	panel.position = Vector2(80, 260)
	panel.custom_minimum_size = Vector2(300, 0)
	root.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var unlocked := SaveManager.get_unlocked_levels()
	_button(box, "New Game", _new_game)
	if unlocked > 1:
		_button(box, "Continue (Fase %d)" % unlocked, func(): GameManager.start_mission(unlocked - 1))
	_button(box, "Mission Select", _mission_select)
	_button(box, "Settings", _settings)
	_button(box, "Credits", _credits_toggle)
	_button(box, "Exit", func(): get_tree().quit())

	_credits = PanelContainer.new()
	_credits.visible = false
	_credits.position = Vector2(420, 260)
	_credits.custom_minimum_size = Vector2(480, 0)
	root.add_child(_credits)
	var cbox := VBoxContainer.new()
	_credits.add_child(cbox)
	var ct := Label.new()
	ct.text = """CRÉDITOS

River Raiders 3D — projeto original inspirado
no clássico arcade River Raid (Atari).

Design, código, arte low-poly e áudio:
gerados proceduralmente para este projeto
(tools/build_assets.py, tools/gen_audio.py).

Engine: Godot 4.x  •  Modelagem: Blender (headless)
Nenhum asset protegido foi reproduzido."""
	ct.add_theme_font_size_override("font_size", 16)
	cbox.add_child(ct)
	var cb := Button.new()
	cb.text = "Fechar"
	cb.pressed.connect(func(): _credits.visible = false)
	cbox.add_child(cb)


func _button(parent: Control, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(280, 44)
	b.pressed.connect(cb)
	b.mouse_entered.connect(func(): AudioManager.play_sfx("ui_click", 0.0))
	parent.add_child(b)


func _new_game() -> void:
	AudioManager.play_sfx("ui_confirm")
	GameManager.start_mission(0)


func _mission_select() -> void:
	AudioManager.play_sfx("ui_confirm")
	get_tree().change_scene_to_file.call_deferred("res://scenes/menus/MissionSelect.tscn")


func _settings() -> void:
	AudioManager.play_sfx("ui_click")
	var s: Control = load("res://scenes/menus/SettingsMenu.tscn").instantiate()
	add_child(s)


func _credits_toggle() -> void:
	AudioManager.play_sfx("ui_click")
	_credits.visible = true