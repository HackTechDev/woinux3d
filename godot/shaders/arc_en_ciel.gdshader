// Arc-en-ciel : une bande d'arc sur un quad (UV : bas au centre du cercle), rouge dehors, violet
// dedans. intensite est reglee par le noeud CielAnime.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform float intensite = 0.0;
// Rayon interieur et epaisseur de la bande (le quad va de -1 a 1 en largeur, 0 a 1 en hauteur).
uniform float rayon = 0.78;
uniform float epaisseur = 0.16;

vec3 teinte(float h) {
	return clamp(abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float t = (length(p) - rayon) / epaisseur;
	if (t < 0.0 || t > 1.0) {
		discard;
	}
	ALBEDO = teinte((1.0 - t) * 0.78);
	ALPHA = intensite * 0.45 * sin(t * PI) * smoothstep(0.0, 0.35, p.y);
}
