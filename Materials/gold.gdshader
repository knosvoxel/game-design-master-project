shader_type spatial;

uniform float metallic : hint_range(0.0, 1.0, 0.1);
uniform float roughness : hint_range(0.0, 1.0, 0.1);

uniform vec3 albedo : source_color;

uniform float inner_dist;
uniform float outer_dist;

uniform sampler2D rune_noise : repeat_enable;

void fragment() {
	METALLIC = metallic;
	ROUGHNESS = roughness;
	
	vec3 rune_tex = texture(rune_noise, UV).xyz;
	
	ALBEDO = rune_tex * albedo;
}