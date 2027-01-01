shader_type spatial;
// Shows what the camera behind the glass sees, just as bright as it was. It is flipped, because that
// camera looks at the glass from the other side.
render_mode unshaded, fog_disabled, shadows_disabled;

uniform sampler2D picture : source_color, filter_linear;

void fragment() {
	ALBEDO = texture(picture, vec2(1.0 - UV.x, UV.y)).rgb;
}
