shader_type canvas_item;
// Enseña borroso y un poco más oscuro lo que haya dibujado debajo.

uniform sampler2D pantalla : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float radio : hint_range(0.0, 40.0) = 9.0; // en píxeles de una pantalla de 648 de alto
uniform vec4 tinte : source_color = vec4(0.03, 0.03, 0.1, 0.2);

const int MUESTRAS = 24;
const float ANGULO_AUREO = 2.39996;

void fragment() {
	float escala = radio * (1.0 / SCREEN_PIXEL_SIZE.y) / 648.0;
	// Ya un poco reducida, para que no se noten los puntos sueltos.
	float nivel = max(log2(escala * 0.5), 0.0);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	nivel += 1.5; // en la web cada nivel sale menos borroso
#endif
	vec3 suma = vec3(0.0);
	float total = 0.0;
	for (int i = 0; i < MUESTRAS; i++) {
		float lejos = sqrt((float(i) + 0.5) / float(MUESTRAS));
		float a = float(i) * ANGULO_AUREO;
		float peso = exp(-2.0 * lejos * lejos);
		suma += textureLod(pantalla, SCREEN_UV + vec2(cos(a), sin(a)) * lejos * escala * SCREEN_PIXEL_SIZE, nivel).rgb * peso;
		total += peso;
	}
	COLOR = vec4(mix(suma / total, tinte.rgb, tinte.a), COLOR.a);
}
