shader_type spatial;
// An old road of big stones with moss between them, and jungle floor on both sides.

#include "res://places/shaders/road_lines.gdshaderinc"

uniform sampler2D grass : source_color, repeat_enable, filter_linear_mipmap_anisotropic;

void fragment() {
	vec2 at = place.xz;
	float aside = UV.x;
	float big = texture(dirt, at * 0.021).g + texture(grass, at * 0.013 + 0.4).g;
	float wide = texture(dirt, at.yx * 0.06).r;
	float fine = texture(dirt, at * 0.5).g;

	vec3 green = mix(texture(grass, at * 0.28).rgb, texture(dirt, at * 0.2).rgb * vec3(0.7, 0.8, 0.5), 0.45);
	green *= vec3(0.5, 0.72, 0.4) * (0.45 + 0.7 * big);

	// Every other row of stones is shifted by half a stone.
	float row = floor(at.y / 1.9);
	float along = aside + mod(row, 2.0) * 1.1;
	vec2 stone = vec2(floor(along / 2.2), row);
	float shade = fract(sin(dot(stone, vec2(12.9, 78.2))) * 437.5);
	vec3 slab = vec3(0.62, 0.58, 0.47) * (0.45 + 0.35 * fine + 0.3 * shade + 0.25 * big);
	float edge = min(1.1 - abs(fract(along / 2.2) - 0.5) * 2.2, 0.95 - abs(fract(at.y / 1.9) - 0.5) * 1.9);
	float gap = 1.0 - smoothstep(0.03, 0.14, edge - 0.12 * (wide - 0.3));
	float moss = max(gap, 0.8 * smoothstep(0.6, 0.72, wide + 0.12 * shade));
	slab = mix(slab, green * 0.85, moss * 0.85);

	float ragged = (wide - 0.5) * 4.0;
	float is_wild = smoothstep(track - 1.6, track - 0.6, abs(aside) + ragged);
	ALBEDO = mix(slab, green, is_wild);
	NORMAL_MAP = texture(dirt_normal, at * 0.3).rgb;
	NORMAL_MAP_DEPTH = mix(0.5, 1.0, max(is_wild, moss));
	ROUGHNESS = 0.9;
	SPECULAR = 0.25;
}
