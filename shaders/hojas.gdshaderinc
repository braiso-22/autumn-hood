#include "res://shaders/luz.gdshaderinc"
#ifdef CON_TRAMA
#include "res://shaders/trama.gdshaderinc"
#endif
varying float h;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; h = w.y;
	float f = smoothstep(0.1, 3.5, w.y);
	float s = sin(TIME * 1.3 + w.x * 0.8 + w.z * 0.6) * 0.05 * f + sin(TIME * 4.1 + dot(w, vec3(5.0, 3.0, 4.0))) * 0.012;
	VERTEX += vec3(s, s * 0.35, s * 0.6);
}
void fragment() {
#ifdef CON_TRAMA
	if (oculto > 0.0 && !IN_SHADOW_PASS && en_hueco(FRAGCOORD.xy, VIEWPORT_SIZE.y, -VERTEX.z)) discard; // la sombra sigue entera
#endif
	if (!FRONT_FACING) NORMAL = -NORMAL; // la normal es la de la esfera, igual por las dos caras
	ALBEDO = a_salida(COLOR.rgb); ROUGHNESS = 0.85; SPECULAR = 0.15; BACKLIGHT = COLOR.rgb * 0.35;
}
void light() {
	luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.45, 0.10, DIFFUSE_LIGHT, SPECULAR_LIGHT);
	DIFFUSE_LIGHT += BACKLIGHT * pow(clamp(dot(VIEW, -LIGHT), 0.0, 1.0), 2.0) * ATTENUATION * LIGHT_COLOR / PI;
}
