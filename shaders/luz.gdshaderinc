// Luz envolvente: la sombra propia entra poco a poco, como en un juguete de vinilo.
void luz_suave(vec3 n, vec3 l, vec3 v, float att, vec3 lc, float wrap, float rim, inout vec3 diff, inout vec3 spec) {
	float d = clamp((dot(n, l) + wrap) / (1.0 + wrap), 0.0, 1.0);
	d = mix(d, smoothstep(0.05, 0.75, d), 0.55);
	diff += d * att * lc / PI;
	float r = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.5);
	spec += r * rim * d * att * lc / PI;
}
