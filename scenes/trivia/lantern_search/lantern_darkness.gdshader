shader_type canvas_item;
// Penumbra de «Busca en la oscuridad»: un círculo de luz suave y, con pistas, un brillo tenue.
// Las posiciones van en píxeles del rectángulo.

uniform vec2 rect_size = vec2(1.0);
uniform vec2 light_center = vec2(0.0);
uniform float light_radius = 100.0;
uniform float breath = 0.0;
uniform float opening : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.93;
uniform vec2 glow_center = vec2(0.0);
uniform float glow_radius = 90.0;
uniform float glow_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 point = UV * rect_size;
	float radius = light_radius * (1.0 + breath * sin(TIME * 2.2) + opening * 4.0);
	float light = 1.0 - smoothstep(radius * 0.78, radius, distance(point, light_center));
	float glow = 1.0 - smoothstep(0.0, glow_radius, distance(point, glow_center));
	float pulse = 0.6 + 0.4 * sin(TIME * 2.5);
	vec3 night = mix(vec3(0.07, 0.06, 0.13), vec3(1.0, 0.8, 0.35), glow * glow_strength * pulse);
	float warm = light * 0.10;
	COLOR = vec4(mix(night, vec3(1.0, 0.78, 0.3), light), mix(opacity, min(warm, opacity), light));
}
