extends Node
## Central decoupling bus. Gameplay emits, UI/HUD/audio consume.
## Single source of truth for runtime signals (no direct UI coupling).

signal score_changed(value: int)
signal lives_changed(value: int)
signal fuel_changed(value: float)
signal health_changed(value: float)
signal energy_changed(value: float)
signal progress_changed(t: float)
signal objective_changed(text: String)
signal weapon_changed(kind: String)
signal enemy_killed(points: int, kind: String)
signal player_damaged(amount: float)
signal pickup_collected(kind: String)
signal boss_state(active: bool, health: float)
signal camera_shake(strength: float)
signal mission_finished(stats: Dictionary)