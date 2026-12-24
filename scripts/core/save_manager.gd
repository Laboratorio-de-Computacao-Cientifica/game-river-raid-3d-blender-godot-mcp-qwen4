extends Node
## Persistent settings, key bindings and campaign progress.
## Stored in user://river_raiders_3d.cfg (ConfigFile). Never touches the repo.

const SAVE_PATH := "user://river_raiders_3d.cfg"

signal settings_changed

var _cfg := ConfigFile.new()


func _ready() -> void:
	if _cfg.load(SAVE_PATH) != OK:
		_cfg = ConfigFile.new()


func save() -> void:
	_cfg.save(SAVE_PATH)


# ------------------------------------------------------------------ settings
func get_volume(bus: String) -> float:
	return float(_cfg.get_value("settings", "volume_" + bus, 1.0))


func set_volume(bus: String, value: float) -> void:
	_cfg.set_value("settings", "volume_" + bus, clampf(value, 0.0, 1.0))
	save()
	settings_changed.emit()


func get_quality() -> String:
	return String(_cfg.get_value("settings", "quality", "high"))


func set_quality(q: String) -> void:
	_cfg.set_value("settings", "quality", q)
	save()
	settings_changed.emit()


func get_sensitivity() -> float:
	return float(_cfg.get_value("settings", "sensitivity", 1.0))


func set_sensitivity(v: float) -> void:
	_cfg.set_value("settings", "sensitivity", clampf(v, 0.25, 3.0))
	save()
	settings_changed.emit()


## Index into GameManager.DIFFICULTIES (1 = normal).
func get_difficulty() -> int:
	return clampi(int(_cfg.get_value("settings", "difficulty", 1)), 0, 2)


func set_difficulty(v: int) -> void:
	_cfg.set_value("settings", "difficulty", clampi(v, 0, 2))
	save()


# ------------------------------------------------------------------ bindings
func get_binding(action: String) -> int:
	return int(_cfg.get_value("bindings", action, -1))


func set_binding(action: String, keycode: int) -> void:
	_cfg.set_value("bindings", action, keycode)
	save()


func reset_bindings() -> void:
	for section in _cfg.get_sections():
		if section == "bindings":
			for key in _cfg.get_section_keys(section):
				_cfg.erase_section_key(section, key)
	save()


# ------------------------------------------------------------------ progress
func get_unlocked_levels() -> int:
	return maxi(1, int(_cfg.get_value("progress", "unlocked", 1)))


func unlock_next(total_levels: int) -> void:
	var unlocked := get_unlocked_levels()
	if unlocked < total_levels:
		_cfg.set_value("progress", "unlocked", unlocked + 1)
		save()


func get_best(level: int) -> Dictionary:
	var default := {"score": 0, "time": 0.0, "rank": "-"}
	var stored: Variant = _cfg.get_value("progress", "best_%d" % level, default)
	if stored is Dictionary:
		return stored
	return default


func submit_result(level: int, score: int, time_s: float) -> String:
	var best := get_best(level)
	var rank := rank_for(score, level)
	if score > int(best.get("score", 0)):
		best = {"score": score, "time": time_s, "rank": rank}
		_cfg.set_value("progress", "best_%d" % level, best)
	else:
		best["rank"] = _better_rank(best.get("rank", "-"), rank)
		_cfg.set_value("progress", "best_%d" % level, best)
	save()
	return best.get("rank", "-")


static func rank_for(score: int, level: int) -> String:
	var target := 5000 + level * 2500
	if score >= int(target * 1.25):
		return "S"
	if score >= target:
		return "A"
	if score >= int(target * 0.7):
		return "B"
	return "C"


static func _better_rank(a: String, b: String) -> String:
	var order := {"S": 0, "A": 1, "B": 2, "C": 3, "-": 4}
	return a if int(order.get(a, 4)) <= int(order.get(b, 4)) else b


func reset_progress() -> void:
	for section in _cfg.get_sections():
		if section == "progress":
			for key in _cfg.get_section_keys(section):
				_cfg.erase_section_key(section, key)
	save()