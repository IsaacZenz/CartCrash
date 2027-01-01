shader_type sky;
// Deep space: stars, a glowing cloud and one big planet.

const vec3 PLANET = vec3(-0.62, 0.34, -0.71);

float random(vec3 at) {
	return fract(sin(dot(at, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

float cloud(vec3 at) {
	return 0.5 + 0.25 * sin(at.x * 3.1 + 2.0 * sin(at.y * 2.3)) + 0.25 * sin(at.z * 4.3 + 1.7 * sin(at.x * 2.9));
}

void sky() {
	vec3 cell = floor(EYEDIR * 160.0);
	float bright = random(cell);
	vec3 middle = (cell + 0.5) / 160.0;
	float star = step(0.994, bright) * smoothstep(0.0035, 0.0, distance(EYEDIR, middle));
	vec3 color = vec3(0.008, 0.012, 0.03);
	float glow = pow(cloud(EYEDIR * 1.4), 3.0) * smoothstep(0.7, 0.0, abs(EYEDIR.y - 0.35 - 0.3 * EYEDIR.x));
	color += glow * vec3(0.16, 0.06, 0.28);
	color += star * mix(vec3(1.0, 0.8, 0.6), vec3(0.7, 0.85, 1.0), random(cell + 3.0)) * 1.6;

	vec3 planet = normalize(PLANET);
	float gap = distance(EYEDIR, planet);
	if (gap < 0.34) {
		vec3 bump = normalize((EYEDIR - planet) / 0.34 - planet * sqrt(1.0 - pow(gap / 0.34, 2.0)));
		float lit = clamp(dot(bump, normalize(vec3(0.7, 0.6, 0.3))), 0.03, 1.0);
		float bands = 0.5 + 0.5 * sin(bump.y * 14.0 + 1.5 * sin(bump.x * 3.0));
		color = mix(vec3(0.75, 0.42, 0.25), vec3(0.9, 0.72, 0.5), bands) * lit;
	}
	COLOR = color;
}
