// basic material shader for all terrain rocks

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec3 albedo : source_color;
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform float point_size : hint_range(0.1, 128.0, 0.1);

uniform vec3 ring_color : source_color;
uniform sampler2D ring_noise : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ring_noise_2 : source_color, filter_linear_mipmap, repeat_enable;

uniform float roughness : hint_range(0.0, 1.0);

uniform sampler2D texture_normal : hint_roughness_normal, filter_linear_mipmap, repeat_enable;
uniform float normal_scale : hint_range(-16.0, 16.0);
varying vec3 uv1_triplanar_pos;

uniform float uv1_blend_sharpness : hint_range(0.0, 150.0, 0.001);
varying vec3 uv1_power_normal;

uniform vec3 uv1_scale;
uniform vec3 uv1_offset;

varying float y;

uniform float numLoops = 6;
uniform float detail_width = 0.25;

uniform float r0;
uniform float r1;

uniform float r2;
uniform float r3;

uniform float r4;
uniform float r5;

uniform float r6;
uniform float r7;

uniform float r8;
uniform float r9;

void vertex() {
	vec3 normal = NORMAL;

	TANGENT = vec3(0.0, 0.0, -1.0) * abs(normal.x);
	TANGENT += vec3(1.0, 0.0, 0.0) * abs(normal.y);
	TANGENT += vec3(1.0, 0.0, 0.0) * abs(normal.z);
	TANGENT = normalize(TANGENT);

	BINORMAL = vec3(0.0, 1.0, 0.0) * abs(normal.x);
	BINORMAL += vec3(0.0, 0.0, -1.0) * abs(normal.y);
	BINORMAL += vec3(0.0, 1.0, 0.0) * abs(normal.z);
	BINORMAL = normalize(BINORMAL);

	// UV1 Triplanar: Enabled
	uv1_power_normal = pow(abs(NORMAL), vec3(uv1_blend_sharpness));
	uv1_triplanar_pos = VERTEX * uv1_scale + uv1_offset;
	uv1_power_normal /= dot(uv1_power_normal, vec3(1.0));
	uv1_triplanar_pos *= vec3(1.0, -1.0, 1.0);
	
	y = -VERTEX.z;
}

vec4 triplanar_texture(sampler2D p_sampler, vec3 p_weights, vec3 p_triplanar_pos) {
	vec4 samp = vec4(0.0);
	samp += texture(p_sampler, p_triplanar_pos.xy) * p_weights.z;
	samp += texture(p_sampler, p_triplanar_pos.xz) * p_weights.y;
	samp += texture(p_sampler, p_triplanar_pos.zy * vec2(-1.0, 1.0)) * p_weights.x;
	return samp;
}

void fragment() {
	vec4 albedo_tex = triplanar_texture(texture_albedo, uv1_power_normal, uv1_triplanar_pos);
	ALBEDO = albedo * albedo_tex.rgb;
	
	vec4 ring_tex = triplanar_texture(ring_noise, uv1_power_normal, uv1_triplanar_pos);
	vec4 ring_tex_2 = triplanar_texture(ring_noise_2, uv1_power_normal, uv1_triplanar_pos);
	
	if (y > r0 && y <= r1 || y > r2 && y <= r3 || y > r4 && y <= r5 ||
		y > r6 && y <= r7 ||y > r8 && y <= r9){
	
		ALBEDO = mix(ring_color * ring_tex_2.rgb, albedo * albedo_tex.rgb, ring_tex.x);
	}

	if ( ( mod( mod((UV.y + UV.x * float(numLoops)), 1.0) , 0.25) > detail_width) && y > r3 && y < r4){
		ALBEDO = ring_color;
		ALBEDO = mix(ring_color * ring_tex_2.rgb, albedo * albedo_tex.rgb, ring_tex.x);
	}
	vec4 roughness_texture_channel = vec4(1.0, 0.0, 0.0, 0.0);
	ROUGHNESS = roughness;

	// Normal Map: Enabled
	NORMAL_MAP = triplanar_texture(texture_normal, uv1_power_normal, uv1_triplanar_pos).rgb;
	NORMAL_MAP_DEPTH = normal_scale;
}
