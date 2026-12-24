extends Node
## Pooled one-shot VFX (explosions). Avoids runtime allocation for frequent effects.

const ExplosionScene := preload("res://scenes/effects/Explosion.tscn")
const WARM_COUNT := 6

var _free: Array[Node3D] = []


func _ready() -> void:
	for i in WARM_COUNT:
		_free.append(_make())


func _make() -> Node3D:
	var e: Node3D = ExplosionScene.instantiate()
	e.finished.connect(_release.bind(e))
	add_child(e)
	e.set_visible(false)
	return e


func explode(position: Vector3, big: bool = false, sound: bool = true) -> void:
	var e: Node3D
	if _free.is_empty():
		e = _make()
	else:
		e = _free.pop_back()
	e.set_visible(true)
	e.trigger(position, big, sound)


func _release(e: Node3D) -> void:
	e.set_visible(false)
	_free.append(e)