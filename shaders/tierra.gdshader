shader_type spatial;
#include "res://shaders/luz.gdshaderinc"
// Camino de tierra pisada sobre una malla plana. A lo ancho manda UV.x, y el borde es irregular.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 oscura : source_color = vec3(0.33, 0.25, 0.18);
uniform vec3 clara : source_color = vec3(0.60, 0.48, 0.34);
uniform float ancho_de_la_malla = 5.0;
uniform float ancho = 3.0;
uniform float desgarro = 0.9; // metros que entra y sale el borde
varying vec2 suelo;
void vertex() { suelo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	float grande = texture(ruido, suelo * 0.05).r;
	float medio = texture(ruido, suelo * 0.19 + 0.3).r;
	float fino = texture(ruido, suelo * 0.9 + 0.7).r;
	float al_centro = abs(UV.x - 0.5) * ancho_de_la_malla;
	float borde = ancho * 0.5 + (medio - 0.5) * desgarro * 1.6 + (fino - 0.5) * 0.25;
	if (al_centro > borde) discard;
	float pisada = 1.0 - smoothstep(0.2, 1.3, al_centro); // por el medio, mas clara de tanto pasar
	float n = grande * 0.4 + medio * 0.35 + fino * 0.25;
	vec3 c = mix(oscura, clara, clamp(smoothstep(0.3, 0.7, n) * 0.7 + pisada * 0.35, 0.0, 1.0));
	ALBEDO = c * mix(0.72, 1.0, smoothstep(0.0, 0.35, borde - al_centro));
	ROUGHNESS = 1.0; SPECULAR = 0.05;
	NORMAL = normalize((VIEW_MATRIX * vec4((fino - 0.5) * 0.5, 1.0, (medio - 0.5) * 0.4, 0.0)).xyz);
}
void light() { luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.3, 0.0, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
