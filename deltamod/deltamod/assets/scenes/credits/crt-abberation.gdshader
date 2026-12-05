shader_type canvas_item;
uniform sampler2D screen_tex: hint_screen_texture, filter_linear;

uniform float abber_offset_x;
uniform float abber_offset_y;

void fragment() {
	// abberation
	float r = texture(screen_tex, SCREEN_UV + vec2(abber_offset_x * SCREEN_PIXEL_SIZE.x, abber_offset_y * SCREEN_PIXEL_SIZE.y)).r;
	float g = texture(screen_tex, SCREEN_UV).g;
	float b = texture(screen_tex, SCREEN_UV + vec2(-abber_offset_x * SCREEN_PIXEL_SIZE.x, -abber_offset_y * SCREEN_PIXEL_SIZE.y)).b;
	vec4 abberation_color = vec4(r, g, b, texture(screen_tex, SCREEN_UV).a);
	
	// vignette
	float dist = distance(vec2(0.5, 0.5), UV);
	vec4 vignette_color = vec4(mix(abberation_color.rgb, vec3(0.0, 0.0, 0.0), pow(dist, 2.0)), 1.0);
	
	// cool crt thing

	COLOR = vignette_color;
}