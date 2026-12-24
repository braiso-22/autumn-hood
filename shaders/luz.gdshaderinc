// En web (Compatibility) Godot espera ALBEDO y EMISSION en sRGB, y ya da en sRGB lo que es «source_color». Los colores de vertice van en lineal en
// todas partes, asi que se calcula en lineal y se convierte al salir. En Forward+ ninguna de las dos hace nada.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 a_salida(vec3 c) { c = max(c, vec3(0.0)); return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)); }
vec3 a_lineal(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c)); }
#else
vec3 a_salida(vec3 c) { return c; }
vec3 a_lineal(vec3 c) { return c; }
#endif
// Luz envolvente: la sombra propia entra poco a poco, como en un juguete de vinilo.
void luz_suave(vec3 n, vec3 l, vec3 v, float att, vec3 lc, float wrap, float rim, inout vec3 diff, inout vec3 spec) {
	float d = clamp((dot(n, l) + wrap) / (1.0 + wrap), 0.0, 1.0);
	d = mix(d, smoothstep(0.05, 0.75, d), 0.55);
	diff += d * att * lc / PI;
	float r = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.5);
	spec += r * rim * d * att * lc / PI;
}
