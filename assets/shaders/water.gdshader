shader_type spatial;
// River water in world space (seamless across chunks): flowing ripple normals,
// depth tint from channel center to bank, shore foam and sky-colored fresnel.
uniform vec3 deep_color : source_color = vec3(0.03, 0.22, 0.28);
uniform vec3 shallow_color : source_color = vec3(0.16, 0.72, 0.78);
uniform vec3 sky_color : source_color = vec3(0.6, 0.8, 0.95);
uniform vec3 foam_color : source_color = vec3(0.92, 0.97, 1.0);
uniform float wave_amp = 0.07;
uniform float flow_speed = 1.0;
uniform float shore_x = 11.6;
uniform float glow = 0.05;

varying vec3 w_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float ripples(vec2 p, float t) {
	return vnoise(p * vec2(0.9, 0.55) + vec2(0.0, -t * 2.2))
		+ vnoise(p * vec2(2.1, 1.4) + vec2(t * 0.7, -t * 3.6)) * 0.5
		+ vnoise(p * 4.7 + vec2(-t * 1.1, -t * 4.4)) * 0.22;
}

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * flow_speed;
	VERTEX.y += (sin(w_pos.x * 0.7 + t * 1.8) + sin(w_pos.z * 0.45 + t * 2.4)) * wave_amp;
}

void fragment() {
	float t = TIME * flow_speed;
	vec2 p = w_pos.xz;
	float h = ripples(p, t);
	float e = 0.12;
	vec3 n = normalize(vec3((h - ripples(p + vec2(e, 0.0), t)) * 1.1, 1.0,
			(h - ripples(p + vec2(0.0, e), t)) * 1.1));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);

	float bank = smoothstep(3.0, shore_x, abs(w_pos.x) + vnoise(p * 0.18) * 3.0 - 1.5);
	vec3 col = mix(deep_color, shallow_color, bank);
	float caustic = smoothstep(0.62, 0.9, vnoise(p * 0.8 + vec2(h, -t))) * bank;
	col += shallow_color * caustic * 0.35;

	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	col = mix(col, sky_color, fresnel * 0.55);

	float lap = vnoise(vec2(p.x * 1.3, p.y * 0.9 - t * 3.0));
	float foam = smoothstep(shore_x - 0.7, shore_x + 0.2, abs(w_pos.x) + lap * 0.9 - 0.45) * smoothstep(0.4, 0.7, lap);
	float streak = smoothstep(0.78, 0.95, vnoise(vec2(p.x * 0.9, p.y * 0.12 - t * 1.6)))
		* smoothstep(0.45, 0.8, vnoise(p * 0.3 + vec2(0.0, -t)));
	col = mix(col, foam_color, clamp(foam + streak * 0.35, 0.0, 1.0));

	ALBEDO = col;
	ROUGHNESS = mix(0.14, 0.7, foam);
	SPECULAR = 0.5;
	// Glowing biomes (neon) light up in flowing bands.
	float bands = 0.45 + smoothstep(0.45, 0.8, vnoise(vec2(p.x * 0.45 + h, p.y * 0.16 - t * 1.2)));
	EMISSION = col * (glow > 0.2 ? glow * bands : glow);
}