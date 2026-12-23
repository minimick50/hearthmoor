shader_type canvas_item;
uniform vec2 center;
uniform vec2 span;
uniform float yaw;
uniform bool surface = true;
uniform float coast = 1.0;
uniform vec4 water : source_color;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	vec2 w = vec2(p.x * cos(yaw) + p.y * sin(yaw), -p.x * sin(yaw) + p.y * cos(yaw));
	vec2 uv = center + w * span;
	COLOR = vec4(texture(TEXTURE, uv).rgb, smoothstep(0.0, 0.02, 0.16 - length(max(abs(p) - 0.84, 0.0))));
	if (surface) { if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > coast) COLOR.rgb = water.rgb; }
	else if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) COLOR.rgb = vec3(0.04);
}
