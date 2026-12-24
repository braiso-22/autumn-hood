// Voltereta de lo que sale volando. Las particulas no giran solas en 3D: mandan su angulo y el giro se hace aqui.
mat3 volteo(float giro) {
	float c = cos(giro), s = sin(giro), c2 = cos(giro * 0.7), s2 = sin(giro * 0.7);
	return mat3(vec3(c2, 0.0, -s2), vec3(0.0, 1.0, 0.0), vec3(s2, 0.0, c2)) * mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, c, s), vec3(0.0, -s, c));
}
