// Ombre des nuages qui passent sur la clairiere : du bruit qui glisse avec le vent (parametres
// globaux ombre_nuages et decalage_nuages, regles par le noeud CielAnime).
global uniform float ombre_nuages;
global uniform vec2 decalage_nuages;

float bruit_nuage(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Facteur de lumiere (1 : plein soleil) au point du monde w.
float sous_nuage(vec3 w) {
	vec2 p = (w.xz + decalage_nuages) * 0.03;
	float n = bruit_nuage(p) * 0.65 + bruit_nuage(p * 2.3 + 7.0) * 0.35;
	return 1.0 - 0.45 * ombre_nuages * smoothstep(0.42, 0.62, n);
}
