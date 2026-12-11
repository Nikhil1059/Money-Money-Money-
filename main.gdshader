shader_type canvas_item;

void fragment(){
	vec4 tex = texture(TEXTURE, UV);
	
	if (tex.a > 0.1 && tex.r > 0.85&& tex.g > 0.85 && tex.b > 0.85) {
		tex.rgb = vec3(0.08, 0.08, 0.08);
	}
	COLOR = tex;
}