shader_type canvas_item;

// Desvanece nubes, aves y viento (MapAmbientLayer) en los extremos del paisaje, con la misma curva
// que map_extension.gdshader, cuando la pantalla es más ancha que el panorama.
// Extremos izquierdo y derecho del paisaje y ancho del desvanecido, en fracciones de la ventana.
uniform vec2 ends = vec2(0.0, 1.0);
uniform float feather = 0.1;

void fragment() {
	COLOR.a *= smoothstep(0.0, feather, min(SCREEN_UV.x - ends.x, ends.y - SCREEN_UV.x));
}
