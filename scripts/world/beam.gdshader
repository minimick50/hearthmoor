shader_type spatial;
// Daylight coming down a hole. Strongest on the floor, gone by the time it reaches the roof, and there is dust in it.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
varying float up;
varying vec3 at;
void vertex() { up = VERTEX.y; at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float side = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float dust = 0.86 + 0.14 * sin(at.x * 9.0 + at.y * 2.2 - TIME * 0.6) * sin(at.z * 7.0 - at.y * 3.1 + TIME * 0.4);
	ALBEDO = vec3(1.0, 0.93, 0.74);
	ALPHA = clamp((1.0 - smoothstep(0.2, 4.6, up)) * smoothstep(0.05, 0.75, side) * 0.34 * dust, 0.0, 1.0);
}
