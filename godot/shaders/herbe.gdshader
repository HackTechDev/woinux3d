// Touffes d'herbe : degrade du pied a la pointe, ondulation dans le vent, eclairees comme le sol.
shader_type spatial;
render_mode cull_disabled;

varying float h;
// Meteo (parametres globaux, regles par le noeud Meteo) : herbe mouillee, pointes enneigees.
global uniform float humidite;
global uniform float neige;
// Position de Woinux (reglee par main.gd) : l'herbe se couche sous ses pas.
global uniform vec3 joueur;
// Saisons (noeud Saisons) : teinte de l'herbe (jaunie a l'automne, terne l'hiver).
global uniform vec3 teinte_herbe;
#include "res://shaders/nuages.gdshaderinc"
varying vec3 monde;
// Rayon autour de Woinux ou l'herbe se couche, et de combien elle s'ecarte (en metres).
uniform float rayon_pas = 0.75;
uniform float ecart = 0.35;
// Au loin, les touffes rapetissent puis disparaissent (moins de pixels a dessiner) : debut et fin, en metres.
uniform float fondu_debut = 20.0;
uniform float fondu_fin = 30.0;

// Les couleurs des sommets et des copies sont donnees en sRGB, comme dans un selecteur de couleur.
vec3 lineaire(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void vertex() {
	h = UV.y;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	monde = w;
	float s = sin(TIME * 1.8 + w.x * 0.6 + w.z * 0.4) * 0.12 + sin(TIME * 3.1 + w.x * 1.7) * 0.04;
	VERTEX.x += s * h * h;
	VERTEX.z += s * 0.5 * h * h;
	// pousse par Woinux : la touffe se couche loin de lui, d'autant plus qu'elle est pres
	vec3 pied = MODEL_MATRIX[3].xyz;
	vec2 d = pied.xz - joueur.xz;
	float k = (1.0 - smoothstep(0.1, rayon_pas, length(d))) * step(abs(pied.y - joueur.y), 1.2);
	vec3 pousse = vec3(normalize(d + vec2(0.001)).x, 0.0, normalize(d + vec2(0.001)).y) * ecart * k;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * pousse * h;
	VERTEX.y *= 1.0 - 0.6 * k;
	VERTEX *= 1.0 - smoothstep(fondu_debut, fondu_fin, distance(pied, CAMERA_POSITION_WORLD));
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	ALBEDO = lineaire(COLOR.rgb) * mix(0.45, 1.1, h) * mix(1.0, 0.8, humidite) * teinte_herbe;
	ALBEDO = mix(ALBEDO, vec3(0.9, 0.92, 0.96), neige * smoothstep(0.2, 0.9, h));
	ALBEDO *= sous_nuage(monde);
	ROUGHNESS = mix(0.9, 0.4, humidite);
	BACKLIGHT = vec3(0.25, 0.35, 0.1);
}
