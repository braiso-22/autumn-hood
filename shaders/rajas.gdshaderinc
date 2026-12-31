vec2 al_azar(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }
// Lo que falta hasta la raja mas cercana: el borde entre las celdas de un voronoi.
float hasta_la_raja(vec2 p) {
	vec2 celda = floor(p), dentro = fract(p), cerca = vec2(0.0); float menos = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 r = vec2(float(x), float(y)); r += al_azar(celda + r) - dentro; float d = dot(r, r); if (d < menos) { menos = d; cerca = r; } }
	float borde = 8.0;
	for (int y = -2; y <= 2; y++) for (int x = -2; x <= 2; x++) { vec2 r = vec2(float(x), float(y)); r += al_azar(celda + r) - dentro; vec2 q = r - cerca; if (dot(q, q) > 0.00001) borde = min(borde, dot(0.5 * (cerca + r), normalize(q))); }
	return borde;
}
