shader_type spatial;
// The floor of a spaceship: metal plates, warning stripes and strips of light.

#include "res://places/shaders/road_lines.gdshaderinc"

uniform vec3 glow : source_color = vec3(0.25, 0.75, 1.0);

void fragment() {
	vec2 at = place.xz;
	float aside = UV.x;
	float fine = texture(dirt, at * 0.6).g;
	float big = texture(dirt, at * 0.04).g;
	vec2 plate = floor(at / vec2(3.0, 4.0));
	float shade = fract(sin(dot(plate, vec2(12.9, 78.2))) * 437.5);
	vec3 metal = vec3(0.3, 0.32, 0.36) * (0.62 + 0.3 * shade + 0.35 * big + 0.12 * fine);
	float seam = max(line(nearest(at.x - 1.5, 3.0), 0.05), line(nearest(at.y, 4.0), 0.05));
	metal *= 1.0 - 0.6 * seam;
	// Rivets in the corners.
	vec2 corner = vec2(abs(nearest(at.x, 3.0)) - 1.35, abs(nearest(at.y - 2.0, 4.0)) - 1.85);
	metal *= 1.0 + 0.5 * (1.0 - smoothstep(0.04, 0.07, length(corner)));

	float edge = abs(aside) - track + 0.6;
	float stripes = line(edge - 0.5, 0.5);
	metal = mix(metal, mix(vec3(0.05), vec3(0.8, 0.55, 0.05), step(0.5, fract((at.x + at.y) / 1.2))), stripes * 0.85);
	float strip = line(edge, 0.16) + line(aside, 0.1) * step(0.5, fract(at.y / 6.0));

	ALBEDO = metal;
	EMISSION = glow * strip * 1.6;
	NORMAL_MAP = texture(dirt_normal, at * 0.5).rgb;
	NORMAL_MAP_DEPTH = 0.12;
	METALLIC = 0.35;
	ROUGHNESS = 0.42 + 0.25 * fine;
	SPECULAR = 0.5;
}
