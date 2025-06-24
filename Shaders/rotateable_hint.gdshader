shader_type spatial;

uniform vec3 albedo : source_color;

uniform float emission_strength = 1.0;
uniform vec3 emissive_color : source_color;

uniform float roughness = 1.0;

void fragment() {
	ALBEDO = albedo;
	
	ROUGHNESS = roughness;
	EMISSION = emission_strength * emissive_color;
}
