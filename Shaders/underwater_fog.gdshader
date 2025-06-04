shader_type spatial;
render_mode unshaded, fog_disabled, blend_mix;

uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

uniform float fog_intensity = 1.0;

uniform vec3 water_color : source_color;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec3 screen_color = texture(screen_texture, SCREEN_UV).rgb;

	float depth = texture(depth_texture, SCREEN_UV).x;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;
	float linear_depth = -view.z;

	float fog_factor = clamp(linear_depth * fog_intensity, 0.0, 1.0);

	vec3 fogged_color = mix(screen_color, water_color, fog_factor);

	ALBEDO = fogged_color;
}