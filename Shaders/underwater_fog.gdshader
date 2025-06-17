shader_type spatial;
render_mode unshaded, fog_disabled, depth_prepass_alpha;

uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

uniform float fog_intensity = 1.0;

// Two colors for near and far water
uniform vec3 near_water_color : source_color;
uniform vec3 far_water_color : source_color;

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

    float linear_fog = clamp(linear_depth * fog_intensity, 0.0, 1.0);
    float exp_fog = clamp(1.0 - exp(-linear_depth * fog_intensity * 0.1), 0.0, 1.0);
    float fog_factor = mix(linear_fog, exp_fog, 0.5);

    // Interpolate between near and far water colors based on fog_factor
    vec3 water_color = mix(near_water_color, far_water_color, fog_factor);

    vec3 fogged_color = mix(screen_color, water_color, fog_factor);

    ALBEDO = fogged_color;
    ALPHA = fog_factor;
}
