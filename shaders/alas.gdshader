shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
// Las alas finas de los castañitos. Se baten solas, tan deprisa que se ven borrosas: más transparentes cuanto más cerca de la punta.

uniform float batidos : hint_range(1.0, 40.0) = 17.0; // por segundo
uniform float abre : hint_range(0.0, 1.5) = 0.85; // hasta dónde suben y bajan, en radianes
uniform float levanta : hint_range(-1.0, 1.0) = 0.25; // alrededor de qué ángulo se baten
uniform float opacidad : hint_range(0.0, 1.0) = 0.8;
uniform float brillo : hint_range(0.0, 2.0) = 0.9;

void vertex() {
	float giro = levanta + abre * sin(TIME * batidos * TAU);
	float lado = sign(VERTEX.x);
	float lejos = abs(VERTEX.x);
	// La punta llega un poco más tarde que la raíz.
	giro -= 0.35 * UV.x * abre * cos(TIME * batidos * TAU);
	VERTEX = vec3(lado * lejos * cos(giro) - lado * VERTEX.y * sin(giro), lejos * sin(giro) + VERTEX.y * cos(giro), VERTEX.z);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb * brillo;
	ROUGHNESS = 0.4;
	ALPHA = opacidad * mix(1.0, 0.55, UV.x);
}
