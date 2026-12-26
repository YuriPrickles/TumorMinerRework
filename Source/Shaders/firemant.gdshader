shader_type canvas_item;

#include "res://Source/Shaders/hit_flash.gdshaderinc"
// 2D Random
float random (in vec2 st) {
	return fract(sin(dot(st.xy,
						 vec2(12.9898,78.233)))
				 * 43758.5453123);
}

// 2D Noise based on Morgan McGuire @morgan3d
// https://www.shadertoy.com/view/4dS3Wd
float noise (in vec2 st) {
	vec2 i = floor(st);
	vec2 f = fract(st);

	// Four corners in 2D of a tile
	float a = random(i);
	float b = random(i + vec2(1.0, 0.));
	float c = random(i + vec2(0.0, 1.));
	float d = random(i + vec2(1.0, 1.));

	// Smooth Interpolation

	// Cubic Hermine Curve.  Same as SmoothStep()
	vec2 u = f*f*(3.0-2.0*f);
	// u = smoothstep(0.,1.,f);
	// f*f*f*(f*(f*6.-15.)+10.)

	// Mix 4 coorners percentages
	return mix(a, b, u.x) +
			(c - a)* u.y * (1.0 - u.x) +
			(d - b) * u.x * u.y;
}
void vertex() {
	//if (!active) {
	//	VERTEX += vec2(cos(TIME)*10.0, sin(TIME)*2.0);
	//}
}
void fragment() {
	if (active)
		{ COLOR = get_flash_color(TEXTURE, UV); }
	else {
		if (COLOR.a > 0.0 &&
		COLOR.b == 1.0 &&
		COLOR.r == 1.0 &&
		COLOR.g == 1.0)
		{
			COLOR = vec4(
				vec3(mod(
						noise(
							(3.0 *(TIME)) + 
							(UV * noise(UV) * 32.0)),
						32
						)
					),
				1);
			COLOR.r += 1.0;
			COLOR.g += 0.4;
			COLOR.b += 0.0;
			COLOR -= 0.5;
			COLOR.a = 1.0;
		}
	}
}
