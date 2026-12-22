// Sol de la clairiere : couleur des sommets (herbe, terre du chemin), mouillee par la pluie et
// blanchie par la neige (parametres globaux humidite et neige, Projet > Parametres du projet >
// Globaux du shader, regles par le noeud Meteo).
shader_type spatial;

global uniform float humidite;
global uniform float neige;
#include "res://shaders/nuages.gdshaderinc"
varying vec3 monde;

vec3 lineaire(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void vertex() {
	monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 c = lineaire(COLOR.rgb);
	float haut = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	ALBEDO = c * mix(1.0, 0.62, humidite);
	ROUGHNESS = mix(1.0, 0.35, humidite);
	ALBEDO = mix(ALBEDO, vec3(0.92, 0.94, 0.97), neige * smoothstep(0.55, 0.85, haut));
	ALBEDO *= sous_nuage(monde);
}
