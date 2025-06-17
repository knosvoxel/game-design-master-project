shader_type spatial;

uniform sampler2D noise;
uniform sampler2D height_noise;

uniform vec3 albedo : source_color;

uniform float height = 0;

void vertex() {
	VERTEX.y = texture(height_noise, UV).x * height;
}

void fragment() {
	ALBEDO = albedo * texture(noise, UV).x;
}
