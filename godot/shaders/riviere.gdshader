// Eau du ruisseau : vaguelettes qui filent dans le sens du courant (UV.x le long du ruisseau).
shader_type spatial;
render_mode blend_mix, depth_draw_always;

uniform vec3 couleur : source_color = vec3(0.18, 0.34, 0.36);
uniform vec3 reflet : source_color = vec3(0.62, 0.76, 0.86);
uniform float courant = 0.6;
global uniform float pluie;

void fragment() {
	vec2 p = vec2(UV.x * 0.8 - TIME * courant, UV.y * 6.0);
	vec3 n = normalize(vec3(sin(p.x * 9.0 + p.y * 1.3) * 0.08 + sin(p.x * 23.0 - p.y * 2.0) * 0.03, 1.0,
		cos(p.y * 3.0 + p.x * 5.0) * 0.06 + pluie * 0.08 * sin(TIME * 20.0 + p.x * 40.0)));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float bord = smoothstep(0.0, 0.15, UV.y) * smoothstep(1.0, 0.85, UV.y);
	ALBEDO = mix(couleur, reflet, fresnel * 0.7);
	ALPHA = mix(0.5, 0.92, fresnel) * bord;
	ROUGHNESS = 0.06;
	SPECULAR = 0.8;
}
