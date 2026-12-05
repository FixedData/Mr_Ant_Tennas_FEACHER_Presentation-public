shader_type canvas_item;


void fragment() {
	float snap = float(textureSize(TEXTURE, 0).x);
	vec2 add = floor(vec2(sin(UV.x + TIME * 0.5) * 0.025 - 0.025, 0.0) * snap) / snap;
	COLOR = texture(TEXTURE, UV + add);
}
