extends Area3D
class_name Projectile
## Flying shot (cannon or missile). Direction is fixed at setup time.

var direction := Vector3(0, 0, -1)
var speed := 120.0
var damage := 10.0
var from_player := true
var is_missile := false

var _life := 3.0
var _t := 0.0


func _ready() -> void:
	add_to_group("enemy_projectiles" if not from_player else "projectiles")
	collision_mask = 0xFFFFFFFF
	var shape := CollisionShape3D.new()
	shape.name = "HitShape"
	var s := SphereShape3D.new()
	s.radius = 0.55 if is_missile else 0.35
	shape.shape = s
	add_child(shape)
	# Visual: hot core inside a coloured halo.
	var color := Color(0.2, 0.9, 1.0) if is_missile else (
		Color(1.0, 0.75, 0.2) if from_player else Color(1.0, 0.2, 0.3))
	var mi := MeshInstance3D.new()
	mi.name = "ProjectileVisual"
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.22 if is_missile else 0.11
	mesh.height = 2.4 if is_missile else 1.8
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color.lerp(Color.WHITE, 0.55)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 6.0 if is_missile else 4.0
	mi.material_override = m
	mi.rotation.x = PI / 2.0
	add_child(mi)
	add_child(ArtKit.glow(2.6 if is_missile else (1.3 if from_player else 1.9), color))
	if is_missile:
		add_child(_make_missile_trail(color))
	area_entered.connect(_on_area_entered)


func setup(dir: Vector3, spd: float, dmg: float, friendly: bool, missile: bool = false) -> void:
	direction = dir.normalized()
	speed = spd
	damage = dmg
	from_player = friendly
	is_missile = missile
	if not is_node_ready():
		return
	add_to_group("enemy_projectiles" if not friendly else "projectiles")


func _make_missile_trail(color: Color) -> GPUParticles3D:
	var trail := GPUParticles3D.new()
	trail.name = "Trail"
	trail.amount = 24
	trail.lifetime = 0.3
	trail.local_coords = false
	var material := ParticleProcessMaterial.new()
	material.direction = Vector3(0, 0, 1)
	material.spread = 18.0
	material.gravity = Vector3.ZERO
	material.initial_velocity_min = 2.0
	material.initial_velocity_max = 6.0
	material.scale_min = 0.25
	material.scale_max = 0.65
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	material.emission_sphere_radius = 0.12
	var fade := Gradient.new()
	fade.set_color(0, color)
	fade.set_color(1, Color(color.r, color.g, color.b, 0.0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	material.color_ramp = ramp
	trail.process_material = material
	trail.draw_pass_1 = ArtKit.sprite_mesh(0.7, true)
	return trail


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	_t += delta
	if _t > _life:
		queue_free()


func _on_area_entered(area: Area3D) -> void:
	if from_player:
		if area.is_in_group("enemies"):
			area.damage(damage)
			EffectsManager.explode(global_position, is_missile, not is_missile)
			queue_free()
		elif area.is_in_group("obstacles"):
			area.consume()
			EffectsManager.explode(global_position, is_missile)
			queue_free()
	else:
		if area.is_in_group("player"):
			queue_free()  # player handles its own damage via its area signal
		elif area.is_in_group("obstacles"):
			area.consume()
			queue_free()


func consume() -> void:
	queue_free()