shader_type sky;
// Gradient sky with sun, static fbm clouds and optional stars (night biome).
// Deliberately TIME-free so the ambient radiance map is computed only once.

uniform vec3 top_color : source_color = vec3(0.14, 0.4, 0.82);
uniform vec3 horizon_color : source_color = vec3(0.7, 0.85, 0.95);
uniform vec3 cloud_color : source_color = vec3(1.0);
uniform float cloud_cover : hint_range(0.0, 1.0) = 0.45;
uniform float stars : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * vnoise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

void sky() {
	float up = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 col = mix(horizon_color, top_color, pow(up, 0.55));

	vec2 uv = EYEDIR.xz / (up + 0.14);
	float d = fbm(uv * 1.3 + vec2(3.1, 7.7));
	float clouds = smoothstep(1.0 - cloud_cover, 1.18 - cloud_cover * 0.8, d) * smoothstep(0.0, 0.12, EYEDIR.y);
	float shade = fbm(uv * 2.9 + vec2(11.0, 2.0));
	col = mix(col, cloud_color * (0.82 + 0.3 * shade), clouds);

	if (stars > 0.0 && EYEDIR.y > 0.0) {
		vec2 cell = floor(uv * 90.0);
		col += vec3(step(0.996, hash(cell)) * stars * (1.0 - clouds) * up * 2.0);
	}
	if (LIGHT0_ENABLED) {
		float s = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
		col += LIGHT0_COLOR * (pow(s, 900.0) * 6.0 + pow(s, 14.0) * 0.18);
	}
	COLOR = col;
}
