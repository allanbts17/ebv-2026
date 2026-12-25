shader_type canvas_item;
render_mode unshaded;

// El original se dibuja encima en su rectángulo exacto; este shader sólo pinta los laterales.
uniform sampler2D original_map : filter_linear, repeat_disable;
uniform sampler2D extended_map : filter_linear, repeat_disable;
uniform vec2 board_size;
uniform vec2 core_position;
uniform vec2 core_size;
uniform float extension_ratio = 1.5;
// Pinta también el centro con el paisaje extendido, que contiene la escena completa (portada).
uniform bool covers_core = false;
// Se mete bajo el original para que el redondeo a píxeles no deje una línea en la unión.
const float OVERLAP = 2.0;

void fragment() {
	vec2 p = UV * board_size;
	vec2 local = p - core_position;
	bool left = local.x < 0.0;
	float distance = left ? -local.x : local.x - core_size.x;
	float gap = left ? core_position.x : board_size.x - core_position.x - core_size.x;
	float available = min(gap, max(0.0, (core_size.y * extension_ratio - core_size.x) * 0.5));
	if ((distance <= -OVERLAP && !covers_core) || local.y < 0.0 || local.y > core_size.y || available <= 0.0) {
		COLOR = vec4(0.0);
	} else {
		float v = clamp(local.y / core_size.y, 0.0, 1.0);
		float u = 0.5 + (local.x - core_size.x * 0.5) / (core_size.y * extension_ratio);
		vec4 painted = texture(extended_map, vec2(clamp(u, 0.0, 1.0), v));
		// Empalme corto: refleja sólo unos píxeles originales junto al borde.
		// Lejos de la unión se ve exclusivamente el paisaje ilustrado adicional.
		float seam = min(28.0, max(3.0, available * 0.44));
		float edge_u = clamp(abs(distance) / core_size.x, 0.0, 1.0);
		vec4 edge = texture(original_map, vec2(left ? edge_u : 1.0 - edge_u, v));
		vec4 paint = covers_core ? painted : mix(edge, painted, smoothstep(0.0, seam, distance));
		float feather = min(220.0, max(3.0, available * 0.42));
		paint.a *= 1.0 - smoothstep(max(0.0, available - feather), available, distance);
		COLOR = paint;
	}
}
