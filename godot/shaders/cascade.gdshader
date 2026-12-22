shader_type spatial;
// Nappe d'eau de la cascade : bandes claires qui descendent, ecume en bas, bords transparents.
render_mode cull_disabled, depth_draw_opaque;

uniform vec3 couleur : source_color = vec3(0.55, 0.72, 0.82);
uniform vec3 ecume : source_color = vec3(0.95, 0.97, 1.0);
uniform float vitesse = 1.6;
uniform float bandes = 9.0;

float bruit(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	float colonne = floor(uv.x * 14.0);
	float decalage = bruit(vec2(colonne, 1.0));
	float v = fract(uv.y * bandes * (0.8 + 0.4 * decalage) - TIME * vitesse * (0.8 + 0.5 * decalage) + decalage);
	float raie = smoothstep(0.55, 0.95, v);
	float bas = smoothstep(0.75, 1.0, uv.y);
	vec3 c = mix(couleur, ecume, clamp(raie * 0.7 + bas, 0.0, 1.0));
	ALBEDO = c;
	ROUGHNESS = 0.15;
	SPECULAR = 0.6;
	float bord = smoothstep(0.0, 0.12, uv.x) * smoothstep(1.0, 0.88, uv.x);
	ALPHA = (0.72 + 0.25 * raie + 0.2 * bas) * bord;
}
