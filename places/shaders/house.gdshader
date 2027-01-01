shader_type spatial;
// The front of a building: rows of windows, some lit, over a floor of shop windows.

uniform vec3 brick : source_color = vec3(0.5, 0.3, 0.2);
uniform sampler2D wall : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
// Heights of the street and the roof, measured from the middle of the building.
uniform float street = 0.0;
uniform float roof = 10.0;

varying vec3 at;
varying vec3 side;
varying float seed;

void vertex() {
	at = VERTEX;
	side = abs(NORMAL);
	seed = MODEL_MATRIX[3].z;
}

float random(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233)) + seed) * 43758.5453);
}

float frame(vec2 spot, vec2 half_size) {
	vec2 gap = abs(spot) - half_size;
	return step(max(gap.x, gap.y), 0.0);
}

void fragment() {
	float along = side.x > 0.5 ? at.z : at.x;
	float up = at.y - street;
	bool is_shop = up < 3.4;
	vec2 cell = is_shop ? vec2(floor(along / 4.2), 0.0) : vec2(floor(along / 2.1), floor((up - 3.4) / 3.4) + 1.0);
	vec2 spot = is_shop ? vec2((fract(along / 4.2) - 0.5) * 4.2, up - 1.5) : vec2((fract(along / 2.1) - 0.5) * 2.1, (fract((up - 3.4) / 3.4) - 0.5) * 3.4);
	vec2 half_size = is_shop ? vec2(1.8, 1.1) : vec2(0.55, 0.95);
	float is_wall_side = step(side.y, 0.5) * step(at.y, roof - 0.6);
	float glass = frame(spot, half_size) * is_wall_side;
	float ledge = (frame(spot, half_size + 0.13) - frame(spot, half_size)) * is_wall_side;
	float bar = step(abs(spot.y), 0.04) * glass * (is_shop ? 0.0 : 1.0);

	vec3 stone = brick * (0.6 + 0.55 * texture(wall, vec2(along, up) * 0.12).g);
	float course = step(0.86, fract(up / 0.24)) + step(0.94, fract(along / 0.5 + floor(up / 0.24) * 0.5));
	stone *= 1.0 - 0.13 * min(course, 1.0) * exp(-length(VERTEX) * 0.03);
	float lit = step(0.8, random(cell));
	vec3 pane = mix(vec3(0.07, 0.1, 0.14), vec3(0.13, 0.17, 0.22), random(cell + 7.0));

	ALBEDO = mix(mix(stone, vec3(0.62, 0.6, 0.55), ledge), pane, glass * (1.0 - bar));
	EMISSION = vec3(1.0, 0.72, 0.36) * lit * glass * (1.0 - bar) * 0.55;
	ROUGHNESS = mix(0.95, 0.12, glass);
	SPECULAR = mix(0.2, 0.7, glass);
}
