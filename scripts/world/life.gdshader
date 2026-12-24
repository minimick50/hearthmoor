shader_type spatial;
// Small things out of doors, each kind in one go: 0 puddles, 1 footprints, 2 butterflies, 3 fireflies. One shader, so that there is only one to get ready.
// INSTANCE_CUSTOM: puddles (seed, -, -, -), footprints (when, which foot, how dark, -), butterflies and fireflies (seed, seed, hue, -).
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform int kind = 0;
uniform float much = 0.0;
uniform float falling = 0.0;
uniform float now = 0.0;
uniform vec3 sky : source_color = vec3(0.5, 0.5, 0.7);
uniform vec3 light : source_color = vec3(1.0);
varying vec4 own;
varying float gone;

void vertex() {
	own = INSTANCE_CUSTOM;
	gone = 0.0;
	if (kind == 0) {
		VERTEX.xz *= 0.35 + 0.65 * much;
		gone = much <= 0.02 ? 1.0 : 0.0;
	} else if (kind == 1) {
		gone = clamp(mod(now - own.r + 512.0, 512.0) / 22.0, 0.0, 1.0);
	} else if (kind == 2) {
		float t = TIME * 0.55 + own.r * 90.0;
		float flap = sin(TIME * (15.0 + 8.0 * own.g) + own.r * 50.0);
		// Now and then one sits down.
		float up = smoothstep(-0.55, -0.15, sin(t * 0.37 + own.g * 20.0));
		VERTEX.y += abs(VERTEX.x) * mix(1.6, flap * 1.1, up);
		VERTEX.x *= mix(0.35, 0.72 + 0.28 * abs(flap), up);
		float turn = t * 1.4 + sin(t * 2.3) * 1.2;
		VERTEX.xz = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * VERTEX.xz;
		VERTEX += vec3(sin(t) * 1.5 + sin(t * 2.7) * 0.4, 0.12 + up * (0.55 + 0.35 * sin(t * 3.1) + 0.12 * sin(TIME * 5.0 + own.r * 9.0)), cos(t * 0.8) * 1.4);
		gone = own.g > much ? 1.0 : 0.0;
	} else {
		float t = TIME * 0.35 + own.r * 90.0;
		vec3 at = vec3(sin(t) * 1.3 + sin(t * 2.3) * 0.5, 0.45 + 0.4 * sin(t * 1.7 + own.g * 6.0), cos(t * 0.9) * 1.3);
		vec3 right = (INV_VIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz;
		vec3 high = (INV_VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		VERTEX = at + right * VERTEX.x + high * VERTEX.z;
		gone = own.g > much ? 1.0 : 0.0;
	}
	if (kind < 2) {
		// The ground is not as smooth as the sums say. A little nearer to the lens, and it is on top of the bumps without looking any different.
		vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		at += normalize(CAMERA_POSITION_WORLD - at) * 0.22;
		VERTEX = (inverse(MODEL_MATRIX) * vec4(at, 1.0)).xyz;
	}
	if (gone >= 1.0) VERTEX.y -= 500.0;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	if (kind == 0) {
		float a = atan(p.y, p.x);
		float edge = 0.80 + 0.10 * sin(a * 3.0 + own.r * 30.0) + 0.07 * sin(a * 5.0 - own.r * 50.0);
		float in_it = 1.0 - smoothstep(edge - 0.035, edge, d);
		// The sky in it, broken up by the drops that are still coming.
		float ring = 0.0;
		for (int i = 0; i < 3; i++) {
			float k = float(i);
			float age = fract(TIME * 0.9 + own.r * 7.0 + k * 0.37);
			vec2 q = vec2(sin(own.r * 40.0 + k * 2.1 + floor(TIME * 0.9 + own.r * 7.0 + k * 0.37)), cos(own.r * 25.0 + k * 4.7)) * 0.42;
			float r = abs(length(p - q) - age * 0.42);
			ring += (1.0 - smoothstep(0.0, 0.05, r)) * (1.0 - age);
		}
		// Dark at the edge, where the stones show through, and two streaks of sky across it.
		float across = p.x * 0.6 + p.y + 0.08 * sin(p.x * 7.0 + own.r * 20.0);
		float shine = (1.0 - smoothstep(0.05, 0.08, abs(across - 0.10))) + (1.0 - smoothstep(0.02, 0.05, abs(across + 0.16)));
		vec3 deep = sky * vec3(0.44, 0.52, 0.72);
		ALBEDO = mix(deep, sky * vec3(0.95, 1.0, 1.12), clamp(shine, 0.0, 1.0) * 0.55 + smoothstep(edge - 0.10, edge - 0.04, d) * 0.22) + vec3(ring * falling * 0.45);
		ALPHA = in_it * mix(0.72, 0.86, clamp(shine, 0.0, 1.0)) * smoothstep(0.02, 0.25, much);
	} else if (kind == 1) {
		vec2 q = vec2(p.x * 1.0, p.y);
		float toe = length(vec2(q.x * 1.5, (q.y + 0.32) * 1.25));
		float heel = length(vec2(q.x * 1.9, (q.y - 0.55) * 1.9));
		float mark = max(1.0 - smoothstep(0.62, 0.78, toe), 1.0 - smoothstep(0.55, 0.72, heel));
		ALBEDO = light * own.b * vec3(0.55, 0.50, 0.62);
		ALPHA = mark * 0.55 * (1.0 - gone) * smoothstep(0.0, 0.03, gone + 0.02);
	} else if (kind == 2) {
		// A wing: rounder in front, notched behind, with a dark hem and a spot.
		vec2 w = vec2(abs(p.x), p.y);
		float front = length((w - vec2(0.50, -0.28)) * vec2(1.05, 1.25));
		float back = length((w - vec2(0.36, 0.40)) * vec2(1.6, 1.6));
		float wing = min(front - 0.52, back - 0.52);
		vec3 c = own.b < 0.25 ? vec3(0.98, 0.86, 0.36) : (own.b < 0.5 ? vec3(0.96, 0.96, 0.92) : (own.b < 0.75 ? vec3(0.93, 0.50, 0.24) : vec3(0.52, 0.62, 0.94)));
		c = mix(c, vec3(0.16, 0.10, 0.18), smoothstep(-0.14, -0.06, wing));
		c = mix(c, vec3(0.16, 0.10, 0.18), 1.0 - smoothstep(0.07, 0.11, length(w - vec2(0.58, -0.30))));
		if (w.x < 0.06 && abs(p.y) < 0.55) { wing = -1.0; c = vec3(0.14, 0.10, 0.14); }
		ALBEDO = c * light;
		ALPHA = 1.0 - step(0.0, wing);
	} else {
		float beat = smoothstep(0.35, 0.95, sin(TIME * (0.9 + own.g) + own.r * 60.0));
		float core = 1.0 - smoothstep(0.10, 0.20, d);
		float halo = pow(max(0.0, 1.0 - d), 2.4) * 0.55;
		ALBEDO = mix(vec3(0.72, 0.95, 0.30), vec3(1.0, 1.0, 0.80), core);
		ALPHA = clamp(core + halo, 0.0, 1.0) * beat;
	}
}
