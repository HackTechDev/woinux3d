// Touffes d'herbe : degrade du pied a la pointe, ondulation dans le vent, eclairees comme le sol.
shader_type spatial;
render_mode cull_disabled;

varying float h;

void vertex() {
	h = UV.y;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float s = sin(TIME * 1.8 + w.x * 0.6 + w.z * 0.4) * 0.12 + sin(TIME * 3.1 + w.x * 1.7) * 0.04;
	VERTEX.x += s * h * h;
	VERTEX.z += s * 0.5 * h * h;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	ALBEDO = COLOR.rgb * mix(0.45, 1.1, h);
	ROUGHNESS = 0.9;
	BACKLIGHT = vec3(0.25, 0.35, 0.1);
}
