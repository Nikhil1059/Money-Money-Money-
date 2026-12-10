shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float blur_radius : hint_range(0.0, 8.0) = 3.0;
uniform vec4 tint_color : source_color = vec4(0.05, 0.07, 0.10, 0.45);

void fragment(){
	vec2 step_y = vec2(0.0, SCREEN_PIXEL_SIZE.y * blur_radius);
	vec4 col = texture(screen_texture, SCREEN_UV) * 0.227027;
	col += texture(screen_texture, SCREEN_UV + step_y * 1.384615) * 0.316216;
	col += texture(screen_texture, SCREEN_UV - step_y * 1.384615) * 0.316216;
	col += texture(screen_texture, SCREEN_UV + step_y * 3.230769) * 0.070270;
	col += texture(screen_texture, SCREEN_UV - step_y * 3.230769) * 0.070270;
	COLOR = mix(col, vec4(tint_color.rgb, 1.0), tint_color.a);

}