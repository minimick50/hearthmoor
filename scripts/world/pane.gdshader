shader_type spatial;
// Window glass. By day it reflects a little sky, and after dark most windows are lit from inside, each a little differently.
render_mode unshaded, cull_disabled;
uniform float dark = 0.0;

void fragment() {
	// The alpha of the colour says how bright this window's lamp is, and nought means that nobody is up.
	float on = smoothstep(0.30 + 0.35 * fract(COLOR.a * 7.3), 0.75 + 0.2 * fract(COLOR.a * 3.1), dark) * step(0.25, COLOR.a);
	vec3 day = COLOR.rgb * mix(vec3(1.0), vec3(0.42, 0.38, 0.62), dark);
	ALBEDO = mix(day, mix(vec3(1.0, 0.52, 0.20), vec3(1.0, 0.76, 0.38), COLOR.a) * (0.55 + 0.45 * COLOR.a), on);
}
