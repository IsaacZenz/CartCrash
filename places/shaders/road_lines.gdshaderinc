// What the grounds made by people have in common.

uniform sampler2D dirt : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D dirt_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float track = 8.0;

varying vec3 place;

void vertex() {
	place = VERTEX;
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, 1.0);
}

// 1 on a line this wide, softened by how small it is on the screen.
float line(float from_it, float wide) {
	float soft = fwidth(from_it) + 0.01;
	return 1.0 - smoothstep(wide * 0.5 - soft * 0.5, wide * 0.5 + soft, abs(from_it));
}

// How far from the nearest of a row of lines.
float nearest(float at, float gap) {
	return (fract(at / gap + 0.5) - 0.5) * gap;
}
