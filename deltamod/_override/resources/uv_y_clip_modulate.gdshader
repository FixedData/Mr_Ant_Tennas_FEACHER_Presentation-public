shader_type canvas_item;

uniform float perc : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform bool red = false;

void fragment() 
{
	if (red)
	{
		if (COLOR.rgb != vec3(0.0))
		{
			COLOR.rgb = vec3(1.0, 0.0, 0.0);
		}
		
	}
	else
	if (UV.y > (1.0 - perc))
	{
		COLOR = texture(TEXTURE, UV); // unmodulates the colour
	}
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
