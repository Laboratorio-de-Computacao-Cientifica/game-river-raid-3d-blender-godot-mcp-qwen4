shader_type spatial;
// Wind sway and light through the leaves for Blender vertex-colored foliage.
render_mode cull_disabled;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float phase = TIME * 1.7 + w.x * 0.35 + w.z * 0.27;
	VERTEX.x += sin(phase) * 0.07;
	VERTEX.z += cos(phase * 0.8 + w.y) * 0.05;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.85;
	BACKLIGHT = COLOR.rgb * 0.45;
}
