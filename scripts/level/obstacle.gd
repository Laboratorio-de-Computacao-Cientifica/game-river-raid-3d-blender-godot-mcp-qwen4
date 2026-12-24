extends Area3D
class_name Obstacle
## Destructible/breakable river hazard (rock, ice, buoy). Player or shots break it.

@export var mesh_path: String
@export var sink_on_hit := false

var _mesh: Node3D


func _ready() -> void:
	add_to_group("obstacles")
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var s := SphereShape3D.new()
	s.radius = 1.4
	shape.shape = s
	add_child(shape)
	_mesh = load(mesh_path).instantiate()
	add_child(_mesh)


func consume() -> void:
	if sink_on_hit:
		AudioManager.play_sfx("splash")
		var tw := create_tween()
		tw.tween_property(self, "position:y", position.y - 3.0, 0.6)
		tw.tween_callback(queue_free)
	else:
		EffectsManager.explode(global_position, false)
		queue_free()