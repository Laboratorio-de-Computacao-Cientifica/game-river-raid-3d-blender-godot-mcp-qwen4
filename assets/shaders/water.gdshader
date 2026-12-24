shader_type spatial;
// Stylized animated river water: vertex waves, flow streaks, bank-edge foam.
uniform vec3 deep_color : source_color = vec3(0.03, 0.22, 0.28);
uniform vec3 shallow_color : source_color = vec3(0.16, 0.72, 0.78);
uniform float wave_amp = 0.16;
uniform float flow_speed = 1.0;

varying vec3 v_local;

void vertex() {
	vec3 p = VERTEX;
	float t = TIME * flow_speed;
	p.y += sin(p.x * 0.4 + t * 1.8) * wave_amp
		+ sin(p.z * 0.25 - t * 1.2) * wave_amp * 1.3
		+ sin((p.x + p.z) * 0.6 + t * 2.4) * wave_amp * 0.5;
	VERTEX = p;
	v_local = p;
}

void fragment() {
	float band = 0.5 + 0.5 * sin(v_local.x * 0.2 + TIME * 0.6 + v_local.z * 0.05);
	vec3 col = mix(deep_color, shallow_color, band);

	// Flowing foam streaks drifting toward the player (+Z in world = local -Z).
	float streak = abs(fract(v_local.z * 0.08 + TIME * 0.25 * flow_speed
		+ sin(v_local.x * 0.35) * 0.15) - 0.5);
	streak = smoothstep(0.18, 0.02, streak);
	col = mix(col, vec3(0.95), streak * 0.35);

	// Brighter shallow edges near the banks.
	float edge = smoothstep(8.5, 12.5, abs(v_local.x));
	col = mix(col, shallow_color * 1.5, edge * 0.55);

	ALBEDO = col;
	ROUGHNESS = 0.12;
	METALLIC = 0.0;
	EMISSION = col * 0.22;
}