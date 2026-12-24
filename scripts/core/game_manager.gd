extends Node
## Mission/campaign flow: state machine, score, lives, input actions, scene switching.

enum State { MENU, PLAYING, PAUSED, RESULTS }

signal state_changed(state: int)

const GAME_SCENE := "res://scenes/gameplay/Game.tscn"
const MENU_SCENE := "res://scenes/menus/MainMenu.tscn"
const RESULTS_SCENE := "res://scenes/ui/ResultsScreen.tscn"
## Selected in the main menu; NORMAL is the original balance.
const DIFFICULTIES: Array[Dictionary] = [
	{"name": "FÁCIL", "lives": 5, "damage": 0.6, "enemy_hp": 0.7, "enemy_rate": 0.7, "fuel": 0.75},
	{"name": "NORMAL", "lives": 3, "damage": 1.0, "enemy_hp": 1.0, "enemy_rate": 1.0, "fuel": 1.0},
	{"name": "DIFÍCIL", "lives": 2, "damage": 1.5, "enemy_hp": 1.35, "enemy_rate": 1.35, "fuel": 1.2},
]

var state: int = State.MENU
var current_level := 0
var score := 0
var lives := 3
var kills := 0
var pickups := 0
var mission_time := 0.0
var last_stats: Dictionary = {}


func refresh_bindings() -> void:
	_setup_actions()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_actions()


func _process(delta: float) -> void:
	if state == State.PLAYING:
		mission_time += delta


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		match state:
			State.PLAYING:
				pause_game()
			State.PAUSED:
				resume_game()
			_:
				pass


# ------------------------------------------------------------------ input
func _setup_actions() -> void:
	var defaults := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN],
		"fire": [KEY_SPACE],
		"special": [KEY_SHIFT],
		"pause": [KEY_ESCAPE],
	}
	for action in defaults:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		else:
			for ev in InputMap.action_get_events(action):
				InputMap.action_erase_event(action, ev)
		var saved := SaveManager.get_binding(action)
		if saved >= 0:
			_add_key_event(action, saved)
			continue
		for keycode in defaults[action]:
			_add_key_event(action, keycode)
	_add_gamepad()


func _add_key_event(action: String, keycode: int) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action, ev)


func _add_gamepad() -> void:
	_bind_joy_button("fire", JOY_BUTTON_A)
	_bind_joy_button("special", JOY_BUTTON_RIGHT_SHOULDER)
	_bind_joy_button("pause", JOY_BUTTON_START)


func _bind_joy_button(action: String, button: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)


func rebind(action: String, keycode: int) -> void:
	SaveManager.set_binding(action, keycode)
	_setup_actions()


func tuning() -> Dictionary:
	return DIFFICULTIES[SaveManager.get_difficulty()]


# ------------------------------------------------------------------ flow
func start_mission(level: int) -> void:
	current_level = clampi(level, 0, LevelDatabase.total_levels() - 1)
	score = 0
	lives = tuning()["lives"]
	kills = 0
	pickups = 0
	mission_time = 0.0
	state = State.PLAYING
	state_changed.emit(state)
	get_tree().change_scene_to_file.call_deferred(GAME_SCENE)


func pause_game() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	get_tree().paused = true
	state_changed.emit(state)


func resume_game() -> void:
	if state != State.PAUSED:
		return
	get_tree().paused = false
	state = State.PLAYING
	state_changed.emit(state)


func restart_mission() -> void:
	get_tree().paused = false
	start_mission(current_level)


func return_to_menu() -> void:
	get_tree().paused = false
	state = State.MENU
	state_changed.emit(state)
	AudioManager.stop_engine()
	AudioManager.play_music("res://assets/audio/music/menu_theme.ogg")
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)


func finish_mission(victory: bool) -> void:
	if state == State.RESULTS:
		return
	state = State.RESULTS
	state_changed.emit(state)
	AudioManager.stop_engine()
	var stats := {
		"level": current_level,
		"score": score,
		"time": mission_time,
		"kills": kills,
		"pickups": pickups,
		"victory": victory,
	}
	if victory:
		var rank := SaveManager.submit_result(current_level, score, mission_time)
		stats["rank"] = rank
		SaveManager.unlock_next(LevelDatabase.total_levels())
	last_stats = stats
	EventBus.mission_finished.emit(stats)
	get_tree().change_scene_to_file.call_deferred(RESULTS_SCENE)


# ------------------------------------------------------------------ gameplay state
func add_score(points: int) -> void:
	score += points
	EventBus.score_changed.emit(score)


func register_kill(points: int, kind: String) -> void:
	kills += 1
	add_score(points)
	EventBus.enemy_killed.emit(points, kind)


func register_pickup() -> void:
	pickups += 1


func register_death() -> bool:
	lives -= 1
	EventBus.lives_changed.emit(lives)
	return lives <= 0