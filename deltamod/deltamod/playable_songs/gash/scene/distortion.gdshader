shader_type canvas_item;
uniform float amp;
uniform float freq;
uniform float speed;

varying vec4 modulate;
void vertex() {
	modulate = COLOR;
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 uv = UV;
	uv.x += sin(uv.y * freq + TIME * speed) * amp;
	COLOR = texture(TEXTURE, uv) * modulate;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
