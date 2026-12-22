// Materiau des objets du decor (feuillage, bois, pierre) : couleur des sommets, nuancee par objet.
// Dans l'editeur, chaque objet a un parametre d'instance « nuance » (section Instance Shader Parameters
// de l'inspecteur) pour le teinter sans toucher au modele. vent fait onduler le haut de l'objet.
shader_type spatial;

uniform float vent = 0.0;
// Meteo (parametres globaux, regles par le noeud Meteo) : la neige se pose sur le dessus.
global uniform float humidite;
global uniform float neige;
uniform float rugosite = 0.85;
instance uniform vec3 nuance : source_color = vec3(1.0);

// Les couleurs des sommets et des copies sont donnees en sRGB, comme dans un selecteur de couleur.
vec3 lineaire(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = max(VERTEX.y, 0.0);
	VERTEX.x += sin(TIME * 1.2 + w.x * 0.35 + w.z * 0.21) * vent * h;
	VERTEX.z += cos(TIME * 0.9 + w.x * 0.2 - w.z * 0.3) * vent * 0.6 * h;
}

void fragment() {
	ALBEDO = lineaire(COLOR.rgb) * nuance * mix(1.0, 0.75, humidite);
	ROUGHNESS = mix(rugosite, 0.3, humidite);
	float haut = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	ALBEDO = mix(ALBEDO, vec3(0.92, 0.94, 0.97), neige * smoothstep(0.35, 0.8, haut));
	BACKLIGHT = ALBEDO * 0.25 * step(0.001, vent);
}
