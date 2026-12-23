shader_type spatial;
// Flames. They lean and lick, each fire in its own time, and shine by themselves.
render_mode unshaded, cull_disabled;

void vertex() {
	float own = MODEL_MATRIX[3].x * 1.7 + MODEL_MATRIX[3].z * 2.3;
	float t = TIME + own;
	float y = VERTEX.y;
	float up = 0.030 + 0.020 * clamp(y, 0.0, 2.0);
	VERTEX.x += (sin(t * 6.3 + y * 7.0 + VERTEX.z * 5.0) + 0.6 * sin(t * 11.0 - y * 11.0)) * up;
	VERTEX.z += (cos(t * 5.1 + y * 6.0 + VERTEX.x * 5.0) + 0.6 * sin(t * 9.0 - y * 12.0 + 1.0)) * up;
	VERTEX.y += sin(t * 8.0 + VERTEX.x * 9.0 + VERTEX.z * 7.0) * 0.035;
}

void fragment() {
	float beat = 0.95 + 0.05 * sin(TIME * 9.0 + COLOR.g * 6.0);
	ALBEDO = COLOR.rgb * beat;
}
