shader_type spatial;
render_mode cull_disabled;

uniform vec3 albedo : source_color;

uniform float displacement_strength = 0.05;

uniform sampler2D noise : repeat_enable;
uniform float height = 0.0;

void vertex() {
	VERTEX.z += sin(VERTEX.x + TIME) * displacement_strength * VERTEX.x;
	VERTEX.y += sin(VERTEX.x + TIME) * displacement_strength * VERTEX.x;
	
	VERTEX.x += texture(noise, UV).x * height;
}

void fragment() {
	ALBEDO = albedo;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
