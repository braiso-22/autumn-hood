// Coordenadas en reposo guardadas en UV y UV2: la textura no resbala al mover el esqueleto.
vec3 reposo(vec2 uv, vec2 uv2) { return vec3(uv.x, 1.0 - uv.y, uv2.x); }
mat3 marco(vec3 n, vec3 p, vec2 uv) {
	vec3 a = dFdx(p), b = dFdy(p); vec2 c = dFdx(uv), d = dFdy(uv);
	vec3 bp = cross(b, n), ap = cross(n, a);
	vec3 t = bp * c.x + ap * d.x, s = bp * c.y + ap * d.y;
	float k = sign(dot(cross(a, b), n)) * inversesqrt(max(max(dot(t, t), dot(s, s)), 1e-20));
	return mat3(t * k, s * k, n);
}
