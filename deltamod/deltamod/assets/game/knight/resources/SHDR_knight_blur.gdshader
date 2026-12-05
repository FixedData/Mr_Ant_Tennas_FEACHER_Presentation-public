shader_type canvas_item;

uniform sampler2D screen_texture: hint_screen_texture;

uniform int count = 4;
uniform float spacing = 0.1;
uniform float speed = 1.0;
uniform float fade_curve = 0.25;
uniform float quant_step = 12;

uniform float u_mix = 1.0;

void fragment() 
{
	
	vec2 texel = 1.0 / vec2(640.0, 640.0);
	float div = 1.0;
	
	vec4 tex = texture(screen_texture, SCREEN_UV);
	
	for(int i = 0; i < count; i++) 
	{
		float fracted_time = fract(TIME * speed - (float(i) / float(count)));
		
		//quanitze for retros wooohoo
		
		fracted_time = floor(fracted_time * quant_step ) / quant_step;
		
		
		vec2 uv = SCREEN_UV - vec2(0.5);
		
		uv /= vec2(1.0 + (fracted_time * spacing));
		
		uv += vec2(0.5);
		
		float i_float = float(i);
		
		vec4 reverb_tex = texture(screen_texture, uv);
		
		float _in = smoothstep(0.0, 1.0 * fade_curve, fracted_time);
		float _out = 1.0 - smoothstep(1.0 * fade_curve, 1.0, fracted_time);
		
		float reverb_alpha = _in * _out;
		
		
		tex += reverb_tex * reverb_alpha;
		div += reverb_alpha;
	}
	
	tex.rgb /= vec3(div);
	COLOR = mix(texture(screen_texture, SCREEN_UV), tex, u_mix);
}
