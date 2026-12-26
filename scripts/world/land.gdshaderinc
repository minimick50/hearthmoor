// The shape of the land, for grass and small plants. They say that they are as far away as the ground or the water behind them.
// The ink then finds no edge in them, and does not scribble all over the meadow.
uniform sampler2D land : filter_linear, repeat_disable;
uniform vec2 land_size = vec2(1.0);

// How high the ground or the water is. Under the ground there is no picture of it, so there it is as high as the plant's root.
float lie(vec2 p, float root) { return p.y > land_size.y - 1.0 ? root : max(textureLod(land, (p + 0.5) / land_size, 0.0).r, -0.32); }

// How many times further away than the plant the ground behind it is, turned upside down so that it runs evenly along a leaf.
float nearness(vec3 p, vec3 eye, float root) {
	vec3 ray = p - eye;
	float l = max(length(ray.xz), 0.05);
	vec2 way = ray.xz / l;
	float fall = max(-ray.y / l, 0.04);
	float go = 0.0;
	for (int i = 0; i < 5; i++) {
		vec2 q = p.xz + way * go;
		float here = lie(q, root);
		float rise = (lie(q + way * 0.4, root) - here) / 0.4;
		go = clamp(go + clamp((p.y - fall * go - here) / max(fall + rise, 0.08), -4.0, 6.0), 0.0, 40.0);
	}
	return l / (l + go);
}
