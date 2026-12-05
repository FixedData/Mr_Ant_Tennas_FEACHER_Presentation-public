shader_type canvas_item;

uniform int blend_mode : hint_enum(
	"Normal",
	"Add", 
	"Multiply", 
	"Screen",
	"Darken",
	"Lighten",
	"Difference",
	"Exclusion",
	"Overlay",
	"Hardlight",
	"SoftLight",
	"Colour Dodge",
	"Linear Dodge",
	"Colour Burn",
	"Linear Burn"
	) = 0;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

vec4 add(vec4 base, vec4 blend)
{
	return base + blend;
}

vec4 multiply(vec4 base, vec4 blend)
{
	return base * blend;
}

vec4 screen(vec4 base, vec4 blend)
{
	return 1.0 - (1.0 - base) * (1.0 - blend);
}

vec4 darken(vec4 base, vec4 blend)
{
	return min(base, blend);
}

vec4 lighten(vec4 base, vec4 blend)
{
	return max(base, blend);
}

vec4 difference(vec4 base, vec4 blend)
{
	return abs(base - blend);
}

vec4 exclusion(vec4 base, vec4 blend)
{
	return base + blend - 2.0 * base * blend;
}

vec4 overlay(vec4 base, vec4 blend)
{
	vec4 limit = step(0.5, base);
	return mix(2.0 * base * blend, 1.0 - 2.0 * (1.0 - base) * (1.0 - blend), limit);
}

vec4 hard_light(vec4 base, vec4 blend)
{
	vec4 limit = step(0.5, blend);
	return mix(2.0 * base * blend, 1.0 - 2.0 * (1.0 - base) * (1.0 - blend), limit);
}

vec4 soft_light(vec4 base, vec4 blend)
{
	vec4 limit = step(0.5, blend);
	return mix(2.0 * base * blend + base * base * (1.0 - 2.0 * blend), sqrt(base) * (2.0 * blend - 1.0) + (2.0 * base) * (1.0 - blend), limit);
}

vec4 color_dodge(vec4 base, vec4 blend)
{
	return base / (1.0 - blend);
}

vec4 linear_dodge(vec4 base, vec4 blend)
{
	return base + blend;
}

vec4 color_burn(vec4 base, vec4 blend)
{
	return 1.0 - (1.0 - base) / blend;
}

vec4 linear_burn(vec4 base, vec4 blend)
{
	return base + blend - 1.0;
}

vec4 apply_blending(vec4 src, vec4 blend)
{
	if (blend_mode == 0) return blend;
	else if (blend_mode == 1) return add(src, blend);
	else if (blend_mode == 2) return multiply(src, blend);
	else if (blend_mode == 3) return screen(src, blend);
	else if (blend_mode == 4) return darken(src, blend);
	else if (blend_mode == 5) return lighten(src, blend);
	else if (blend_mode == 6) return difference(src, blend);
	else if (blend_mode == 7) return exclusion(src, blend);
	else if (blend_mode == 8) return overlay(src, blend);
	else if (blend_mode == 9) return hard_light(src, blend);
	else if (blend_mode == 10) return soft_light(src, blend);
	else if (blend_mode == 11) return color_dodge(src, blend);
	else if (blend_mode == 12) return linear_dodge(src, blend);
	else if (blend_mode == 13) return color_burn(src, blend);
	else if (blend_mode == 14) return linear_burn(src, blend);
	
	return blend;
}

void fragment() 
{
	float last_a = COLOR.a;
	vec4 screen_colour = texture(screen_texture, SCREEN_UV);
	COLOR = apply_blending(screen_colour, COLOR);
	COLOR.a = last_a;
}
