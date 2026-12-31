shader_type spatial;
#include "res://shaders/luz.gdshaderinc"
// Agua helada y quieta, de noche. Dos ondas que se cruzan, y un brillo donde se juntan.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 fondo : source_color = vec3(0.03, 0.10, 0.22);
uniform vec3 onda : source_color = vec3(0.10, 0.30, 0.46);
varying vec2 sitio;
void vertex() { sitio = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
float altura(vec2 p) { return texture(ruido, p * 0.11 + vec2(TIME * 0.012, TIME * 0.007)).r + texture(ruido, p * 0.17 - vec2(TIME * 0.009, TIME * 0.014)).r; }
void fragment() {
	float h = altura(sitio);
	vec2 pendiente = vec2(altura(sitio + vec2(0.15, 0.0)) - h, altura(sitio + vec2(0.0, 0.15)) - h);
	float cresta = 1.0 - smoothstep(0.0, 0.035, abs(h - 1.0));
	vec3 c = mix(fondo, onda, smoothstep(0.75, 1.3, h)) + vec3(0.10, 0.17, 0.22) * cresta * 0.5;
	ALBEDO = a_salida(c); ROUGHNESS = 0.3; SPECULAR = 0.3;
	NORMAL = normalize((VIEW_MATRIX * vec4(-pendiente.x * 0.7, 1.0, -pendiente.y * 0.7, 0.0)).xyz);
}
