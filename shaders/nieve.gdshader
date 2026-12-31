shader_type spatial;
#include "res://shaders/luz.gdshaderinc"
// Nieve sobre el suelo: blanca, con bultos suaves, azulada en las hondonadas y con algun destello.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 blanca : source_color = vec3(0.90, 0.94, 1.0);
uniform vec3 honda : source_color = vec3(0.58, 0.70, 0.90);
varying vec3 sitio;
void vertex() { sitio = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float altura(vec2 p) { return texture(ruido, p * 0.045).r * 0.65 + texture(ruido, p * 0.16 + 0.3).r * 0.35; }
void fragment() {
	float h = altura(sitio.xz);
	vec2 pendiente = vec2(altura(sitio.xz + vec2(0.3, 0.0)) - h, altura(sitio.xz + vec2(0.0, 0.3)) - h);
	float grano = texture(ruido, sitio.xz * 2.7).r;
	vec3 c = mix(honda, blanca, smoothstep(0.35, 0.6, h + (grano - 0.5) * 0.12));
	ALBEDO = a_salida(c); ROUGHNESS = 0.9; SPECULAR = 0.15;
	vec3 mundo = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(mundo + vec3(-pendiente.x, 0.0, -pendiente.y) * 2.2, 0.0)).xyz);
}
void light() { luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.35, 0.12, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
