shader_type spatial;
#include "res://shaders/luz.gdshaderinc"
#include "res://shaders/comun.gdshaderinc"
uniform sampler2D dibujo : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform float rugosidad = 0.85;
uniform float pelusa = 0.45;  // borde claro, como plumon o tela
uniform float grano = 0.05;
uniform float claridad = 1.0; // aclara el color para escenas oscuras
uniform bool con_dibujo = false;
void fragment() {
	vec3 op = con_dibujo ? vec3(UV * vec2(1.6, 0.5), 0.0) : reposo(UV, UV2);
	vec3 c = COLOR.rgb * (con_dibujo ? a_lineal(texture(dibujo, UV).rgb) : vec3(1.0));
	float n = texture(ruido, op.xy * 2.0 + op.z).r + texture(ruido, op.zy * 7.0).r - 1.0;
	ALBEDO = a_salida(c * claridad * (1.0 + n * grano * 2.0)); ROUGHNESS = rugosidad; SPECULAR = 0.35;
}
void light() {
	luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.35, pelusa, DIFFUSE_LIGHT, SPECULAR_LIGHT);
	if (ROUGHNESS < 0.4) { SPECULAR_LIGHT += pow(clamp(dot(NORMAL, normalize(VIEW + LIGHT)), 0.0, 1.0), 90.0) * ATTENUATION * LIGHT_COLOR / PI; }
}
