shader_type canvas_item;

uniform sampler2D stencilMask : source_color;


void fragment() {
	COLOR = texture(stencilMask, SCREEN_UV);
}
