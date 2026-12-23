shader_type spatial;
// Drawn once over the finished picture. Puts an ink line wherever one thing stands in front of another, and deepens the shadows towards heather.
render_mode unshaded, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled;
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D dep : hint_depth_texture, repeat_disable, filter_nearest;
uniform float line = 1.0;
uniform float split = 0.3;
uniform float far = 30.0;
// Where the mist begins and ends. A thing that has gone into it has no outline either.
uniform vec2 mist = vec2(500.0, 600.0);
uniform vec3 ink = vec3(0.105, 0.065, 0.155);

void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }

float deep(vec2 uv, mat4 inv) {
	vec4 v = inv * vec4(uv * 2.0 - 1.0, texture(dep, uv).r * 2.0 - 1.0, 1.0);
	return -v.z / v.w;
}

void fragment() {
	vec2 px = max(1.0, VIEWPORT_SIZE.y / 760.0) * line / VIEWPORT_SIZE;
	float c = deep(SCREEN_UV, INV_PROJECTION_MATRIX);
	float l = deep(SCREEN_UV - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float r = deep(SCREEN_UV + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float u = deep(SCREEN_UV - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float d = deep(SCREEN_UV + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	// The second difference is nothing on a flat floor, however steeply it runs away, and large at an edge.
	float e = max(abs(l + r - 2.0 * c), abs(u + d - 2.0 * c)) / c;
	float mark = smoothstep(0.013, 0.05, e) * smoothstep(far * 1.7, far * 0.6, c) * (1.0 - smoothstep(mist.x, mist.y, c));
	vec3 col = texture(scr, SCREEN_UV).rgb;
	float g = dot(col, vec3(0.30, 0.55, 0.15));
	// Two dyes: whatever is dim leans to heather, and whatever is bright to firelight.
	vec3 dyed = mix(vec3(0.19, 0.13, 0.31), vec3(1.10, 0.80, 0.50), smoothstep(0.04, 0.80, g)) * (0.30 + 0.86 * g) + col * 0.36;
	col = mix(col, dyed, split * 0.46);
	col = max(col * 1.10, vec3(0.0));
	// Snow and white walls keep their grain: whatever is very bright is pressed together, and never quite reaches white.
	vec3 over = max(col - 0.74, vec3(0.0));
	col = min(col, vec3(0.74)) + 0.24 * (1.0 - exp(-over * 2.6));
	ALBEDO = mix(col, ink, mark * 0.88);
}
