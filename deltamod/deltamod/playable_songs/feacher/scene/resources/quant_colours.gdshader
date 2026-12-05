shader_type canvas_item;

uniform float snap;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
	// Called for every vertex the material is visible on.
}

void fragment() {
	
	vec2 quant_uv = floor(UV * vec2(snap)) / vec2(snap);
	
	//COLOR = texture(TEXTURE, quant_uv) * modulate;
	
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
