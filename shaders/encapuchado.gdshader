shader_type spatial;
#include "res://shaders/luz.gdshaderinc"
uniform sampler2D dibujo : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform float capucha = 0.0;   // 0 sin capucha, 1 con la mitad de arriba a oscuras y ojos que brillan
uniform vec2 centro = vec2(0.36, -0.13);  // ojo, en radianes
uniform vec2 radio = vec2(0.066, 0.098);
uniform vec3 brillo : source_color = vec3(1.0, 0.84, 0.52);
uniform float fuerza = 1.25;
instance uniform float abierto = 1.0;   // para parpadear, propio de cada personaje
instance uniform float rendija = 1.0;   // con los ojos cerrados, lo que brilla la rayita que queda: con 0, dormido, no se ve nada
void fragment() {
	vec3 c = COLOR.rgb * a_lineal(texture(dibujo, UV).rgb) * (1.0 + (texture(ruido, UV * vec2(6.0, 3.0)).r - 0.5) * 0.10);
	float el = (0.5 - UV.y) * PI, az = (UV.x - 0.5) * TAU * cos(el * 0.85);
	float borde = el + (texture(ruido, vec2(UV.x * 2.0, 0.3)).r - 0.5) * 0.10;
	float osc = capucha * smoothstep(-0.62, -0.36, borde);
	c = mix(c, c * vec3(0.30, 0.22, 0.21), osc); c = mix(c, vec3(0.006, 0.004, 0.005), capucha * smoothstep(-0.46, -0.27, borde));
	float d = length((vec2(abs(az), el) - centro) / vec2(radio.x, radio.y * max(abierto, 0.08)));
	float se_ve = max(abierto, rendija), aa = fwidth(d), ojo = se_ve * (1.0 - smoothstep(1.0 - aa, 1.0 + aa, d));
	float dentro = 1.0 - 0.35 * smoothstep(0.2, 1.0, d);
	ALBEDO = a_salida(mix(c, mix(vec3(0.02, 0.02, 0.05), vec3(0.0), capucha), ojo)); ROUGHNESS = 0.9; SPECULAR = 0.2 * (1.0 - osc);
	EMISSION = a_salida(capucha * fuerza * a_lineal(brillo) * (ojo * dentro * 1.6 + 0.10 * se_ve * exp(-max(d - 1.0, 0.0) * 1.9) * (1.0 - ojo) * smoothstep(-0.45, -0.1, el)));
}
void light() { luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.35, 0.2, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
