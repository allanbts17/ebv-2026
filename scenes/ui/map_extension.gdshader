shader_type canvas_item;
render_mode unshaded;

#include "res://scenes/ui/map_water.gdshaderinc"

// Paisaje panorámico de un mapa (assets/mapa/panoramas/). Su centro coincide con el original, que
// se dibuja encima y se funde con él (ImageBoard._draw_map). Si la pantalla es más ancha que el
// panorama, sus extremos se desvanecen hacia el papel (ImageBoard.get_side_feather).
uniform sampler2D panorama : filter_linear, repeat_disable;
uniform vec2 board_size;
uniform vec2 core_position;
uniform vec2 core_size;
uniform vec2 panorama_pixels = vec2(2016.0, 1344.0);
// Agua animada (MapWaterLayer); sin máscara, el paisaje queda quieto.
uniform sampler2D water_mask : filter_linear, repeat_disable;
uniform bool has_water = false;
uniform float phase = 0.0;
uniform vec2 flow = vec2(0.3, 1.0);
// Ancho del desvanecido en cada extremo del panorama; 0 si el panorama cubre la pantalla.
uniform float feather = 0.0;

void fragment() {
	vec2 local = UV * board_size - core_position;
	float gap = max(core_position.x, board_size.x - core_position.x - core_size.x);
	if (local.y < 0.0 || local.y > core_size.y || gap <= 0.0) {
		COLOR = vec4(0.0);
	} else {
		// En píxeles del panorama, desde la esquina del mapa.
		vec2 pixel = local * panorama_pixels.y / core_size.y;
		float half_core = core_size.x * 0.5 * panorama_pixels.y / core_size.y;
		float side = panorama_pixels.x * 0.5 - half_core;
		vec2 uv = vec2(pixel.x + side, pixel.y) / panorama_pixels;
		COLOR = texture(panorama, uv);
		if (has_water) {
			vec4 water = map_water(panorama, water_mask, uv, panorama_pixels, pixel, phase, flow);
			COLOR.rgb = mix(COLOR.rgb, water.rgb, water.a);
		}
		// Unidades de pantalla que faltan para el extremo del panorama.
		float to_end = min(uv.x, 1.0 - uv.x) * panorama_pixels.x * core_size.y / panorama_pixels.y;
		if (feather > 0.0) {
			COLOR.a *= smoothstep(0.0, feather, to_end);
		} else if (to_end < 0.0) {
			COLOR.a = 0.0;
		}
	}
}
