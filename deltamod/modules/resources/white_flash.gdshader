shader_type canvas_item;

uniform vec3 flash_colour : source_color = vec3(1.0);
//uniform bool do_flash = false;
uniform float blending : hint_range(0.0, 1.0, 0.01) = 0.0;

void fragment()
{
	COLOR.rgb = mix(COLOR.rgb, flash_colour.rgb, blending);
}