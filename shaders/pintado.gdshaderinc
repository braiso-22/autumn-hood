#include "res://shaders/luz.gdshaderinc"
#ifdef CON_TRAMA
#include "res://shaders/trama.gdshaderinc"
#endif
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 tinte : source_color = vec3(1.0); // tiñe el color de la malla: para variar casas y puestos
uniform float rugosidad = 0.8;
uniform float pincel = 0.16;      // fuerza de las pinceladas
uniform vec3 escala = vec3(0.35); // estirar en un eje da veta o trazo
uniform float emision = 0.0;
uniform float rim = 0.12;
uniform float desgaste = 0.0;  // pintura saltada: asoma la madera
uniform float musgo = 0.0;
uniform float musgo_extendido = 0.0; // 0 son manchas sueltas; cuanto mas, mas superficie cubre
uniform float suciedad = 0.0;  // sube desde el suelo
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
float tri(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= w.x + w.y + w.z;
	return texture(ruido, p.zy).r * w.x + texture(ruido, p.xz).r * w.y + texture(ruido, p.xy).r * w.z;
}
void fragment() {
#ifdef CON_TRAMA
	if (oculto > 0.0 && !IN_SHADOW_PASS && en_hueco(FRAGCOORD.xy, VIEWPORT_SIZE.y, -VERTEX.z)) discard; // la sombra sigue entera
#endif
	float a = tri(wp * escala, wn) - 0.5;
	float b = tri(wp * escala * 4.3 + 0.37, wn) - 0.5;
	float m = a * 1.3 + b * 0.7;
	vec3 c = COLOR.rgb * tinte * (1.0 + m * pincel * 2.0);
	c = mix(c, c * vec3(1.06, 1.0, 0.92), clamp(m * 2.0, 0.0, 1.0)); // luces calidas, sombras frias
	c = mix(c, c * vec3(0.93, 0.98, 1.08), clamp(-m * 2.0, 0.0, 1.0));
	float g = tri(wp * vec3(1.1, 0.35, 1.1) + 0.7, wn) * 0.65 + tri(wp * 3.1 + 0.2, wn) * 0.35;
	float pintada = step(0.3, COLOR.b / max(COLOR.r, 0.001)); // solo la madera pintada, no la vista
	c = mix(c, vec3(0.20, 0.135, 0.085) * (0.8 + g * 0.6), smoothstep(0.615, 0.635, g) * desgaste * pintada);
	c *= mix(1.0, 0.62 + 0.38 * smoothstep(0.1, 1.3, wp.y + (g - 0.5) * 2.0), suciedad);
	float mu = tri(wp * 0.55 + 0.11, wn) * 0.6 + b * 0.5 + 0.17 * max(wn.y, 0.0) + 0.22 * exp(-wp.y * 2.2);
	c = mix(c, vec3(0.10, 0.17, 0.035) * (1.0 + b * 1.6), smoothstep(0.51, 0.66, mu + musgo_extendido) * musgo);
	ALBEDO = a_salida(c); ROUGHNESS = rugosidad; SPECULAR = 0.3; EMISSION = a_salida(c * emision);
}
void light() { luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.25, rim, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
