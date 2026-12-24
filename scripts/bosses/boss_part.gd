extends Area3D
class_name BossPart
## Destructible boss component (turret/pylon). Joins the "enemies" group so
## projectiles hit it without special cases; reports destruction via signal.

signal destroyed(part: BossPart)

var hp := 60.0
var vulnerable := true
var _mesh: Node3D


func _ready() -> void:
	add_to_group("enemies")
	collision_mask = 0xFFFFFFFF
	var shape := CollisionShape3D.new()
	var s := SphereShape3D.new()
	s.radius = 1.6
	shape.shape = s
	add_child(shape)


func setup(mesh_path: String, part_hp: float) -> void:
	hp = part_hp
	if mesh_path == "":
		return  # invisible trigger (e.g. the boss core)
	_mesh = load(mesh_path).instantiate()
	add_child(_mesh)


func damage(amount: float) -> void:
	if hp <= 0.0:
		return
	if not vulnerable:
		EffectsManager.explode(global_position, false, false)
		AudioManager.play_sfx("hit_enemy", 0.02)
		return
	hp -= amount
	if hp <= 0.0:
		EffectsManager.explode(global_position, true)
		set_visible(false)
		destroyed.emit(self)
	else:
		AudioManager.play_sfx("hit_enemy")


func is_dead() -> bool:
	return hp <= 0.0