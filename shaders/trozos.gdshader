shader_type spatial;
#include "res://shaders/luz.gdshaderinc"
#include "res://shaders/volteo.gdshaderinc"
// Trozos de un bicho que salen volando. El color es el de su modelo.
uniform float claridad = 1.0; // aclara el color para que se distingan de lejos y de noche
uniform float rugosidad = 0.5;
void vertex() {
	mat3 giro = volteo(INSTANCE_CUSTOM.x);
	VERTEX = giro * VERTEX; NORMAL = giro * NORMAL;
}
void fragment() { ALBEDO = a_salida(COLOR.rgb * claridad); ROUGHNESS = rugosidad; SPECULAR = 0.35; }
void light() { luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.35, 0.5, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
