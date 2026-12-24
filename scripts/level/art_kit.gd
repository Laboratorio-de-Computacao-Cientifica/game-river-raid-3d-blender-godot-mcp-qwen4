class_name ArtKit
extends RefCounted
## Swaps Godot shaders onto imported GLB surfaces (matched by the Blender
## material name) and builds the sprite mesh shared by the particle effects.

const SHADERS := {
	"rr_terrain": preload("res://assets/shaders/terrain.gdshader"),
	"rr_foliage": preload("res://assets/shaders/foliage.gdshader"),
	"rr_waterfall": preload("res://assets/shaders/waterfall.gdshader"),
}

static var _materials := {}


static func apply(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var source := mi.mesh.surface_get_material(i)
			if source != null and SHADERS.has(source.resource_name):
				mi.set_surface_override_material(i, _shader_material(source.resource_name))
	for child in node.get_children():
		apply(child)


static func _shader_material(key: String) -> ShaderMaterial:
	if not _materials.has(key):
		var m := ShaderMaterial.new()
		m.shader = SHADERS[key]
		_materials[key] = m
	return _materials[key]


## Additive billboard halo for single meshes (projectiles, explosion flash).
static func glow(size: float, color: Color) -> MeshInstance3D:
	var mesh := sprite_mesh(size, true)
	var m := mesh.material as StandardMaterial3D
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.vertex_color_use_as_albedo = false
	m.albedo_color = color
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Soft round billboard. Particle color (or the process material color) tints it.
static func sprite_mesh(size: float, additive: bool) -> QuadMesh:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = m
	return q
