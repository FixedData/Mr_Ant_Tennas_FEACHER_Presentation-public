shader_type canvas_item;

#include "res://addons/gdanimate/formats/texture_atlas/shaders/base.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

void fragment() 
{
	COLOR.rgb = blend_multiply(COLOR.rgb, texture(screen_texture, SCREEN_UV).rgb);
}