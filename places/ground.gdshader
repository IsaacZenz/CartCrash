shader_type spatial;
// Grass on the banks and a worn dirt road down the middle, with a ragged edge between them.

uniform sampler2D grass : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D dirt : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D dirt_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float track = 8.0;

varying vec3 place;

void vertex() {
	place = VERTEX;
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 at = place.xz;
	// The same pictures at a much bigger size, to hide that they repeat.
	float big = texture(dirt, at * 0.021).g + texture(grass, at * 0.013 + 0.4).g;
	float wide = texture(dirt, at.yx * 0.06).r;

	vec3 green = mix(texture(grass, at * 0.28).rgb, texture(grass, at.yx * 0.09).rgb, 0.4);
	green *= vec3(0.8, 0.86, 0.68) * (0.55 + 0.75 * big);
	green = mix(green, green * vec3(1.35, 1.12, 0.85), smoothstep(0.42, 0.62, wide));

	vec3 earth = mix(texture(dirt, at * 0.3).rgb, texture(dirt, at.yx * 0.083).rgb, 0.35);
	earth *= 0.42 + 0.6 * big;
	// Two ruts where the wheels run.
	float rut = exp(-pow((abs(at.x) - 0.95) * 2.6, 2.0)) * 0.6 + exp(-pow((abs(at.x) - 3.4) * 1.6, 2.0)) * 0.3;
	earth *= 1.0 - 0.35 * rut;

	float ragged = (wide - 0.5) * 5.0 + (texture(dirt, at * 0.25).r - 0.5) * 3.0;
	float is_grass = smoothstep(track - 2.2, track - 0.8, abs(at.x) + ragged);
	// A thin strip of grass survives down the middle of the road.
	is_grass = max(is_grass, 0.7 * smoothstep(0.55, 0.1, abs(at.x) + ragged * 0.12) * smoothstep(0.42, 0.6, wide + ragged * 0.05));

	ALBEDO = mix(earth, green, is_grass);
	NORMAL_MAP = texture(dirt_normal, at * 0.3).rgb;
	NORMAL_MAP_DEPTH = mix(1.0, 0.7, is_grass);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
