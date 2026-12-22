shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 world_pos;

void vertex() { world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = floor(world_pos.xz * 6.0) / 6.0;
	float a = sin(p.x * 1.7 + TIME * 0.9 + sin(p.y * 1.3)) + sin(p.y * 2.1 - TIME * 0.7 + sin(p.x * 0.9));
	vec3 deep = vec3(0.17, 0.36, 0.56);
	vec3 light = vec3(0.23, 0.44, 0.64);
	vec3 c = mix(deep, light, smoothstep(-0.6, 1.6, a));
	c = mix(c, vec3(0.40, 0.60, 0.77), step(1.88, a));
	ALBEDO = c;
}
