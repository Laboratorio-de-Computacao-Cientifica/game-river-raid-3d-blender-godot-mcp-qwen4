shader_type spatial;
// Cascading water: streaks scroll down the ribbon (UV.y = distance from the top).
render_mode cull_disabled, blend_mix, depth_draw_opaque;

void fragment() {
	float lane = sin(UV.x * 31.0) * 0.5 + sin(UV.x * 13.0 + 1.7) * 0.5;
	float flow = sin(UV.y * 2.6 - TIME * 9.0 + lane * 3.0) * 0.5 + 0.5;
	float fine = sin(UV.y * 7.0 - TIME * 15.0 + UV.x * 47.0) * 0.5 + 0.5;
	float foam = smoothstep(0.55, 1.0, flow * 0.7 + fine * 0.45);
	float edge = smoothstep(0.0, 0.22, UV.x) * smoothstep(1.0, 0.78, UV.x);

	ALBEDO = mix(COLOR.rgb, vec3(1.0), foam * 0.75);
	EMISSION = ALBEDO * 0.18;
	ROUGHNESS = 0.2;
	ALPHA = edge * mix(0.72, 0.97, foam);
}
