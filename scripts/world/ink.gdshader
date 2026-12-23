shader_type spatial;
// Drawn once over the finished picture. Puts an ink line wherever one thing stands in front of another, and deepens the shadows towards heather.
render_mode unshaded, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled;
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D dep : hint_depth_texture, repeat_disable, filter_nearest;
uniform float line = 1.0;
uniform bool smoothing = true;
uniform float split = 0.3;
uniform float far = 30.0;
// Where the mist begins and ends. A thing that has gone into it has no outline either.
uniform vec2 mist = vec2(500.0, 600.0);
uniform vec3 ink = vec3(0.105, 0.065, 0.155);

void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }

// How far away the thing at this dot is. a and b are the two numbers of the inverse projection that matter.
float deep(vec2 uv, float a, float b) { return 1.0 / ((texture(dep, uv).r * 2.0 - 1.0) * a + b); }

float grey(vec3 c) { return dot(c, vec3(0.30, 0.59, 0.11)); }

// Takes the steps out of slanting edges: looks which way an edge runs, and blends along it.
vec3 smoothed(vec2 uv, vec2 dot_) {
	vec3 mid = textureLod(scr, uv, 0.0).rgb;
	float nw = grey(textureLod(scr, uv + vec2(-0.5, -0.5) * dot_, 0.0).rgb);
	float ne = grey(textureLod(scr, uv + vec2(0.5, -0.5) * dot_, 0.0).rgb);
	float sw = grey(textureLod(scr, uv + vec2(-0.5, 0.5) * dot_, 0.0).rgb);
	float se = grey(textureLod(scr, uv + vec2(0.5, 0.5) * dot_, 0.0).rgb);
	float m = grey(mid);
	float lo = min(m, min(min(nw, ne), min(sw, se)));
	float hi = max(m, max(max(nw, ne), max(sw, se)));
	if (hi - lo < max(0.028, hi * 0.095)) return mid;
	vec2 way = vec2(-((nw + ne) - (sw + se)), (nw + sw) - (ne + se));
	float least = 1.0 / (min(abs(way.x), abs(way.y)) + max((nw + ne + sw + se) * 0.03125, 0.0078));
	way = clamp(way * least, vec2(-6.0), vec2(6.0)) * dot_;
	vec3 near = 0.5 * (textureLod(scr, uv - way * 0.1667, 0.0).rgb + textureLod(scr, uv + way * 0.1667, 0.0).rgb);
	vec3 wide = near * 0.5 + 0.25 * (textureLod(scr, uv - way * 0.5, 0.0).rgb + textureLod(scr, uv + way * 0.5, 0.0).rgb);
	float g = grey(wide);
	return (g < lo || g > hi) ? near : wide;
}

void fragment() {
	vec2 one = 1.0 / VIEWPORT_SIZE;
	vec2 px = max(1.0, VIEWPORT_SIZE.y / 760.0) * line * one;
	float a = INV_PROJECTION_MATRIX[2][3];
	float b = INV_PROJECTION_MATRIX[3][3];
	float c = deep(SCREEN_UV, a, b);
	float l = deep(SCREEN_UV - vec2(px.x, 0.0), a, b);
	float r = deep(SCREEN_UV + vec2(px.x, 0.0), a, b);
	float u = deep(SCREEN_UV - vec2(0.0, px.y), a, b);
	float d = deep(SCREEN_UV + vec2(0.0, px.y), a, b);
	// The second difference is nothing on a flat floor, however steeply it runs away, and large at an edge.
	float e = max(abs(l + r - 2.0 * c), abs(u + d - 2.0 * c)) / c;
	float mark = smoothstep(0.013, 0.05, e) * smoothstep(far * 1.7, far * 0.6, c) * (1.0 - smoothstep(mist.x, mist.y, c));
	vec3 col = smoothing ? smoothed(SCREEN_UV, one) : textureLod(scr, SCREEN_UV, 0.0).rgb;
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
