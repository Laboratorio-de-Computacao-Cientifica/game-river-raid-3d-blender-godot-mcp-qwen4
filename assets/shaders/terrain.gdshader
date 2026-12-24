shader_type spatial;
// Rock and ground detail on top of the Blender vertex colors (no textures):
// world-space grain, sediment lines on steep faces and wet darkening at the river.

varying vec3 w_pos;
varying vec3 w_normal;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float vnoise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x),
			mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
			mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float coarse = vnoise(w_pos * 0.55);
	float fine = vnoise(w_pos * 2.7);
	float steep = 1.0 - smoothstep(0.35, 0.75, abs(w_normal.y));
	float sediment = smoothstep(0.55, 0.75, vnoise(vec3(w_pos.y * 2.3, w_pos.x * 0.08, w_pos.z * 0.08)));

	vec3 col = COLOR.rgb * (0.78 + 0.3 * coarse + 0.16 * fine);
	col *= 1.0 - 0.3 * sediment * steep;
	float wet = 1.0 - smoothstep(0.1, 0.75, w_pos.y);
	col *= 1.0 - 0.35 * wet;

	ALBEDO = col;
	ROUGHNESS = mix(0.95, 0.35, wet);
}
