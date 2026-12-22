shader_type spatial;
// Treetops and other leaves: the same as surface.gdshader, but the gaps between the leaves are cut out and the wind moves them.
// Vertex colours carry the paint and the baked shadows; a small grey texture adds the material.
// The texture's layer number travels in the alpha of the vertex colour (layer * 8).
render_mode cull_disabled, vertex_lighting, specular_disabled;
uniform float sway = 0.035;
uniform sampler2DArray layers : filter_linear_mipmap, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform float texture_strength = 1.0;
varying float layer;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float g = max(0.0, VERTEX.y - 0.6) * sway;
	VERTEX.x += sin(TIME * 1.3 + w.x * 0.7 + w.z * 0.5) * g;
	VERTEX.z += cos(TIME * 1.1 + w.z * 0.8) * g * 0.6;
	layer = floor(COLOR.a * 31.875 + 0.5);
	if (layer > 30.5) layer = 0.0; // meshes without a layer of their own
	float up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	COLOR.rgb *= mix(vec3(0.80, 0.84, 0.94), vec3(1.03, 1.02, 1.0), clamp(up * 0.5 + 0.5, 0.0, 1.0));
}

void fragment() {
	vec4 s = texture(layers, vec3(UV, layer));
	if (s.a < 0.45) discard;
	vec3 t = s.rgb * 2.0;
	ALBEDO = COLOR.rgb * tint * mix(vec3(1.0), t, texture_strength);
}
