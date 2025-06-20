shader_type spatial;

uniform vec3 light_color : source_color;

uniform vec3 emissive_color : source_color;
uniform float emissive_strength = 1.0;

void fragment() {
	ALBEDO = light_color;
	EMISSION = emissive_color * emissive_strength;
}
