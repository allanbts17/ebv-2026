shader_type canvas_item;
// Franja de luz diagonal que cruza un botón, recortada a sus esquinas redondeadas.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float band_width : hint_range(0.01, 0.5) = 0.09;
uniform float sheen_alpha : hint_range(0.0, 1.0) = 0.4;
uniform float slant = 0.45;
uniform float corner_radius = 28.0;
uniform vec2 rect_size = vec2(200.0, 80.0);

void fragment() {
	vec2 at = UV * rect_size;
	vec2 corner = abs(at - rect_size * 0.5) - rect_size * 0.5 + corner_radius;
	float edge = length(max(corner, 0.0)) + min(max(corner.x, corner.y), 0.0) - corner_radius;
	float reach = 1.0 + band_width * 2.0 + slant * rect_size.y / rect_size.x;
	float along = (at.x + at.y * slant) / rect_size.x;
	float band = 1.0 - smoothstep(0.0, band_width, abs(along - progress * reach + band_width));
	COLOR = vec4(1.0, 1.0, 1.0, band * sheen_alpha * (1.0 - smoothstep(-2.0, 0.0, edge)));
}
