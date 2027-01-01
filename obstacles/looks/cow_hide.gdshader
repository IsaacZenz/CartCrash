shader_type spatial;
// A cow's coat: black patches on white, with an edge as sharp as you look close. The vertex colors
// say what isn't coat. See tools/make_art/make_cow.py.

// Every cow has patches of its own.
uniform vec3 shift = vec3(0.0);
// How much of it is black.
uniform float black = 0.5;

varying vec3 spot;
varying vec3 made_of;

void vertex() {
	spot = VERTEX;
	made_of = COLOR.rgb;
}

float random(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 in_cell = fract(p);
	in_cell = in_cell * in_cell * (3.0 - 2.0 * in_cell);
	vec4 near = vec4(random(cell), random(cell + vec3(1, 0, 0)), random(cell + vec3(0, 1, 0)), random(cell + vec3(1, 1, 0)));
	vec4 back = vec4(random(cell + vec3(0, 0, 1)), random(cell + vec3(1, 0, 1)), random(cell + vec3(0, 1, 1)),
			random(cell + vec3(1, 1, 1)));
	vec4 mixed = mix(near, back, in_cell.z);
	vec2 row = mix(mixed.xz, mixed.yw, in_cell.x);
	return mix(row.x, row.y, in_cell.y);
}

void fragment() {
	float patches = noise(spot * 2.6 + shift) + 0.12 * noise(spot * 14.0) - 0.06;
	float edge = max(fwidth(patches), 0.012);
	float is_black = smoothstep(black - edge, black + edge, patches);
	// Short hair, lying backwards.
	float hair = noise(spot * vec3(210.0, 210.0, 50.0));
	float dirt = (1.0 - smoothstep(0.45, 0.95, spot.y)) * noise(spot * 9.0);
	vec3 white = mix(vec3(0.80, 0.77, 0.71), vec3(0.45, 0.36, 0.26), dirt * 0.5);
	vec3 coat = mix(white, vec3(0.028, 0.024, 0.022), is_black) * (0.88 + 0.2 * hair);
	coat = mix(coat, vec3(0.55, 0.37, 0.32) * (0.9 + 0.15 * hair), made_of.r);
	coat = mix(coat, vec3(0.30, 0.25, 0.19), made_of.g);
	ALBEDO = mix(coat, vec3(0.012, 0.009, 0.008), made_of.b);
	ROUGHNESS = mix(mix(0.82, 0.55, max(made_of.r, made_of.g)), 0.12, made_of.b);
	SPECULAR = 0.35;
}
