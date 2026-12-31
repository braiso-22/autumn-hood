#include "res://shaders/luz.gdshaderinc"
#ifdef CON_TRAMA
#include "res://shaders/trama.gdshaderinc"
#endif
varying float h;
uniform float nieve : hint_range(0.0, 1.0) = 0.0; // la que lleva encima, por la parte de arriba
varying float hacia_arriba;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; h = w.y;
	float f = smoothstep(0.1, 3.5, w.y);
	float s = sin(TIME * 1.3 + w.x * 0.8 + w.z * 0.6) * 0.05 * f + sin(TIME * 4.1 + dot(w, vec3(5.0, 3.0, 4.0))) * 0.012;
	hacia_arriba = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y + sin(dot(w, vec3(3.1, 2.3, 4.7))) * 0.18;
	VERTEX += vec3(s, s * 0.35, s * 0.6);
}
void fragment() {
#ifdef CON_TRAMA
	if (oculto > 0.0 && !IN_SHADOW_PASS && en_hueco(FRAGCOORD.xy, VIEWPORT_SIZE.y, -VERTEX.z)) discard; // la sombra sigue entera
#endif
	if (!FRONT_FACING) NORMAL = -NORMAL; // la normal es la de la esfera, igual por las dos caras
	vec3 c = mix(COLOR.rgb, vec3(0.62, 0.72, 0.86), nieve * smoothstep(0.15, 0.5, hacia_arriba));
	ALBEDO = a_salida(c); ROUGHNESS = 0.85; SPECULAR = 0.15; BACKLIGHT = COLOR.rgb * 0.35;
}
void light() {
	luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.45, 0.10, DIFFUSE_LIGHT, SPECULAR_LIGHT);
	DIFFUSE_LIGHT += BACKLIGHT * pow(clamp(dot(VIEW, -LIGHT), 0.0, 1.0), 2.0) * ATTENUATION * LIGHT_COLOR / PI;
}
