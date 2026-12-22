// Materiau des objets du decor (feuillage, bois, pierre) : couleur des sommets, nuancee par objet.
// Dans l'editeur, chaque objet a un parametre d'instance « nuance » (section Instance Shader Parameters
// de l'inspecteur) pour le teinter sans toucher au modele. vent fait onduler le haut de l'objet.
shader_type spatial;

uniform float vent = 0.0;
uniform float rugosite = 0.85;
instance uniform vec3 nuance : source_color = vec3(1.0);

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = max(VERTEX.y, 0.0);
	VERTEX.x += sin(TIME * 1.2 + w.x * 0.35 + w.z * 0.21) * vent * h;
	VERTEX.z += cos(TIME * 0.9 + w.x * 0.2 - w.z * 0.3) * vent * 0.6 * h;
}

void fragment() {
	ALBEDO = COLOR.rgb * nuance;
	ROUGHNESS = rugosite;
	BACKLIGHT = ALBEDO * 0.25 * step(0.001, vent);
}
