shader_type canvas_item;

uniform int count = 4;
uniform float spacing = 0.1;
uniform float speed = 1.0;
uniform float fade_curve = 0.25;
uniform float quant_step = 12;

varying vec4 modulate;

void vertex()
{
	modulate = COLOR;
}

void fragment() {
	
	float div = 1.0;
	
	for(int i = 0; i < count; i++) 
	{
		float fracted_time = fract(TIME * speed - (float(i) / float(count)));
		
		//quanitze for retros wooohoo
		
		fracted_time = floor(fracted_time * quant_step ) / quant_step;
		
		
		vec2 uv = UV - vec2(0.5);
		
		uv /= vec2(1.0 + (fracted_time * spacing));
		
		uv += vec2(0.5);
		
		vec4 reverb_tex = texture(TEXTURE, uv) * modulate;
		
		float _in = smoothstep(0.0, 1.0 * fade_curve, fracted_time);
		float _out = 1.0 - smoothstep(1.0 * fade_curve, 1.0, fracted_time);
		
		float reverb_alpha = _in * _out;
		
		COLOR += reverb_tex * reverb_alpha;
		div += reverb_alpha;
	}
	
	COLOR.rgb /= vec3(div);
}
