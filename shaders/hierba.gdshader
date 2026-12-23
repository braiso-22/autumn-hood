shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/luz.gdshaderinc"
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 oscuro : source_color = vec3(0.36, 0.60, 0.27);
uniform vec3 claro : source_color = vec3(0.70, 0.85, 0.40);
uniform bool brizna = true;
varying vec3 col;
void vertex() {
	vec3 w = brizna ? (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = brizna ? UV.y : 0.0;
	if (brizna) {
		float g = texture(ruido, w.xz * 0.05 + TIME * vec2(0.035, 0.02)).r;
		float b = (g - 0.35) * 0.32 * t * t;
		mat3 inv = inverse(mat3(MODEL_MATRIX));
		VERTEX += inv * vec3(b, -abs(b) * 0.4, b * 0.6);
		NORMAL = normalize(inv * vec3(0.0, 1.0, 0.0));
	}
	col = vec3(w.xz, t);
}
void fragment() {
	float n = texture(ruido, col.xy * 0.06).r * 0.7 + texture(ruido, col.xy * 0.31).r * 0.3;
	n = mix(n, 0.5, smoothstep(14.0, 34.0, length(col.xy)));
	vec3 base = mix(oscuro, claro, smoothstep(0.3, 0.7, n) * 0.65 + 0.1);
	ALBEDO = mix(base * 0.80, mix(base, claro, 0.35) * 1.08, clamp(col.z, 0.0, 1.0)); // acotado: con MSAA se sale de rango en las puntas y saldria negro
	ROUGHNESS = 0.95; SPECULAR = 0.05;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void light() { luz_suave(NORMAL, LIGHT, VIEW, ATTENUATION, LIGHT_COLOR, 0.3, 0.0, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
