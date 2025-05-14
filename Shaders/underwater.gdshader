shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

uniform sampler2D wobble_texture : filter_linear_mipmap, repeat_enable;

uniform float fog_intensity = 1.0;
uniform float wobble_amount = 0.01;

uniform vec3 water_color : source_color;

uniform vec2 screen_texture_size;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float wobble_factor_1 = texture(wobble_texture, SCREEN_UV + TIME * 0.2).x;
	float wobble_factor_2 = texture(wobble_texture, vec2(1.0) - SCREEN_UV + TIME * 0.1).x;
	
	vec2 wobble_uv = SCREEN_UV + vec2(wobble_factor_1, wobble_factor_2) * wobble_amount;
	
	vec2 pixel_size = 1.0 / screen_texture_size;
	vec2 max_uv = vec2(1.0) - pixel_size;
	wobble_uv = clamp(wobble_uv, vec2(0.0), max_uv);
	
	vec3 screen_color = texture(screen_texture, wobble_uv).rgb; 
	
	float depth = texture(depth_texture, wobble_uv).x;
	vec3 ndc = vec3(wobble_uv * 2.0 - 1.0, depth);
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;
	float linear_depth = -view.z;
	
	float fog_factor = clamp(linear_depth * fog_intensity, 0.0, 1.0);
	
	//float fog_factor = 1.0 - exp(-linear_depth * fog_intensity);
	vec3 fogged_color = mix(screen_color, water_color, fog_factor);
	
	ALBEDO = fogged_color;
	//ALBEDO.rgb = vec3(normalized_depth);
	//ALBEDO.rgb = vec3(fract(pow(linear_depth, 3) / 500.)) * water_color;
}