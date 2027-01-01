shader_type spatial;
// The glass of an old monitor: bent, with lines across it, few colors, dark corners and a slow band of
// light rolling down.
render_mode unshaded, fog_disabled, shadows_disabled;

uniform sampler2D picture : source_color, filter_linear;
const float LINES = 240.0;

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	at *= 0.965 + 0.03 * dot(at.yx, at.yx);
	vec2 uv = at * 0.5 + 0.5;
	// Each color is a hair beside the others.
	vec3 color = vec3(texture(picture, uv + vec2(0.0009, 0.0)).r, texture(picture, uv).g,
		texture(picture, uv - vec2(0.0009, 0.0)).b);
	// Close by you see the lines. From afar they would only flicker.
	float fine = clamp(1.0 - fwidth(uv.y) * LINES, 0.0, 1.0);
	color *= 1.0 - 0.22 * fine * (0.5 + 0.5 * cos(uv.y * LINES * TAU));
	color *= 1.0 + 0.06 * smoothstep(0.12, 0.0, abs(fract(uv.y - TIME * 0.13) - 0.5));
	color *= 1.0 - 0.35 * pow(max(abs(at.x), abs(at.y)), 6.0);
	vec2 inside = step(vec2(0.0), uv) * step(uv, vec2(1.0));
	ALBEDO = color * inside.x * inside.y * 1.15 + vec3(0.004, 0.006, 0.005);
}
