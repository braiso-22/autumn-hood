shader_type canvas_item;
render_mode blend_add;
// Rayos de luz que salen de detrás de lo encontrado y giran muy despacio, con un resplandor en el centro.

uniform vec4 tinta : source_color = vec4(1.0, 0.78, 0.42, 1.0);
uniform float fuerza : hint_range(0.0, 1.0) = 0.34;
uniform float giro = 0.05;

float haz(float angulo, float cuantos, float finura) {
	return pow(0.5 + 0.5 * cos(angulo * cuantos), finura);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	// Dos juegos que giran al revés: al cruzarse, los rayos crecen y menguan sin repetirse.
	float rayos = haz(a + TIME * giro, 9.0, 2.5) * 0.6 + haz(a - TIME * giro * 0.7 + 1.0, 14.0, 3.0) * 0.4;
	float borde = smoothstep(1.0, 0.15, r);
	float luz = rayos * borde * smoothstep(0.02, 0.35, r) + 0.9 * exp(-r * r * 6.0) * borde;
	COLOR = vec4(tinta.rgb * luz * fuerza, COLOR.a * tinta.a);
}
