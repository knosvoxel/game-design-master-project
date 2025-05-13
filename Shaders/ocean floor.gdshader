shader_type spatial;

uniform sampler2D noise;

uniform vec3 albedo : source_color;

uniform float height = 0;

void vertex() {
	VERTEX.y = texture(noise, UV).x * height;
}

void fragment() {
	ALBEDO = albedo * texture(noise, UV).x;
}
