

uniform bool active = false;
uniform vec4 tint : source_color = vec4(1., 1., 0., 1);


vec4 get_flash_color(sampler2D tx, vec2 uv) {
	vec4 tint_copy = tint;
	vec4 previous_color = texture(tx, uv);
	
	if (active == true)
	{
		tint_copy.a = previous_color.a;
		return tint_copy;
	}
	return tint_copy;
}
