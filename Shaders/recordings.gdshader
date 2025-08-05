shader_type spatial;

uniform sampler2D paper_bumps;
uniform sampler2D paper_normals : hint_normal;

uniform sampler2D paper_texture;

uniform float noise_strength = 1.0;
uniform float paper_offset = 0.0;

void vertex() {
	vec4 tex = texture(paper_bumps, VERTEX.xz);
	
	VERTEX.y += tex.x * noise_strength + paper_offset;
}

void fragment() {
	vec4 paper_tex = texture(paper_texture, UV);
	
	NORMAL_MAP = texture(paper_normals, UV).xyz;
	
	ALBEDO = paper_tex.xyz;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
