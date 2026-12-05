
shader_type canvas_item;

uniform float strength = 1.0;
uniform float radius = 4.0;

varying vec4 modulate;

void vertex()
{
	modulate = COLOR;
}

void fragment() 
{
	float bloom_acc = 0.0;
	
	for (float x = -radius; x <= radius; x += 1.0) 
	{
		for (float y = -radius; y <= radius; y += 1.0) 
		{
			vec2 offset = vec2(x, y) * TEXTURE_PIXEL_SIZE;
			
			float alpha = texture(TEXTURE, UV + offset).a;
			
			bloom_acc = max(bloom_acc, alpha * (1.0 - smoothstep(0.0, radius, length(vec2(x, y)))));
		}
	}
	
	bloom_acc *= strength;
	
	if (bloom_acc < 0.2)
	{
		discard;
	}
	
	vec3 glow = vec3(1.0) * bloom_acc;
	
	float alpha = max(COLOR.a, bloom_acc);
	
	COLOR.rgb = mix(glow, COLOR.rgb, COLOR.a);
	COLOR.a = alpha;
	COLOR *= modulate;
}