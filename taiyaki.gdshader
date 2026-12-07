shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(0.12, 0.14, 0.12, 1.0);
uniform float outline_width : hint_range(0.0, 12.0) = 6.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float max_a = tex.a;

	for (int x = -6; x <= 6; x++) {
		for (int y = -6; y <= 6; y++) {
			vec2 offset = vec2(float(x), float(y)) / 6.0;
			float dist = length(offset);
			if (dist <= 1.0) {
				float sample_a = texture(TEXTURE, UV + offset * TEXTURE_PIXEL_SIZE * outline_width).a;
				max_a = max(max_a, sample_a * (1.0 - dist * 0.15));
			}
		}
	}

	float fill_mask = smoothstep(0.4, 0.65, tex.a);
	float edge_mask = smoothstep(0.35, 0.55, max_a);

	vec3 rgb = mix(outline_color.rgb, tex.rgb, fill_mask);
	COLOR = vec4(rgb, edge_mask);
}