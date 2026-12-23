shader_type canvas_item;
// Destello de luz: un punto muy blanco con cuatro rayos finos que se apagan hacia las puntas y un halo suave.
// Cubre lo que tiene debajo en vez de sumarle luz, para que el color se distinga sobre cualquier fondo.
// Cada poco da un fogonazo. El color se lo da el nodo con «modulate»; el centro es casi blanco.

varying vec4 tinta;

void vertex() {
	tinta = COLOR;
}
uniform float grosor : hint_range(0.005, 0.2) = 0.06;
uniform float halo : hint_range(0.0, 1.0) = 0.6;
uniform float reposo : hint_range(0.0, 1.0) = 0.55; // lo que brilla entre fogonazo y fogonazo
uniform float ritmo = 2.6;

float rayo(float a_lo_largo, float a_lo_ancho, float largo) {
	float queda = max(1.0 - a_lo_largo / largo, 0.0);
	float ancho = grosor * queda + 0.002; // se afila hacia la punta
	return queda * queda * exp(-pow(a_lo_ancho / ancho, 2.0));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float fogonazo = mix(reposo, 1.0, pow(0.5 + 0.5 * sin(TIME * ritmo), 3.0));
	float r = length(p);
	vec2 q = abs(p);
	vec2 d = abs(vec2(p.x + p.y, p.y - p.x)) * 0.70710678;
	float luz = rayo(q.y, q.x, fogonazo) + rayo(q.x, q.y, 0.72 * fogonazo);
	luz += 0.5 * (rayo(d.x, d.y, 0.34 * fogonazo) + rayo(d.y, d.x, 0.34 * fogonazo));
	luz += 1.3 * exp(-r * r / 0.014);
	float resplandor = halo * fogonazo * exp(-r * 4.0) * smoothstep(1.0, 0.5, r);
	// Cuanto más tenue, menos blanco el centro: de lejos tiene que verse el color.
	vec3 color = mix(tinta.rgb, vec3(1.0), smoothstep(0.7, 1.9, luz) * pow(tinta.a, 3.0));
	COLOR = vec4(color, tinta.a * clamp(luz * 1.15 + resplandor, 0.0, 1.0));
}
