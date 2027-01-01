shader_type spatial;
// An animal's coat in two colors, with an edge between them as sharp as you look close. The vertex
// colors say what isn't coat. See tools/make_art/clay.py.

// Every animal has patches of its own.
uniform vec3 shift = vec3(0.0);
uniform vec3 main_color = vec3(0.80, 0.77, 0.71);
uniform vec3 patch_color = vec3(0.028, 0.024, 0.022);
uniform vec3 skin_color = vec3(0.55, 0.37, 0.32);
// From here up a spot is a patch: 0 is all patches, 1 none.
uniform float patches_from = 0.5;
// How far the two colors run into each other.
uniform float blur = 0.012;
// The patch color also climbs up from this height, in metres. For humps and manes.
uniform float dark_above = 99.0;
// Dirt on the legs reaches up to here.
uniform float dirty_below = 0.95;
// For legs, which hang from 0: how high that is.
uniform float hip = 0.0;

varying vec3 spot;
varying vec3 made_of;
varying float height;

void vertex() {
	spot = VERTEX;
	height = VERTEX.y + hip;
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
	patches += smoothstep(0.0, 0.5, height - dark_above) * 0.6;
	float edge = max(fwidth(patches), blur);
	float is_patch = smoothstep(patches_from - edge, patches_from + edge, patches);
	// Short hair, lying backwards.
	float hair = noise(spot * vec3(210.0, 210.0, 50.0));
	float dirt = (1.0 - smoothstep(dirty_below * 0.45, dirty_below, height)) * noise(spot * 9.0);
	vec3 clean = mix(main_color, vec3(0.45, 0.36, 0.26), dirt * 0.5);
	vec3 coat = mix(clean, patch_color, is_patch) * (0.88 + 0.2 * hair);
	coat = mix(coat, skin_color * (0.9 + 0.15 * hair), made_of.r);
	coat = mix(coat, vec3(0.30, 0.25, 0.19), made_of.g);
	ALBEDO = mix(coat, vec3(0.012, 0.009, 0.008), made_of.b);
	ROUGHNESS = mix(mix(0.82, 0.55, max(made_of.r, made_of.g)), 0.12, made_of.b);
	SPECULAR = 0.35;
}
