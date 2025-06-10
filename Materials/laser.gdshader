shader_type spatial;
render_mode unshaded;

uniform vec3 albedo : source_color;

uniform vec3 emissive_color : source_color;
uniform float emissive_strenth = 1.0;


void fragment() {
	ALBEDO = albedo;
	EMISSION = emissive_color * emissive_strenth;
}