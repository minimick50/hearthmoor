shader_type spatial;
// Where a raindrop lands: a small ring that opens and goes. Each has its own moment (INSTANCE_CUSTOM.r).
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float how_much = 0.0;
varying float age;

void vertex() {
	age = fract(TIME * 1.5 + INSTANCE_CUSTOM.r);
	VERTEX.xz *= 0.25 + age;
	if (INSTANCE_CUSTOM.g > how_much) VERTEX.y -= 500.0;
}

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float ring = smoothstep(0.66, 0.84, d) * (1.0 - smoothstep(0.90, 1.0, d));
	ALBEDO = vec3(0.86, 0.88, 1.0);
	ALPHA = ring * (1.0 - age) * 0.6;
}
