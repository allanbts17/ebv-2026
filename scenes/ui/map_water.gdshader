shader_type canvas_item;
render_mode unshaded;

#include "res://scenes/ui/map_water.gdshaderinc"

// Agua viva sobre la ilustración de un mapa (MapWaterLayer). Cubre exactamente el rectángulo
// visible del mapa y solo pinta donde la máscara lo indica: R, ríos y lagunas; G, cascadas y su
// espuma. Fuera de la máscara es transparente, así que puentes, rocas, palmeras y caminos quedan
// intactos.

uniform sampler2D map_texture : filter_linear, repeat_disable;
uniform sampler2D water_mask : filter_linear, repeat_disable;
// Segundos de animación; los lleva el script para poder congelarlos con «Menos movimiento».
uniform float phase = 0.0;
// Medida de la ilustración en píxeles, para que las ondas no se estiren.
uniform vec2 map_pixels = vec2(756.0, 1344.0);
// Fracciones del ancho entre las que el mapa aparece sobre su panorama (ImageBoard.get_seam_fade);
// más afuera, el agua la pinta el paisaje lateral.
uniform vec2 edge_fade = vec2(0.0);
// Dirección media de la corriente en la pantalla (hacia abajo y un poco de lado).
uniform vec2 flow = vec2(0.3, 1.0);

void fragment() {
	float edge = 1.0;
	if (edge_fade.y > 0.0) {
		edge = clamp((min(UV.x, 1.0 - UV.x) - edge_fade.x) / (edge_fade.y - edge_fade.x), 0.0, 1.0);
	}
	COLOR = edge > 0.0 ? map_water(map_texture, water_mask, UV, map_pixels, UV * map_pixels, phase, flow) : vec4(0.0);
	COLOR.a *= edge;
}
