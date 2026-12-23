// Trama de puntos de cómic para ver al personaje a través de lo que lo tapa.
// 0 entero, 1 solo los puntos. Va por instancia: cada árbol tiene la suya con el mismo material.
instance uniform float oculto : hint_range(0.0, 1.0) = 0.0;
const float FILAS = 90.0;    // puntos que caben en el alto de la pantalla
const float PUNTO = 0.33;    // radio del punto con la trama completa, en celdas
const vec2 PEGADO = vec2(2.0, 4.5); // metros a la cámara: por debajo del primero ya no quedan ni puntos

bool en_hueco(vec2 pixel, float alto_pantalla, float distancia) {
	vec2 p = pixel * FILAS / alto_pantalla;
	p = vec2(p.x + p.y, p.y - p.x) * 0.70710678; // filas en diagonal, como en imprenta
	return length(fract(p) - 0.5) > mix(0.7072, PUNTO * smoothstep(PEGADO.x, PEGADO.y, distancia), oculto);
}
