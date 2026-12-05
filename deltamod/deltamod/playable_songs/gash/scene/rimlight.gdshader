shader_type canvas_item;

uniform vec4 modulate : source_color;

uniform vec4 rim_color : source_color = vec4(0.45, 0.85, 1.0, 1.0);
uniform float rim_strength : hint_range(0.0, 2.0) = 1.0;
uniform int rim_width : hint_range(1, 4) = 1;
uniform vec2 light_direction = vec2(-0.5, -0.5);
uniform float threshold : hint_range(0.0, 1.0) = 0.0;

varying vec4 modu;

void vertex()
{
	modu = COLOR;
}

void fragment() 
{
	vec4 tex = texture(TEXTURE, UV);
	
	float rim_to_float = float(rim_width);
	
	float left_a = texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x * rim_to_float, 0.0)).a;
	float right_a = texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x * rim_to_float, 0.0)).a;
	float up_a = texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y * rim_to_float)).a;
	float down_a = texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y * rim_to_float)).a;
	
	vec2 normal = vec2(left_a - right_a, up_a - down_a);
	float normal_length = length(normal);
	
	if (normal_length > 0.001) 
	{
		normal /= normal_length;
	}
	
	vec2 light_dir = normalize(light_direction);
	float lighting = max(dot(normal, light_dir), 0.0);
	
	float edge = tex.a * (1.0 - min(min(left_a, right_a), min(up_a, down_a)));
	
	float rim = edge * lighting * rim_strength;
	
	COLOR = vec4(mix(tex.rgb * modulate.rgb, rim_color.rgb, clamp(rim * rim_color.a, 0.0, 1.0)), tex.a) * modu;
}