// Eau de la mare : vaguelettes animees, plus opaque et plus claire en vue rasante.
shader_type spatial;
render_mode blend_mix, depth_draw_always;

uniform vec3 couleur : source_color = vec3(0.16, 0.36, 0.40);
uniform vec3 reflet : source_color = vec3(0.62, 0.76, 0.86);

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	if (length(c) > 1.0) {
		discard;
	}
	vec2 p = UV * 8.0;
	float t = TIME;
	vec3 n = normalize(vec3(sin(p.x * 3.0 + t * 1.5) * 0.06 + sin(p.y * 2.3 - t) * 0.04, 1.0,
		cos(p.y * 3.1 + t * 1.2) * 0.06 + sin((p.x + p.y) * 1.7 + t * 0.7) * 0.03));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = mix(couleur, reflet, fresnel * 0.7);
	ALPHA = mix(0.72, 0.95, fresnel);
	ROUGHNESS = 0.06;
	SPECULAR = 0.8;
}
