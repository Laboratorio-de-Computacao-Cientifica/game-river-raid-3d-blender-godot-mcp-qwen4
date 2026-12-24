extends Node
# Screenshot helper for art review and documentation. Args after "--":
#   level=0[,1..] frames=N tag=NAME  [width=640: save a resized JPG]
#   [boss=1: jump to the boss] [show=1: enemies up close] [nohud=1]
#   [ui=MainMenu,MissionSelect,SettingsMenu,ResultsScreen,Pause: capture screens]
# Mission-card pictures: level=0,1,2,3,4 nohud=1 width=480 tag=biome -> assets/ui/


func _ready() -> void:
	var args := {"level": "0", "frames": "150", "tag": "shot"}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		args[kv[0]] = kv[1]
	seed(1234)
	DirAccess.make_dir_recursive_absolute("res://_capture")
	FileAccess.open("res://_capture/.gdignore", FileAccess.WRITE).store_string("")
	if args.has("ui"):
		await _capture_ui(args)
		get_tree().quit()
		return
	for lv in String(args["level"]).split(","):
		GameManager.current_level = int(lv)
		GameManager.state = GameManager.State.PLAYING
		GameManager.lives = 3
		var game: Node = load("res://scenes/gameplay/Game.tscn").instantiate()
		add_child(game)
		if args.has("nohud"):
			game.hud.visible = false
		if args.has("boss"):
			var lm: Node = game.level_manager
			game.player.global_position.z = -(lm.level.level_length - 150.0)
			game.player.fuel = 100.0
		var fire := int(args["frames"]) - 25
		for i in int(args["frames"]):
			game.player.invulnerable = 5.0
			if args.has("show") and i == int(args["frames"]) - 12:
				var p: Vector3 = game.player.global_position
				var x := -7.0
				for kind in ["interceptor", "bomber", "drone"]:
					var e: Node3D = load("res://scenes/enemies/Enemy.tscn").instantiate()
					e.setup(kind, 1.0)
					e.position = p + Vector3(x, 1.0, -13.0)
					game.add_child(e)
					x += 7.0
				get_node("/root/EffectsManager").explode(p + Vector3(5.0, -1.0, -22.0), true)
			if i == fire:
				Input.action_press("fire")
			await get_tree().physics_frame
		await _save(args, "%s_%s" % [args["tag"], lv])
		var fps := Performance.get_monitor(Performance.TIME_FPS)
		var draws := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		var prims := Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		print("LEVEL %s fps=%d draws=%d prims=%d" % [lv, fps, draws, prims])
		Input.action_release("fire")
		game.free()
	get_tree().quit()


func _capture_ui(args: Dictionary) -> void:
	for screen in String(args["ui"]).split(","):
		GameManager.current_level = int(args["level"])
		GameManager.last_stats = {"victory": true, "level": 1, "score": 48250, "time": 142.6, "kills": 37, "pickups": 9, "rank": "A"}
		var node: Node
		if screen == "Pause" or screen == "Hud":
			GameManager.state = GameManager.State.PLAYING
			GameManager.lives = 3
			node = load("res://scenes/gameplay/Game.tscn").instantiate()
		elif screen == "SettingsMenu":
			node = load("res://scenes/menus/SettingsMenu.tscn").instantiate()
		else:
			var folder := "ui" if screen == "ResultsScreen" else "menus"
			node = load("res://scenes/%s/%s.tscn" % [folder, screen]).instantiate()
		add_child(node)
		if screen == "Pause":
			add_child(load("res://scenes/ui/PauseMenu.tscn").instantiate())
		for i in int(args["frames"]):
			await get_tree().physics_frame
		await _save(args, "ui_%s" % screen.to_snake_case())
		get_tree().paused = false
		node.free()
		for c in get_children():
			c.free()


func _save(args: Dictionary, name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var file := "res://_capture/" + name
	if args.has("width"):
		var width := int(args["width"])
		image.resize(width, width * image.get_height() / image.get_width(), Image.INTERPOLATE_LANCZOS)
		image.save_jpg(file + ".jpg", 0.85)
	else:
		image.save_png(file + ".png")

