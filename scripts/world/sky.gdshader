shader_type sky;
// A painted sky: flat clouds with a lit side, stars, and a moon with a bite out of it.
uniform vec3 top = vec3(0.4, 0.5, 0.7);
uniform vec3 low = vec3(0.8, 0.75, 0.7);
uniform float dark = 0.0;       // how far into the night it is
uniform float cover = 0.35;     // how much of the sky is cloud
uniform vec3 sun_way = vec3(0.5, 0.3, -0.8);
uniform float shut = 0.0;       // under the ground there is no sky

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float cloud(vec2 p) { return noise(p) * 0.55 + noise(p * 2.1 + 4.0) * 0.28 + noise(p * 4.3 + 9.0) * 0.17; }

void sky() {
	vec3 d = EYEDIR;
	float h = clamp(d.y, 0.0, 1.0);
	vec3 c = mix(low, top, 1.0 - pow(1.0 - h, 6.0));
	if (d.y > 0.0 && shut < 0.5) {
		// Stars, which come out as the light goes.
		if (dark > 0.45) {
			vec2 q = vec2(atan(d.x, d.z) * 38.0, d.y * 60.0);
			vec2 cell = floor(q);
			float s = hash(cell);
			float near = length(fract(q) - 0.5 - 0.3 * vec2(hash(cell + 3.0) - 0.5, hash(cell + 7.0) - 0.5));
			float shine = step(0.93, s) * (1.0 - smoothstep(0.05, 0.17, near)) * (0.6 + 0.4 * sin(TIME * (1.0 + 3.0 * hash(cell + 1.0)) + s * 40.0));
			c += vec3(0.95, 0.92, 1.0) * shine * smoothstep(0.45, 0.95, dark) * smoothstep(0.01, 0.10, h);
		}
		vec3 m = normalize(sun_way);
		float a = distance(d, m);
		if (dark > 0.5) {
			float bite = distance(d, normalize(m + vec3(0.042, 0.022, 0.0)));
			float disc = (1.0 - smoothstep(0.070, 0.074, a)) * smoothstep(0.060, 0.066, bite);
			c = mix(c, vec3(0.97, 0.94, 0.86), disc * smoothstep(0.5, 0.8, dark));
			c += vec3(0.35, 0.33, 0.50) * exp(-a * 7.0) * 0.35 * smoothstep(0.5, 0.9, dark);
		} else {
			c += low * exp(-a * 4.0) * 0.30 * (1.0 - dark);
			c = mix(c, vec3(1.0, 0.93, 0.76), 1.0 - smoothstep(0.060, 0.066, a));
		}
		// Clouds in three flat tones, with the light on the side where the sun is.
		vec2 p = d.xz / (d.y + 0.11) * 0.46 + vec2(TIME * 0.006, TIME * 0.002);
		float edge = 1.0 - cover;
		float n = cloud(p);
		float body = smoothstep(edge, edge + 0.025, n);
		float lit = smoothstep(-0.015, 0.03, n - cloud(p + normalize(sun_way.xz + 0.001) * 0.16));
		vec3 white = mix(vec3(1.0, 0.95, 0.90), vec3(0.42, 0.38, 0.60), dark);
		vec3 shade_ = mix(mix(low, top, 0.55), white, 0.22);
		vec3 tone = mix(shade_, mix(low, white, 0.72), lit);
		c = mix(c, tone, body * 0.88 * smoothstep(0.004, 0.05, h));
	}
	COLOR = c;
}
