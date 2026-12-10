shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float blur_amount : hint_range(0.0, 10) = 4.0;
uniform vec4 tint_color : source_color = vec4(0.06, 0.07, 0.09, 0.42);

void fragment(){
	vec2 pixel_size = SCREEN_PIXEL_SIZE * blur_amount;
	vec4 col = vec4(0.0);
	float total = 0.0;
	
	for (float x = -2.0; x <= 2.0; x += 1.0) {
		for (float y = -2.0; y <= 2.0; y += 1.0) {
			float weight = 1.0 - (length(vec2(x,y)) / 3.5);
			col += texture(screen_texture, SCREEN_UV + vec2(x, y) * pixel_size) * weight;
			total += weight;
		}
	}
	
	vec4 blurred = col / total;
	COLOR = mix(blurred, vec4(tint_color.rgb, 1.0), tint_color.a);
}