shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

uniform vec3 col_1 : source_color;
uniform vec3 col_2 : source_color;
varying vec4 modulate;

void vertex()
{
	modulate = COLOR;
}

void fragment() 
{
	vec4 tex = texture(screen_texture, SCREEN_UV);
	if (tex.rgb == col_1.rgb)
	{
		COLOR.rgb = col_2.rgb;
	}
	else if (tex.rgb == col_2.rgb)
	{
		COLOR.rgb = col_1.rgb;
		
	}
	COLOR *= modulate;
	
	// Called for every pixel the material is visible on.
}
