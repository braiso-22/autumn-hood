shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/luz.gdshaderinc"
#include "res://shaders/comun.gdshaderinc"
uniform sampler2D trama : repeat_enable, filter_linear_mipmap_anisotropic; // RG normal, B altura
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform float hebra = 0.0043;  // separacion entre hebras, en metros
uniform float relieve = 0.9;
uniform float suciedad = 0.5;
uniform float claridad = 1.0; // aclara la tela para escenas oscuras
uniform vec4 tinte : source_color = vec4(1.0, 1.0, 1.0, 0.0); // tiñe la tela; la transparencia es cuánto
void fragment() {
	vec2 tuerce = vec2(texture(ruido, UV * 1.3).r, texture(ruido, UV.yx * 1.3 + 0.41).r) - 0.5; vec2 fina = vec2(texture(ruido, UV * 9.0).r, texture(ruido, UV.yx * 9.0 + 0.2).r) - 0.5;
	vec2 u = (UV + tuerce * 0.016 + fina * 0.0009) / (hebra * 16.0); // la trama ondula: no es una cuadricula
	vec3 t = texture(trama, u).rgb; vec3 n = FRONT_FACING ? NORMAL : NORMAL;
	float m = texture(ruido, UV * 1.9).r - 0.5, g = texture(ruido, UV * 7.0 + 0.37).r - 0.5;
	float ver = mix(0.62, 1.0, smoothstep(-0.18, 0.15, texture(ruido, UV * 3.1 + 0.6).r - 0.5)), pelo = texture(ruido, UV * vec2(31.0, 23.0)).r - 0.5; // gastada a ratos, con pelusa
	vec3 c = COLOR.rgb * mix(0.80, mix(0.34, 1.10, t.b), ver) * (1.0 + pelo * 0.55) * (1.0 + m * 0.55 * suciedad + g * 0.35 * suciedad);
	c = mix(c, c * vec3(0.62, 0.56, 0.48), suciedad * smoothstep(0.05, 0.28, m));
	c = mix(c, tinte.rgb * dot(c, vec3(0.3, 0.59, 0.11)) * 3.2, tinte.a);
	NORMAL = normalize(n + marco(n, VERTEX, u) * vec3((t.rg * 2.0 - 1.0) * relieve * ver, 0.0));
	ALBEDO = a_salida(c * claridad); ROUGHNESS = 1.0; SPECULAR = 0.08;
}
void light() { luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.22, 0.22, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
