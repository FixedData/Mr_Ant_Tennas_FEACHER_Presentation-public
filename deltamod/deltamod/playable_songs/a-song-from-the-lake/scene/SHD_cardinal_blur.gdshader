shader_type canvas_item;

uniform float blur_radius : hint_range(0.0, 6.0, 0.01);
uniform float horizontal : hint_range(0.0, 6.0, 0.01);
uniform float white_blend : hint_range(0.0, 1.0, 0.01);

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

void fragment() 
{
	vec2 texel = 1.0 / vec2(640.0, 640.0);
	vec4 total_color = vec4(0.0);
	float div = 0.0;
	
	for (float i = -blur_radius; i <= blur_radius; i += 1.0) 
	{
		vec4 tex = texture(screen_texture, SCREEN_UV + vec2(i * horizontal, i * (1.0 - horizontal)) * texel);
		total_color += tex;
		div += tex.a;
	}
	
	total_color.rgb /= vec3(div);
	COLOR = total_color;
	
	COLOR = mix(COLOR, vec4(1.0), white_blend);
	
}


//uniform vec2 texture_size;
//uniform float blur_radius;
//uniform float horizontal;
//
//void main() {
    //vec2 texel = 1.0 / texture_size;
    //
    //vec4 total_color = vec4(0);
    //
//
    //for (float i = -blur_radius; i <= blur_radius; i += 1.0) {
        //total_color += texture2D(gm_BaseTexture, v_vTexcoord + vec2(i * horizontal, i *(1.0-horizontal)) * texel);
    //}
//
//
    //
    //total_color /= 2.0 * blur_radius + 1.0;
    //
    //gl_FragColor = v_vColour * total_color;
//}