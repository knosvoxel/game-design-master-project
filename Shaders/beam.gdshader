shader_type spatial;
render_mode blend_mix, cull_disabled, world_vertex_coords;

uniform vec4 albedo : source_color;
uniform vec4 dark_albedo : source_color;

uniform float time_scale = 0.5;

uniform vec4 emission : source_color;
uniform vec4 dark_emission : source_color;
uniform float loop_thickness : hint_range(0.0, 0.2, 0.01) = 0.22;
uniform float emission_energy : hint_range(0.0, 100.0, 0.01);

uniform int num_loops : hint_range(0, 25, 1) = 5;

uniform sampler2D noise;
uniform float noise_impact : hint_range(0.0, 1.0, 0.1);
uniform float noise_time_scale = 0.5;
uniform float noise_displacement_scale = 1.0;

void vertex(){
	vec4 noise_tex = texture(noise, UV + TIME * noise_time_scale);
	VERTEX += noise_tex.xyz * noise_displacement_scale;
	
}

void fragment() {
	vec4 noise_tex = texture(noise, UV + TIME * noise_time_scale);
	
	if (mod(mod(time_scale * -TIME + noise_tex.r * noise_impact + UV.y * float(num_loops), 1.0), 0.25) > loop_thickness){
		ALBEDO = dark_albedo.rgb;
		EMISSION = dark_emission.rgb * emission_energy;
		ALPHA = dark_albedo.a;
	}
	else{
		ALBEDO = albedo.rgb;
		EMISSION = emission.rgb * emission_energy;
		ALPHA = albedo.a;
		
	}
}
