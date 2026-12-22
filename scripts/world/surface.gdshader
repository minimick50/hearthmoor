shader_type spatial;
// Everything solid in the world. Vertex colours carry the paint and the baked shadows; a small grey texture adds the material.
// The texture's layer number travels in the alpha of the vertex colour (layer * 8).
render_mode cull_disabled, vertex_lighting, specular_disabled;
uniform sampler2DArray layers : filter_linear_mipmap, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform float texture_strength = 1.0;
varying float layer;

void vertex() {
	layer = floor(COLOR.a * 31.875 + 0.5);
	if (layer > 30.5) layer = 0.0; // meshes without a layer of their own
	float up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	COLOR.rgb *= mix(vec3(0.80, 0.84, 0.94), vec3(1.03, 1.02, 1.0), clamp(up * 0.5 + 0.5, 0.0, 1.0));
}

void fragment() {
	vec3 t = texture(layers, vec3(UV, layer)).rgb * 2.0;
	ALBEDO = COLOR.rgb * tint * mix(vec3(1.0), t, texture_strength);
}
