shader_type canvas_item;
// Agua de «Flujo de agua», sin texturas. En los canales, UV.x es la distancia recorrida (en losetas)
// y UV.y va de una orilla a la otra (-1 a 1); en los pozos, UV es la posición desde el centro.
// El color de cada vértice lleva datos: r = orilla visible, g = distancia al frente del agua,
// b = 1 en los pozos, a = opacidad.

uniform vec3 deep : source_color = vec3(0.10, 0.45, 0.68);
uniform vec3 water : source_color = vec3(0.18, 0.62, 0.82);
uniform vec3 light : source_color = vec3(0.66, 0.89, 0.96);
uniform vec3 foam : source_color = vec3(0.95, 0.99, 1.0);
uniform float speed = 1.0;
// Losetas que abarca el valor g; igual que WaterStream.FRONT_RANGE.
uniform float front_range = 0.4;

float hash(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 f = fract(point);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x),
			mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec4 data = COLOR;
	float t = TIME * speed;
	vec3 color;
	float alpha;
	if (data.b > 0.5) {
		float radius = length(UV);
		float swirl = noise(UV * 3.0 + vec2(t * 0.5, -t * 0.7));
		float ring = sin(radius * 13.0 - t * 4.0 + swirl * 2.5);
		color = mix(water, deep, smoothstep(0.25, 1.0, radius) * 0.7);
		color = mix(color, light, smoothstep(0.72, 0.98, ring) * 0.55 * (1.0 - radius * 0.5));
		float width = fwidth(radius) * 1.5;
		alpha = 1.0 - smoothstep(1.0 - width, 1.0, radius);
	} else {
		float across = abs(UV.y);
		// El centro corre más que las orillas.
		float run = UV.x - t * 0.85 + across * across * 0.10;
		float waves = noise(vec2(run * 7.0, UV.y * 1.8));
		float streaks = noise(vec2(run * 4.0, UV.y * 4.5 + 9.0));
		float glints = noise(vec2(run * 11.0 - t * 0.6, UV.y * 5.0 + 31.0));
		color = mix(deep, water, smoothstep(0.15, 0.65, waves));
		color = mix(color, light, smoothstep(0.60, 0.80, streaks) * 0.6);
		color = mix(color, foam, smoothstep(0.80, 0.92, glints) * 0.55);
		// Sombra de la orilla y espuma que la roza.
		float shore = smoothstep(0.66, 1.0, across) * data.r;
		color = mix(color, deep * 0.85, shore * 0.6);
		color = mix(color, foam, smoothstep(0.62, 0.80, waves) * smoothstep(0.55, 0.85, across) * data.r * 0.5);
		float width = fwidth(UV.y) * 1.5;
		alpha = 1.0 - smoothstep(1.0 - width, 1.0, across);
		if (data.g < 0.999) {
			// Frente redondeado, irregular y con espuma.
			float behind = data.g * front_range - across * across * 0.10 - 0.035 * noise(vec2(UV.y * 3.0, t * 6.0));
			alpha *= smoothstep(0.0, 0.02, behind);
			float churn = 0.6 + 0.4 * noise(vec2(UV.x * 16.0, UV.y * 4.0 + t * 5.0));
			color = mix(color, foam, (1.0 - smoothstep(0.02, 0.13, behind)) * churn);
		}
	}
	COLOR = vec4(color, alpha * data.a);
}
