shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

uniform sampler2D wobble_texture : filter_linear_mipmap, repeat_enable;
uniform float wobble_amount = 0.01;
uniform vec2 screen_texture_size;

void fragment() {
	float wobble_factor_1 = texture(wobble_texture, SCREEN_UV + TIME * 0.2).x;
	float wobble_factor_2 = texture(wobble_texture, vec2(1.0) - SCREEN_UV + TIME * 0.1).x;

	vec2 wobble_uv = SCREEN_UV + vec2(wobble_factor_1, wobble_factor_2) * wobble_amount;

	vec2 pixel_size = 1.0 / screen_texture_size;
	vec2 max_uv = vec2(1.0) - pixel_size;
	wobble_uv = clamp(wobble_uv, vec2(0.0), max_uv);
	
	vec4 screen_tex = texture(screen_texture, wobble_uv);
	
	COLOR = screen_tex;
}
