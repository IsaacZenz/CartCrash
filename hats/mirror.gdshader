shader_type spatial;
// Silvery glass with a few streaks of light. When `clear` goes to 1, it shows what the camera behind
// the glass sees, just as bright as it was. That picture is flipped, because the camera looks at the
// glass from the other side.
render_mode unshaded, fog_disabled, shadows_disabled;

uniform sampler2D picture : source_color, filter_linear;
uniform float clear : hint_range(0.0, 1.0) = 0.0;
// How tall the glass is for its width.
uniform float tall = 1.98;

float streak(float at, float middle, float wide) {
	return smoothstep(wide, wide * 0.6, abs(at - middle));
}

vec3 silver(vec2 uv) {
	vec3 color = mix(vec3(0.80, 0.87, 0.92), vec3(0.56, 0.64, 0.71), smoothstep(0.0, 1.0, uv.y));
	// Slanted, like the light from a window.
	float slant = uv.x + uv.y * tall * 0.55;
	color += 0.20 * streak(slant, 0.62, 0.13) + 0.13 * streak(slant, 0.88, 0.045) + 0.12 * streak(slant, 1.5, 0.09);
	// Darker at the edge, where the glass is ground off.
	vec2 edge = min(uv, 1.0 - uv) * vec2(1.0, tall);
	return color * mix(0.72, 1.0, smoothstep(0.02, 0.035, min(edge.x, edge.y)));
}

void fragment() {
	vec3 seen = texture(picture, vec2(1.0 - UV.x, UV.y)).rgb;
	// Silver is written as it looks on a screen.
	ALBEDO = mix(pow(silver(UV), vec3(2.2)), seen, clear);
}
