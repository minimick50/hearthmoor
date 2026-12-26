shader_type spatial;
// Sea and rivers: shallow water is green and clear, deep water is dark, and foam washes in and out along the shore.
render_mode unshaded, cull_disabled;
uniform sampler2D shore : filter_linear, repeat_disable;
uniform sampler2D shore_wide : filter_linear, repeat_disable;
uniform sampler2D tint : filter_linear, repeat_disable, hint_default_transparent;    // water with a colour of its own
uniform vec2 map_size = vec2(256.0, 128.0);
uniform vec2 origin = vec2(0.0);    // where the two pictures start on the map
uniform float bright = 1.0;
uniform vec3 deep = vec3(0.110, 0.255, 0.385);
uniform vec3 shallow = vec3(0.255, 0.500, 0.520);
uniform vec3 foam = vec3(0.84, 0.92, 0.93);
uniform vec3 tone = vec3(1.0);       // the light of the hour
varying vec3 world_pos;

void vertex() { world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
// Two layers of drifting noise folded over each other. The folds are the bright wavering lines on the water.
float ripple(vec2 p, float t) {
	p += 0.6 * vec2(noise(p * 0.7 + t * 0.3), noise(p * 0.7 - t * 0.25 + 9.0));
	return 1.0 - abs(noise(p + vec2(t * 0.35, t * 0.2)) + noise(p * 1.7 - vec2(t * 0.25, t * 0.4)) - 1.0) * 2.0;
}

void fragment() {
	vec2 w = world_pos.xz - origin;
	vec2 s = vec2(texture(shore, w / map_size).r, texture(shore_wide, w / map_size).r);
	// Past the edge of the map there is only sea. It gets deep slowly, so that nobody can see where the map stops.
	float past = length(max(max(-w, w - map_size), vec2(0.0)));
	s *= vec2(1.0 - smoothstep(0.0, 1.5, past), 1.0 - smoothstep(0.0, 16.0, past));
	float near = 1.0 - clamp(length(world_pos - CAMERA_POSITION_WORLD) / 55.0, 0.0, 1.0);
	float depth = smoothstep(0.02, 0.55, s.y);
	float swell = sin(w.x * 0.33 + TIME * 0.6 + sin(w.y * 0.22) * 1.6) * 0.5 + sin(w.y * 0.42 - TIME * 0.45 + sin(w.x * 0.3)) * 0.5;
	vec4 own = texture(tint, w / map_size);
	vec3 c = (mix(deep, shallow, depth) * (1.0 - own.a) + own.rgb * mix(0.50, 0.88, depth)) * (1.0 + 0.07 * swell);
	float r = ripple(vec2(w.x * 0.9, w.y * 1.35), TIME);
	c += vec3(0.13, 0.16, 0.16) * bright * smoothstep(0.86, 0.98, r) * near * (0.45 + 0.55 * depth);
	c -= vec3(0.03, 0.03, 0.02) * smoothstep(0.35, 0.0, r) * near;
	// The shallows: paler and clearer the nearer the land, with lines of foam that run up to it one after another, and fall to pieces on the way.
	float rag = (noise(w * 2.6 + TIME * 0.15) - 0.5) * 0.22 + (noise(w * 6.0) - 0.5) * 0.10;
	float k = s.x + rag * 0.6;
	float f = 0.0;
	if (k > 0.12) {
		float in_ = smoothstep(0.22, 0.80, k);
		c = mix(c, mix(shallow, foam, 0.46) * (1.0 + 0.10 * (r - 0.5)), in_ * 0.86);
		float run = k * 4.2 - TIME * 0.20 + noise(w * 0.55) * 1.3;
		float ph = fract(run);
		float crest = smoothstep(0.0, 0.07, ph) * (1.0 - smoothstep(0.10, 0.42, ph)) * smoothstep(0.16, 0.42, k);
		float torn = smoothstep(0.30, 0.62, noise(w * 3.4 + vec2(TIME * 0.12, -TIME * 0.09)) + 0.35 * noise(w * 9.0) - 0.45 * smoothstep(0.10, 0.42, ph));
		float lace = smoothstep(0.80, 0.96, ripple(w * 1.7 + 5.0, TIME * 0.7)) * in_;
		f = max(crest * torn * 0.90, lace * 0.42);
	}
	ALBEDO = mix(c, foam, clamp(f, 0.0, 0.88)) * tone;
}
