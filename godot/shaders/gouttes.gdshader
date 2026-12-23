shader_type canvas_item;
// Gouttes de pluie sur l'objectif : des gouttes qui deforment l'image et glissent vers le bas.
// « intensite » (0 a 1) est reglee par jeu/gouttes.gd selon la pluie.

uniform sampler2D ecran : hint_screen_texture, filter_linear_mipmap;
uniform float intensite : hint_range(0.0, 1.0) = 0.0;
uniform float taille = 9.0;
uniform float vitesse = 0.08;
uniform float deformation = 0.035;

float hasard(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// Decalage cree par les gouttes d'une grille (x, y : decalage ; z : presence).
vec3 gouttes(vec2 uv, vec2 rapport, float echelle, float t, float graine) {
	vec2 g = uv * rapport * echelle;
	g.y += t * vitesse * echelle * (0.6 + hasard(vec2(floor(g.x), graine)) * 0.8);
	vec2 c = floor(g);
	vec2 f = fract(g) - 0.5;
	float h = hasard(c + graine);
	float vivante = step(1.0 - intensite * 0.85, h);
	vec2 centre = vec2(hasard(c + 1.3 + graine), hasard(c + 2.7 + graine)) * 0.5 - 0.25;
	vec2 d = (f - centre) * vec2(1.0, 0.8);
	float r = 0.1 + 0.12 * hasard(c + 5.1);
	float goutte = smoothstep(r, r * 0.6, length(d)) * vivante;
	return vec3(-d * goutte, goutte);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 rapport = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
	vec3 a = gouttes(uv, rapport, taille, TIME, 0.0);
	vec3 b = gouttes(uv, rapport, taille * 2.1, TIME * 1.3, 17.0);
	vec2 decalage = (a.xy + b.xy * 0.6) * deformation * 10.0 * intensite;
	vec3 c = textureLod(ecran, uv + decalage, (a.z + b.z) * 1.5).rgb;
	float bord = max(a.z, b.z * 0.7);
	COLOR = vec4(c + vec3(0.03) * bord, bord * intensite);
}
