shader_type spatial;
// Rain, snow and blown dust: one mesh of small strips that falls round the player for ever.
// Each strip has its own place in a box (UV2 and COLOR.r), and a corner (UV). The box is wrapped round the player, so walking does not drag it along.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 at = vec3(0.0);
uniform vec3 blow = vec3(1.2, -15.0, 0.6);
uniform vec3 colour = vec3(0.80, 0.82, 1.0);
uniform float how_much = 0.0;
uniform float thick = 0.012;
uniform float tall = 0.55;
uniform float sway = 0.0;
const vec3 BOX = vec3(24.0, 13.0, 24.0);

void vertex() {
	vec3 own = vec3(UV2.x, COLOR.r, UV2.y);
	float mine = 0.8 + 0.4 * COLOR.g;
	vec3 p = own * BOX + blow * mine * TIME;
	p.x += sin(TIME * 1.3 + COLOR.b * 40.0) * sway;
	p.z += cos(TIME * 1.1 + COLOR.g * 40.0) * sway;
	vec3 low = at - BOX * 0.5 + vec3(0.0, BOX.y * 0.42, 0.0);
	p = low + mod(p - low, BOX);
	vec3 along = normalize(blow);
	vec3 side = normalize(cross(along, INV_VIEW_MATRIX[2].xyz));
	if (COLOR.b > how_much) p = at + vec3(0.0, -500.0, 0.0);
	VERTEX = p + side * (UV.x - 0.5) * thick * mine + along * (UV.y - 0.5) * tall * mine;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	ALBEDO = colour;
	ALPHA = 0.72 * (1.0 - abs(UV.y - 0.5) * 1.6) * (1.0 - abs(UV.x - 0.5) * 1.2);
}
