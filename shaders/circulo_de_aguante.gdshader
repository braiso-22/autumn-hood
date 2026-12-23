shader_type canvas_item;
// Círculo que se vacía en el sentido del reloj, empezando por arriba.

uniform float queda : hint_range(0.0, 1.0) = 1.0;
uniform vec4 tinta : source_color = vec4(0.31, 0.7, 1.0, 1.0);
uniform vec4 fondo : source_color = vec4(0.05, 0.07, 0.16, 0.6);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radio = length(p);
	// Ancho de un píxel, para suavizar los bordes. Se saca de UV porque el ángulo salta al dar la vuelta.
	float suave = 2.0 * fwidth(UV.x);
	float angulo = fract(atan(p.x, -p.y) / TAU) * TAU;
	float gastado = (1.0 - queda) * TAU;
	float al_corte = radio * sin(clamp(angulo - gastado, -PI / 2.0, PI / 2.0));
	float a_lo_alto = radio * sin(min(TAU - angulo, PI / 2.0));
	float lleno = queda >= 1.0 ? 1.0 : smoothstep(-suave, suave, al_corte) * smoothstep(0.0, 2.0 * suave, a_lo_alto);
	lleno *= 1.0 - smoothstep(0.84 - suave, 0.84 + suave, radio);
	float disco = 1.0 - smoothstep(1.0 - 2.0 * suave, 1.0, radio);
	COLOR = vec4(mix(fondo.rgb, tinta.rgb, lleno), disco * mix(fondo.a, tinta.a, lleno));
}
