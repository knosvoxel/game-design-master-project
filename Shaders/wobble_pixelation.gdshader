shader_type canvas_item;

uniform float shake: hint_range(0, 10) = 0.015;
uniform float noiseQuality: hint_range(0.1, 250, 0.1) = 250;
uniform float noiseIntensity: hint_range(0, 0.05, 0.001) = 0.001;
uniform float offsetIntensity: hint_range(0, 0.05, 0.0001) = 0.0045;
uniform float colorOffsetIntensity: hint_range(0.1, 1.5, 0.001) = 0.2;
uniform float pixelSize: hint_range(1, 1024) = 200.0;
uniform float grainIntensity: hint_range(0, 1) = 0.04;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D overlay_texture : hint_default_transparent;
uniform bool use_overlay = true;
uniform bool use_lens_distortion = true;

uniform vec4 overlay_color : source_color = vec4(1.0, 1.0, 1.0, 10.0);
uniform float lens_distortion_strength: hint_range(0, 0.1) = 0.05;

uniform sampler2D wobble_texture : filter_linear_mipmap, repeat_enable;
uniform float wobble_amount = 0.01;
uniform vec2 screen_texture_size;

varying vec2 previous_pos;

float rand(vec2 co) {
    return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

float verticalBar(float pos, float uvY, float offset) {
    float edge0 = (pos - shake);
    float edge1 = (pos + shake);
    float x = smoothstep(edge0, pos, uvY) * offset;
    x -= smoothstep(pos, edge1, uvY) * offset;
    return x;
}

void fragment() {
    vec2 iResolution = 1.0 / SCREEN_PIXEL_SIZE;
    vec2 uv = FRAGCOORD.xy / iResolution.xy;
    float aspect = iResolution.x / iResolution.y;

    // Pixelation
    uv = floor(uv * pixelSize) / pixelSize;

    // Vertical bars
    for (float i = 0.0; i < 0.71; i += 0.1313) {
        float d = mod(TIME * i, 1.7);
        float o = sin(1.0 - tan(TIME * 0.24 * i)) * offsetIntensity;
        uv.x += verticalBar(d, uv.y, o);
    }

    // Noise distortion
    float uvY = uv.y * noiseQuality;
    uvY = float(int(uvY)) * (1.0 / noiseQuality);
    float noise = rand(vec2(TIME * 0.00001, uvY));
    uv.x += noise * noiseIntensity;

    // Clamp UV after distortion modifications
    uv = clamp(uv, vec2(0.0), vec2(1.0));

    // Color channel offsets with clamping
    vec2 offsetR = vec2(0.006 * sin(TIME), 0.0) * colorOffsetIntensity;
    vec2 offsetG = vec2(0.0073 * cos(TIME * 0.97), 0.0) * colorOffsetIntensity;

    float r = texture(screen_texture, clamp(uv + offsetR, vec2(0.0), vec2(1.0))).r;
    float g = texture(screen_texture, clamp(uv + offsetG, vec2(0.0), vec2(1.0))).g;
    float b = texture(screen_texture, uv).b;

    vec4 tex = vec4(r, g, b, 1.0);

    // Wobble distortion
    float wobble_factor_1 = texture(wobble_texture, uv + TIME * 0.2).x;
    float wobble_factor_2 = texture(wobble_texture, vec2(1.0) - uv + TIME * 0.1).x;

    vec2 wobble_uv = uv + vec2(wobble_factor_1, wobble_factor_2) * wobble_amount;
    wobble_uv = clamp(wobble_uv, vec2(0.0), vec2(1.0));

    tex = texture(screen_texture, wobble_uv);

    // Overlay
    if (use_overlay) {
        vec4 overlayColor = texture(overlay_texture, uv) * overlay_color;
        tex = mix(tex, overlayColor, overlayColor.a);
    }

    // Film grain
    float grain = rand(uv) * 2.0 - 1.0;
    tex.rgb += grainIntensity * grain;

    // Lens distortion
    if (use_lens_distortion) {
        vec2 distortion = uv * lens_distortion_strength * (uv - 1.0);
        vec2 distorted_uv = clamp(uv + distortion, vec2(0.0), vec2(1.0));
        vec4 distorted_tex = texture(screen_texture, distorted_uv);
        tex = mix(tex, distorted_tex, 0.5);
    }

    COLOR = tex;

    // Store current position
    previous_pos = FRAGCOORD.xy / iResolution.xy;
}
