// Eau de la mare : vaguelettes animees, plus opaque et plus claire en vue rasante.
shader_type spatial;
render_mode blend_mix, depth_draw_always;

uniform vec3 couleur : source_color = vec3(0.16, 0.36, 0.40);
uniform vec3 reflet : source_color = vec3(0.62, 0.76, 0.86);
// Rides en cercles, lancees par une Interaction : centre en coordonnees du monde (x, z),
// age en secondes depuis l'impact (grand : pas de rides).
uniform vec2 ondes_centre = vec2(0.0);
uniform float ondes_age = 100.0;
uniform float ondes_force = 0.6;
uniform float ondes_vitesse = 0.9;
// Pluie (parametre global, regle par le noeud Meteo) : des ronds partout sur la mare.
global uniform float pluie;
varying vec2 monde;

void vertex() {
	monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	if (length(c) > 1.0) {
		discard;
	}
	vec2 p = UV * 8.0;
	float t = TIME;
	vec3 n = normalize(vec3(sin(p.x * 3.0 + t * 1.5) * 0.06 + sin(p.y * 2.3 - t) * 0.04, 1.0,
		cos(p.y * 3.1 + t * 1.2) * 0.06 + sin((p.x + p.y) * 1.7 + t * 0.7) * 0.03));
	// rides : trois a quatre anneaux qui s'eloignent et s'amortissent
	vec2 r = monde - ondes_centre;
	float d = length(r);
	float front = ondes_age * ondes_vitesse;
	float anneaux = smoothstep(front, front - 0.08, d) * smoothstep(front - 0.9, front - 0.5, d);
	float onde = cos((d - front) * 22.0) * anneaux * exp(-ondes_age * 0.8) / (1.0 + d * 1.5);
	n.xz += normalize(r + 1e-4) * onde * ondes_force;
	if (pluie > 0.0) {  // une goutte par case, a un instant propre a chaque case
		vec2 g = monde * 2.2;
		vec2 id = floor(g);
		float hasard = fract(sin(dot(id, vec2(12.9898, 78.233))) * 43758.5453);
		vec2 f = fract(g) - 0.5 - (vec2(hasard, fract(hasard * 7.13)) - 0.5) * 0.5;
		float age = fract(TIME * 0.8 + hasard);
		float rond = exp(-pow((length(f) - age * 0.45) * 22.0, 2.0)) * (1.0 - age);
		n.xz += normalize(f + 1e-4) * rond * pluie * 0.7;
	}
	n = normalize(n);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = mix(couleur, reflet, fresnel * 0.7) + reflet * max(onde, 0.0) * 0.35;  // cretes plus claires
	ALPHA = mix(0.72, 0.95, fresnel);
	ROUGHNESS = 0.06;
	SPECULAR = 0.8;
}
