shader_type spatial;
// Falling water: long white threads that run down the sheet, thicker towards the foot, and the foam that boils up where it lands.
render_mode unshaded, cull_disabled;
uniform vec3 tone = vec3(1.0);       // the light of the hour
varying vec3 at;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	at = VERTEX;
	if (COLOR.r > 0.5) VERTEX.y += 0.10 * sin(TIME * 3.1 + at.x * 5.0 + at.z * 3.0) + 0.05 * sin(TIME * 5.3 - at.x * 7.0);
	else VERTEX.z += 0.05 * sin(TIME * 7.0 + at.y * 2.2 + at.x * 2.6);
}

void fragment() {
	vec3 c;
	if (COLOR.r > 0.5) {
		c = mix(vec3(0.62, 0.80, 0.84), vec3(0.93, 0.98, 0.99), smoothstep(-0.32, 0.02, at.y + 0.22 * noise(at.xz * 3.0 + vec2(0.0, TIME * 1.4))));
	} else {
		// How far along the water has come: forward over the lip, and then down.
		float run = at.y - at.z;
		float wide = noise(vec2(at.x * 2.4, run * 0.30 + TIME * 1.5));
		float thin = noise(vec2(at.x * 7.5 + 4.0, run * 0.55 + TIME * 2.6));
		float white = 0.58 * wide + 0.42 * thin + 0.16 * smoothstep(3.0, -0.4, at.y);
		c = mix(vec3(0.24, 0.50, 0.58), vec3(0.50, 0.74, 0.80), smoothstep(0.22, 0.46, white));
		c = mix(c, vec3(0.92, 0.98, 0.99), smoothstep(0.50, 0.70, white));
	}
	ALBEDO = c * tone;
}
