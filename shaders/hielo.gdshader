shader_type spatial;
#include "res://shaders/luz.gdshaderinc"
#include "res://shaders/rajas.gdshaderinc"
// Hielo de la pista y de los bloques. El color del vertice va de 0, dentro, a 1, en el canto, que lleva escarcha. Al agrietarse se llena de rajas.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 hondo : source_color = vec3(0.46, 0.68, 0.82);
uniform vec3 claro : source_color = vec3(0.78, 0.92, 0.97);
uniform vec3 escarcha : source_color = vec3(0.93, 0.97, 1.0);
uniform float grieta : hint_range(0.0, 1.0) = 0.0;
varying vec3 sitio;
varying float arriba;
void vertex() { sitio = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; arriba = NORMAL.y; }
void fragment() {
	float grande = texture(ruido, sitio.xz * 0.06).r;
	float medio = texture(ruido, sitio.xz * 0.21 + 0.4).r;
	float fino = texture(ruido, sitio.xz * 1.1 + 0.1).r;
	vec3 c = mix(hondo, claro, smoothstep(0.32, 0.68, grande * 0.55 + medio * 0.45));
	float raya = 1.0 - smoothstep(0.0, 0.018, abs(texture(ruido, sitio.xz * vec2(0.09, 0.42) + 0.7).r - 0.5)); // marcas de patines
	float polvo = smoothstep(0.52, 0.75, medio * 0.6 + fino * 0.4); // nieve suelta que ha ido quedando
	c = mix(c, escarcha, max(raya * 0.35, polvo * 0.55) * step(0.5, arriba));
	c = mix(c, escarcha, smoothstep(0.25, 1.0, COLOR.r) * 0.8);
	float raja = 0.0;
	if (grieta > 0.0) {
		float d = hasta_la_raja(sitio.xz * 2.6);
		raja = 1.0 - smoothstep(0.0, 0.02 + 0.06 * grieta, d);
		c = mix(c, escarcha, (1.0 - smoothstep(0.0, 0.10 + 0.22 * grieta, d)) * 0.8 * grieta);
		c = mix(c, vec3(0.02, 0.07, 0.14), raja * smoothstep(0.0, 0.5, grieta));
	}
	ALBEDO = a_salida(c);
	ROUGHNESS = mix(0.35, 0.8, clamp(polvo + COLOR.r + raja, 0.0, 1.0)); SPECULAR = 0.35;
	EMISSION = a_salida(c * vec3(0.03, 0.05, 0.08));
}
