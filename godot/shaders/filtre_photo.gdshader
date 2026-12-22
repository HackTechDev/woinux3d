// Filtre du mode photo, sur tout l'ecran : 0 aucun, 1 sepia, 2 noir et blanc, 3 ancien (sepia
// pale et coins sombres), 4 couleurs vives. vignette assombrit les coins.
shader_type canvas_item;

uniform sampler2D ecran : hint_screen_texture, filter_linear_mipmap;
uniform int filtre = 0;
uniform float vignette : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 c = texture(ecran, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	if (filtre == 1) {
		c = vec3(l) * vec3(1.07, 0.88, 0.66);
	} else if (filtre == 2) {
		c = vec3(smoothstep(0.02, 0.98, l));
	} else if (filtre == 3) {
		c = mix(vec3(l) * vec3(1.05, 0.9, 0.7), c, 0.35) * 0.92 + 0.06;
	} else if (filtre == 4) {
		c = mix(vec3(l), c, 1.45);
		c = (c - 0.5) * 1.12 + 0.5;
	}
	float v = vignette + (filtre == 3 ? 0.45 : 0.0);
	float d = distance(SCREEN_UV, vec2(0.5));
	c *= 1.0 - v * smoothstep(0.35, 0.8, d);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
