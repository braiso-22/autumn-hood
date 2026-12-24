shader_type canvas_item;
// Franja oscura con trama de cómic: rayas a tinta que engordan hacia abajo, se cruzan y acaban casi en negro.

// Tamaño de la franja, para que las rayas midan siempre lo mismo.
uniform vec2 medida = vec2(1152.0, 142.0);
// Separación entre rayas, en píxeles de la interfaz.
uniform float celda = 8.0;
// 0, no se ve; 1, entera. Al subir, las rayas engordan.
uniform float abierto : hint_range(0.0, 1.0) = 1.0;
uniform float opacidad : hint_range(0.0, 1.0) = 0.7;
uniform vec3 gris : source_color = vec3(0.19, 0.19, 0.23);
uniform vec3 negro : source_color = vec3(0.025, 0.025, 0.04);

float ondas(float x) {
	return sin(x * 1.7) * 0.5 + sin(x * 3.1 + 1.3) * 0.3 + sin(x * 7.3 + 0.4) * 0.2;
}

// Cuánta tinta hay en un punto de una raya que ocupa «ancho», de 0 a 1.
float raya(float x, float ancho) {
	float suave = fwidth(x) * 2.0;
	return 1.0 - smoothstep(ancho - suave, ancho + suave, abs(fract(x) - 0.5) * 2.0);
}

void fragment() {
	// El borde de arriba ondula y sube un poco en el centro.
	float borde = 0.42 + 0.08 * ondas(UV.x * 7.0) - 0.1 * (1.0 - abs(UV.x - 0.5) * 2.0);
	float oscuro = smoothstep(borde - 0.28, borde + 0.3, UV.y) * abierto;
	vec2 punto = UV * medida / celda;
	float tinta = raya((punto.x + punto.y) * 0.7071, oscuro * 1.15);
	tinta = max(tinta, raya((punto.y - punto.x) * 0.7071, clamp((oscuro - 0.45) / 0.55, 0.0, 1.0)));
	tinta *= step(0.02, oscuro);
	COLOR = vec4(mix(gris, negro, tinta), max(oscuro * 0.84, tinta) * opacidad);
}
