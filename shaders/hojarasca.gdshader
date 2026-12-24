shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/luz.gdshaderinc"
#include "res://shaders/volteo.gdshaderinc"
// Hojas secas. El color viene de cada una, y las que vuelan traen además su giro; las del suelo no traen ninguno.
void vertex() { VERTEX = volteo(INSTANCE_CUSTOM.x) * VERTEX; }
void fragment() {
	ALBEDO = a_salida(COLOR.rgb * mix(0.75, 1.1, UV.y));
	ROUGHNESS = 0.9; SPECULAR = 0.1;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void light() { luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.3, 0.0, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
