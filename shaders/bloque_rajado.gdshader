shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://shaders/luz.gdshaderinc"
#include "res://shaders/rajas.gdshaderinc"
// Las rajas blancas de un bloque de hielo, por encima de el. Primero salen unas pocas y luego se juntan todas.
uniform float grieta : hint_range(0.0, 1.0) = 0.0;
varying vec3 dentro;
void vertex() { dentro = VERTEX; }
void fragment() {
	vec2 p = vec2(atan(dentro.x, dentro.z) * 1.3, dentro.y * 2.4);
	float zona = al_azar(floor(p * 0.9)).x; // cada trozo se raja a su tiempo
	float cuanto = smoothstep(zona * 0.75, zona * 0.75 + 0.25, grieta);
	float raja = 1.0 - smoothstep(0.02 * cuanto, 0.02 + 0.09 * cuanto, hasta_la_raja(p));
	ALBEDO = a_salida(vec3(0.95, 0.99, 1.0));
	ALPHA = raja * cuanto * 0.95;
}
