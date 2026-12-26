shader_type spatial;
// Grass. It leans in the wind, gets out of the way of whoever walks through it, and shrinks into the ground before it is too far off to see.
render_mode cull_disabled, vertex_lighting, specular_disabled, shadows_disabled;
uniform vec3 at = vec3(0.0);
uniform float wind = 1.0;
uniform float reach = 21.0;
#include "land.gdshaderinc"

varying vec3 spot;
varying float near_;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float up = VERTEX.y;
	float d = distance(w.xz, at.xz);
	float tall = 1.0 - smoothstep(reach - 5.0, reach, d);
	VERTEX.y *= tall;
	float gust = sin(TIME * 0.9 + w.x * 0.22 + w.z * 0.31) * 0.6 + sin(TIME * 2.3 + w.x * 0.9 - w.z * 0.6) * 0.4;
	vec2 lean = vec2(0.9, 0.35) * gust * 0.30 * wind;
	float close = 1.0 - smoothstep(0.25, 1.0, d);
	lean += normalize(w.xz - at.xz + 0.001) * close * 1.6;
	// The way it leans is the same whichever way the tuft was turned.
	vec3 turned = (transpose(mat3(MODEL_MATRIX)) * vec3(lean.x, 0.0, lean.y));
	VERTEX.xz += turned.xz * up * up * 0.9;
	VERTEX.y -= close * up * 0.45;
	NORMAL = normalize(transpose(mat3(MODEL_MATRIX)) * vec3(0.0, 1.0, 0.0));
	COLOR.rgb = mix(COLOR.rgb * 0.96, mix(COLOR.rgb * 1.40, INSTANCE_CUSTOM.rgb * 1.12, INSTANCE_CUSTOM.a), up);
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// What is trodden down lies along the ground.
	float hill = (lie(spot.xz, w.y) - lie(w.xz, w.y)) * close * up;
	spot.y += hill;
	VERTEX.y += hill / max(length(MODEL_MATRIX[1].xyz), 0.01);
	near_ = nearness(spot, CAMERA_POSITION_WORLD, w.y);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	vec3 eye = CAMERA_POSITION_WORLD;
	vec4 p = PROJECTION_MATRIX * VIEW_MATRIX * vec4(eye + (spot - eye) * 0.995 / near_, 1.0);
	DEPTH = p.z / p.w * 0.5 + 0.5;
}
