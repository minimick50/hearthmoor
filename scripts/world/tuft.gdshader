shader_type spatial;
// Heather, ferns, flowers and other small plants. They lean with the grass, and the ink leaves them alone: it would only scribble over them.
// How far a corner is above the plant's own root is in UV.y, upside down.
render_mode cull_disabled, vertex_lighting, specular_disabled, shadows_disabled;
uniform vec3 tint = vec3(1.0);
uniform float wind = 1.0;

varying vec3 spot;
varying float root;

void vertex() {
	float up = max(0.0, 1.0 - UV.y);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	root = w.y - up;
	float gust = sin(TIME * 0.9 + w.x * 0.22 + w.z * 0.31) * 0.6 + sin(TIME * 2.3 + w.x * 0.9 - w.z * 0.6) * 0.4;
	vec3 turned = transpose(mat3(MODEL_MATRIX)) * vec3(0.9 * gust * wind, 0.0, 0.35 * gust * wind);
	VERTEX.xz += turned.xz * up * up * 0.32;
	float facing = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	COLOR.rgb *= mix(vec3(0.86, 0.90, 0.98), vec3(1.04, 1.03, 1.0), clamp(facing * 0.5 + 0.5, 0.0, 1.0));
	NORMAL = normalize(transpose(mat3(MODEL_MATRIX)) * vec3(0.0, 1.0, 0.0));
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	ALBEDO = COLOR.rgb * tint;
	// As far away as the ground behind it, like the grass.
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 ray = spot - eye;
	float t = ray.y < -0.001 ? clamp((root + 0.02 - eye.y) / ray.y, 1.0, 1.25) : 1.0;
	vec4 p = PROJECTION_MATRIX * VIEW_MATRIX * vec4(eye + ray * t * 0.9985, 1.0);
	DEPTH = p.z / p.w * 0.5 + 0.5;
}
