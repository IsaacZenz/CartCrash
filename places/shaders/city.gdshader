shader_type spatial;
// A street: worn asphalt with painted lines, a curb, and paving stones up to the houses.

#include "res://places/shaders/road_lines.gdshaderinc"

void fragment() {
	vec2 at = place.xz;
	float aside = UV.x;
	float fine = texture(dirt, at * 0.9).g;
	float big = texture(dirt, at * 0.031).g;
	float patchy = texture(dirt, at.yx * 0.075).r;

	vec3 asphalt = vec3(0.15, 0.155, 0.165) * (0.6 + 0.5 * fine + 0.7 * big);
	// Tar where it was mended.
	asphalt *= 1.0 - 0.35 * smoothstep(0.52, 0.56, patchy);
	float dash = step(0.45, fract(at.y / 7.0));
	float worn = 0.55 + 0.5 * smoothstep(0.2, 0.5, fine);
	asphalt = mix(asphalt, vec3(0.78, 0.6, 0.13), line(aside, 0.22) * dash * worn);
	asphalt = mix(asphalt, vec3(0.75), line(abs(aside) - track + 1.2, 0.14) * worn);
	// A crossing every other block.
	float zebra = step(abs(nearest(at.y - 26.0, 52.0)), 1.6) * step(abs(aside), track - 1.5);
	asphalt = mix(asphalt, vec3(0.75), zebra * step(0.5, fract(aside / 1.5)) * worn);

	vec3 paving = vec3(0.25, 0.245, 0.235) * (0.62 + 0.4 * fine + 0.45 * big);
	paving *= 1.0 - 0.45 * max(line(nearest(aside, 1.6), 0.05), line(nearest(at.y, 1.6), 0.05));
	float is_paved = step(track, abs(aside));
	paving = mix(paving, vec3(0.36, 0.355, 0.34), line(abs(aside) - track - 0.15, 0.3));

	ALBEDO = mix(asphalt, paving, is_paved);
	NORMAL_MAP = texture(dirt_normal, at * 0.8).rgb;
	NORMAL_MAP_DEPTH = 0.35;
	ROUGHNESS = mix(0.8, 0.95, is_paved);
	SPECULAR = 0.3;
}
