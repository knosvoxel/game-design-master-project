shader_type spatial;

uniform float water_speed = 0.01;

uniform sampler2D water_noise : repeat_enable;
uniform sampler2D water_noise_2 : repeat_enable;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 water_noise_tex = texture(water_noise, UV + TIME * water_speed);
	vec4 water_noise_tex_2 = texture(water_noise_2, UV - TIME * water_speed);
	
	vec4 water_noise_final = (water_noise_tex + water_noise_tex_2) / 2.;
	
	ALBEDO = water_noise_final.rgb;
	ALPHA = water_noise_final.a;
}
