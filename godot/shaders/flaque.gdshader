shader_type spatial;
// Flaque : un miroir sombre qui reflete le ciel (surtout vu de biais), et des ronds de pluie
// animes quand il pleut (parametre global « pluie »).
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

uniform sampler2D forme : source_color, hint_default_white;
uniform vec3 couleur : source_color = vec3(0.16, 0.19, 0.22);
uniform float opacite = 0.85;
uniform float reflet = 0.9;
uniform float ronds_par_metre = 2.5;
uniform float vitesse_ronds = 1.2;
global uniform float pluie;

float hasard(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Pente des ronds de pluie au point p (en metres).
vec2 ronds(vec2 p, float t) {
	vec2 g = p * ronds_par_metre;
	vec2 cellule = floor(g);
	vec2 pente = vec2(0.0);
	for (int i = -1; i <= 1; i++) {
		for (int j = -1; j <= 1; j++) {
			vec2 c = cellule + vec2(float(i), float(j));
			float h = hasard(c);
			vec2 centre = c + vec2(hasard(c + 3.1), hasard(c + 7.7));
			float age = fract(t * vitesse_ronds + h);
			vec2 d = g - centre;
			float r = length(d);
			float onde = sin((r - age * 1.2) * 28.0) * smoothstep(0.35, 0.0, abs(r - age * 1.2)) * (1.0 - age);
			pente += normalize(d + 1e-4) * onde;
		}
	}
	return pente;
}

void fragment() {
	vec4 f = texture(forme, UV);
	vec3 monde = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 pente = ronds(monde.xz, TIME) * 0.25 * pluie;
	NORMAL_MAP = normalize(vec3(pente * 0.5 + 0.5, 1.0));
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	// en metal, l'albedo teinte le reflet : sombre vu de haut, clair (le ciel) vu de biais
	ALBEDO = mix(couleur, vec3(0.82, 0.87, 0.93), 0.3 + 0.6 * fresnel);
	METALLIC = reflet;
	ROUGHNESS = 0.03;
	SPECULAR = 0.6;
	ALPHA = f.a * mix(opacite, 1.0, fresnel);
}
