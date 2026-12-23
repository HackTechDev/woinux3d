// Corps du materiau du decor, partage par feuillage.gdshader et feuillage_web.gdshader.

uniform float vent = 0.0;
// Meteo (parametres globaux, regles par le noeud Meteo) : la neige se pose sur le dessus.
global uniform float humidite;
global uniform float neige;
uniform float rugosite = 0.85;
#ifdef NUANCE_MATERIAU
// version Compatibilite / WebGL (feuillage_web.gdshader) : la nuance est un reglage du materiau,
// car les parametres d'instance y sont limites (jeu/teintes_web.gd en fait une copie par nuance)
uniform vec3 nuance : source_color = vec3(1.0);
#else
instance uniform vec3 nuance : source_color = vec3(1.0);
#endif
// Saisons (parametres globaux, regles par le noeud Saisons) : seuls les arbres a feuilles caduques
// (caduc = 1, materiau feuillage_caduc.tres) jaunissent a l'automne et perdent leurs feuilles l'hiver.
global uniform float printemps;
global uniform float automne;
global uniform float hiver;
uniform float caduc = 0.0;
uniform vec3 couleur_automne : source_color = vec3(0.86, 0.46, 0.12);
uniform vec3 couleur_automne_2 : source_color = vec3(0.7, 0.22, 0.08);
varying vec3 monde;
#include "res://shaders/nuages.gdshaderinc"

// Les couleurs des sommets et des copies sont donnees en sRGB, comme dans un selecteur de couleur.
vec3 lineaire(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	monde = w;
	float h = max(VERTEX.y, 0.0);
	VERTEX.x += sin(TIME * 1.2 + w.x * 0.35 + w.z * 0.21) * vent * h;
	VERTEX.z += cos(TIME * 0.9 + w.x * 0.2 - w.z * 0.3) * vent * 0.6 * h;
}

void fragment() {
	ALBEDO = lineaire(COLOR.rgb) * nuance * mix(1.0, 0.75, humidite);
	// une feuille : sommet nettement plus vert que rouge et bleu
	float feuille = caduc * smoothstep(0.03, 0.12, COLOR.g - max(COLOR.r, COLOR.b));
	if (feuille > 0.5) {
		float b = fract(sin(dot(floor(monde * 3.0), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
		if (hiver > b * 0.97 + 0.02) {
			discard;  // l'hiver, les feuilles tombent, plus ou moins vite selon l'endroit
		}
		vec3 roux = mix(lineaire(couleur_automne), lineaire(couleur_automne_2), b) * nuance;
		ALBEDO = mix(ALBEDO, roux, automne * smoothstep(0.25, 0.6, b + automne * 0.5));
		ALBEDO *= mix(vec3(1.0), vec3(1.05, 1.18, 0.85), printemps);
	}
	ROUGHNESS = mix(rugosite, 0.3, humidite);
	float haut = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	ALBEDO = mix(ALBEDO, vec3(0.92, 0.94, 0.97), neige * smoothstep(0.35, 0.8, haut));
	ALBEDO *= sous_nuage(monde);
	BACKLIGHT = ALBEDO * 0.25 * step(0.001, vent);
}
