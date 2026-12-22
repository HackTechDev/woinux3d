// Fleurs des pres : couleur des sommets (teinte de la corolle donnee par l'instance), balancement
// dans le vent, et elles s'ecartent au passage de Woinux.
shader_type spatial;
render_mode cull_disabled;

global uniform float humidite;
global uniform float neige;
global uniform vec3 joueur;
// Saisons (noeud Saisons) : part des fleurs ouvertes (1 au printemps et l'ete, 0 l'hiver).
global uniform float floraison;
// Rayon autour de Woinux ou les fleurs s'ecartent, et de combien (en metres).
uniform float rayon_pas = 0.8;
uniform float ecart = 0.3;
// Au loin, les fleurs rapetissent puis disparaissent : debut et fin, en metres.
uniform float fondu_debut = 22.0;
uniform float fondu_fin = 32.0;

varying float h;

vec3 lineaire(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void vertex() {
	h = clamp(VERTEX.y, 0.0, 1.2);
	vec3 pied = MODEL_MATRIX[3].xyz;
	float s = sin(TIME * 1.5 + pied.x * 0.5 + pied.z * 0.7) * 0.15;
	VERTEX.x += s * h * h;
	vec2 d = pied.xz - joueur.xz;
	float k = (1.0 - smoothstep(0.1, rayon_pas, length(d))) * step(abs(pied.y - joueur.y), 1.2);
	vec2 n = normalize(d + vec2(0.001));
	VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(n.x, 0.0, n.y) * ecart * k * h * h;
	VERTEX.y *= 1.0 - 0.35 * k * h;
	VERTEX *= 1.0 - smoothstep(fondu_debut, fondu_fin, distance(pied, CAMERA_POSITION_WORLD));
	// hors saison, une partie des fleurs disparait (chacune a son seuil, d'apres sa position)
	VERTEX *= step(fract(sin(dot(pied.xz, vec2(12.9898, 78.233))) * 43758.5453), floraison);
}

void fragment() {
	ALBEDO = lineaire(COLOR.rgb) * mix(1.0, 0.85, humidite);
	ALBEDO = mix(ALBEDO, vec3(0.9, 0.92, 0.96), neige * 0.7 * smoothstep(0.8, 1.0, h));
	ROUGHNESS = mix(0.7, 0.35, humidite);
	BACKLIGHT = vec3(0.15);
}
