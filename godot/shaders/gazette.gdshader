shader_type canvas_item;
// Photo facon journal : sepia, grain et vignette (jeu/photo_finish.gd).

uniform float sepia : hint_range(0.0, 1.0) = 0.85;
uniform float grain : hint_range(0.0, 0.3) = 0.08;
uniform float vignette : hint_range(0.0, 1.5) = 0.35;

float bruit(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float g = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 s = vec3(g * 1.07, g * 0.92, g * 0.72) + vec3(0.04, 0.02, 0.0);
	vec3 r = mix(c.rgb, s, sepia);
	r += (bruit(UV * 900.0 + TIME) - 0.5) * grain;
	float d = distance(UV, vec2(0.5));
	r *= 1.0 - smoothstep(0.35, 0.75, d) * vignette;
	COLOR = vec4(r, c.a);
}
