shader_type canvas_item;
render_mode unshaded;

// Paisaje lateral. Se pinta también debajo del original, que se dibuja encima en su rectángulo
// exacto y funde sus bordes con este paisaje (ImageBoard._draw_map).
uniform sampler2D extended_map : filter_linear, repeat_disable;
uniform vec2 board_size;
uniform vec2 core_position;
uniform vec2 core_size;
uniform float extension_ratio = 1.5;

void fragment() {
	vec2 local = UV * board_size - core_position;
	bool left = local.x < core_size.x * 0.5;
	float distance = left ? -local.x : local.x - core_size.x;
	float gap = left ? core_position.x : board_size.x - core_position.x - core_size.x;
	// Lo que el paisaje alcanza a cubrir a cada lado del original.
	float reach = max(0.0, (core_size.y * extension_ratio - core_size.x) * 0.5);
	if (local.y < 0.0 || local.y > core_size.y || gap <= 0.0 || distance > reach) {
		COLOR = vec4(0.0);
	} else {
		float u = 0.5 + (local.x - core_size.x * 0.5) / (core_size.y * extension_ratio);
		COLOR = texture(extended_map, vec2(clamp(u, 0.0, 1.0), local.y / core_size.y));
		// Solo se desvanece hacia el papel si el paisaje termina antes que la pantalla.
		float feather = clamp((gap - reach) * 4.0, 0.0, min(220.0, reach));
		if (feather > 0.0) {
			COLOR.a *= 1.0 - smoothstep(reach - feather, reach, distance);
		}
	}
}
