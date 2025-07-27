shader_type spatial;

uniform float metallic : hint_range(0.0, 1.0, 0.1);
uniform float roughness : hint_range(0.0, 1.0, 0.1);

uniform vec3 albedo : source_color;

uniform float inner_dist;
uniform float outer_dist;

uniform sampler2D rune_noise : repeat_enable;

varying vec3 v;

void vertex() {
	v = VERTEX;
}

void fragment() {
	METALLIC = metallic;
	ROUGHNESS = roughness;
	
	float dist_to_center = length(abs(v));
	
	vec3 rune_tex = texture(rune_noise, UV).xyz;
	
	if(dist_to_center > inner_dist + rune_tex.x * 0.1 && dist_to_center <= outer_dist + rune_tex.x * 0.1){
		ALBEDO = rune_tex * albedo;
	}
	else{
		ALBEDO = albedo * (1.0 - dist_to_center * 0.85) + (albedo * (rune_tex.x));

	}

}