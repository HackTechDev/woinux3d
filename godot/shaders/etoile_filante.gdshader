// Etoile filante : trainee lumineuse sur un quad (UV.x : de la queue a la tete).
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform float intensite = 0.0;
uniform vec3 couleur : source_color = vec3(0.85, 0.92, 1.0);

void fragment() {
	float l = pow(UV.x, 3.0);
	float e = 1.0 - abs(UV.y * 2.0 - 1.0);
	ALBEDO = couleur;
	ALPHA = intensite * l * e * e;
}
