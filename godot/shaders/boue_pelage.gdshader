// Boue sur le pelage de Woinux (materiau en surimpression, material_overlay) : des taches qui
// montent depuis les pieds, d'autant plus qu'il y en a (« quantite », de 0 a 1, regle par le noeud Boue).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

uniform float quantite : hint_range(0.0, 1.0) = 0.0;
uniform vec3 couleur : source_color = vec3(0.24, 0.17, 0.10);
uniform vec3 couleur_seche : source_color = vec3(0.42, 0.33, 0.22);
// Hauteur jusqu'ou monte la boue quand quantite vaut 1 (le personnage mesure 1,94).
uniform float hauteur = 1.15;
uniform float taille_taches = 7.0;
varying vec3 p;

float bruit(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	float n = dot(i, vec3(1.0, 57.0, 113.0));
	vec4 a = fract(sin(vec4(n, n + 1.0, n + 57.0, n + 58.0)) * 43758.5453);
	vec4 b = fract(sin(vec4(n + 113.0, n + 114.0, n + 170.0, n + 171.0)) * 43758.5453);
	vec4 m = mix(a, b, f.z);
	vec2 r = mix(m.xy, m.zw, f.y);
	return mix(r.x, r.y, f.x);
}

void vertex() {
	p = VERTEX;
}

void fragment() {
	float n = bruit(p * taille_taches) * 0.65 + bruit(p * taille_taches * 2.7) * 0.35;
	float limite = hauteur * quantite;
	float monte = 1.0 - smoothstep(limite - 0.25, limite + 0.1, p.y + (n - 0.5) * 0.5);
	float tache = smoothstep(0.35, 0.5, n + monte * 0.5 - 0.15) * monte;
	if (quantite <= 0.001 || tache < 0.02) {
		discard;
	}
	ALBEDO = mix(couleur, couleur_seche, smoothstep(0.55, 0.8, n));
	ROUGHNESS = mix(0.35, 0.85, n);
	ALPHA = tache * 0.95;
}
