extends Area3D
class_name Pickup
## Floating collectible: fuel barrel or energy cell. Detected by the player's area.

var kind := "fuel"  # "fuel" | "energy"

const MESHES := {
	"fuel": "res://assets/3d/exported/pickup_fuel.glb",
	"energy": "res://assets/3d/exported/pickup_energy.glb",
}

var _t := randf() * TAU
var _base_y := 0.0


func _ready() -> void:
	add_to_group("pickups")
	collision_mask = 0
	_base_y = position.y
	var mesh: Node3D = load(MESHES[kind]).instantiate()
	add_child(mesh)
	var shape := CollisionShape3D.new()
	var s := SphereShape3D.new()
	s.radius = 1.2
	shape.shape = s
	add_child(shape)


func _process(delta: float) -> void:
	_t += delta
	position.y = _base_y + sin(_t * 2.5) * 0.35
	rotation.y += delta * 1.5


func collected() -> void:
	if kind == "fuel":
		var p := get_tree().get_first_node_in_group("player") as PlayerController
		if p:
			p.add_fuel(35.0)
		AudioManager.play_sfx("pickup_fuel")
	else:
		var p := get_tree().get_first_node_in_group("player") as PlayerController
		if p:
			p.add_energy(40.0)
		AudioManager.play_sfx("pickup_energy")
	GameManager.register_pickup()
	EventBus.pickup_collected.emit(kind)
	queue_free()