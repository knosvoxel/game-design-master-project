shader_type spatial;

uniform sampler2D noise;
uniform sampler2D height_noise;
uniform sampler2D height_normals;

uniform vec3 albedo : source_color;

uniform float height = 0;

uniform float normal_map_depth = 1.0;

void vertex() {
	VERTEX.y = texture(height_noise, UV).x * height;
}

void fragment() {
	ALBEDO = albedo * texture(noise, UV).x;

	NORMAL_MAP = texture(height_normals, UV).xyz;
	NORMAL_MAP_DEPTH = normal_map_depth;
}
