shader_type spatial;

uniform vec4 color: source_color = vec4(0, 1, 1, 1);
uniform float energy: hint_range(0, 100) = 1;

varying float y;

uniform float laser_cutoff;
uniform float laser_scaling = 0.05;


void vertex() {
	y = VERTEX.y * laser_scaling;
}

void fragment() {
	EMISSION = color.rgb * energy;
	ALPHA = 0.0;
}

void light() {
	DIFFUSE_LIGHT = vec3(0.0);
	SPECULAR_LIGHT = vec3(0.0);

	float fade = smoothstep(0.0, 1.0, y * laser_cutoff);

	ALPHA = clamp(fade * ATTENUATION, 0.0, 1.0);

}