shader_type canvas_item;

uniform vec3 grad : source_color;
uniform float gradient_offset = 1.5;

uniform int line_count = 1;
uniform float line_spacing = 0;
uniform float line_size;
uniform vec2 label_size;

varying vec2 vert;


void vertex() 
{
	vert = VERTEX;
}

void fragment() {
	
	if (COLOR.rgb == vec3(0.0)) //this is hacky but it essenitally will just replace blacks with a gradient
	{
		//AND BECAUSE LABEL UV STUFF IS HORRID THIS IS MY FIX FOR MULTILINE
		//float uv = fract(vert.y / ((label_size.y / float(line_count)))); //nvm i quit
		
		float uv = vert.y / label_size.y;
		COLOR.rgb = mix(vec3(1.0), grad, uv * gradient_offset);
	}
}
