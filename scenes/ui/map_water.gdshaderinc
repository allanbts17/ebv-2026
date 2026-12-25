// Agua viva sobre la ilustración de un mapa. La usan la capa del mapa (map_water.gdshader) y su
// paisaje lateral (map_extension.gdshader) con las mismas coordenadas, para que la corriente
// cruce la unión sin cortes. Máscara: R, ríos y lagunas; G, cascadas y su espuma. Además, los
// efectos se limitan a los píxeles con color de agua (turquesa o espuma).

const vec3 AQUA = vec3(0.55, 0.95, 0.92);
const vec3 SHINE = vec3(0.92, 1.0, 1.0);

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 s = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, s.x), mix(c, d, s.x), s.y);
}

// `uv` es la posición en `art` y `water_mask`, de `art_pixels` píxeles; `pixel`, la posición en
// píxeles desde la esquina del mapa. Devuelve el color del agua y su opacidad.
vec4 map_water(sampler2D art, sampler2D water_mask, vec2 uv, vec2 art_pixels, vec2 pixel, float phase, vec2 flow) {
	vec4 mask = texture(water_mask, uv);
	float river = mask.r;
	float fall = mask.g;
	float wet = max(river, fall);
	if (wet < 0.01) {
		return vec4(0.0);
	}
	// Coordenadas en «decenas de píxeles» del mapa, iguales en ambos ejes.
	vec2 p = pixel / 40.0;
	vec2 dir = normalize(flow);
	vec2 across = vec2(-dir.y, dir.x);
	// Corriente: el ruido avanza a lo largo del cauce.
	vec2 q = vec2(dot(p, across), dot(p, dir)) - vec2(0.0, phase * 0.55);
	float n1 = noise(q * vec2(1.6, 0.7));
	float n2 = noise(q * vec2(1.1, 0.5) + vec2(7.3, 2.1) - vec2(phase * 0.12, 0.0));
	vec2 wobble = (vec2(n1, n2) - 0.5) * 2.0 * 1.4 * river;
	// Cascada: cae deprisa en vertical, con un leve vaivén lateral.
	float drop = p.y * 2.2 - phase * 3.2;
	wobble.x += sin(drop * 3.0 + p.x * 5.0) * 0.6 * fall;
	vec2 shifted = uv + wobble / art_pixels;
	// Nunca toma color de fuera del agua (orillas, rocas, el puente).
	vec4 mask_shifted = texture(water_mask, shifted);
	if (max(mask_shifted.r, mask_shifted.g) < 0.5) {
		shifted = uv;
	}
	vec3 base = texture(art, shifted).rgb;
	vec3 original = texture(art, uv).rgb;
	float light = dot(original, vec3(0.299, 0.587, 0.114));
	// Solo el turquesa del agua (más azul que rojo) o la espuma clara reciben efectos.
	float watery = smoothstep(0.06, 0.22, original.b - original.r);
	float foamy = smoothstep(0.72, 0.9, light);
	vec3 color = base;

	// Río y laguna: ondas suaves con brillos aguamarina y destellos que viajan con la corriente.
	float river_amount = river * watery;
	float swell = noise(q * vec2(0.9, 0.45) + vec2(3.1, 0.0));
	color = mix(color, color * 0.9 + AQUA * 0.18, river_amount * smoothstep(0.35, 0.8, swell) * 0.55);
	float ripple = noise(q * vec2(2.6, 0.9) + vec2(0.0, phase * 0.15));
	float streak = smoothstep(0.66, 0.8, ripple) * (1.0 - smoothstep(0.8, 0.95, ripple));
	color += SHINE * streak * 0.2 * river_amount;
	float glint = noise(p * 2.4 + vec2(phase * 0.35, -phase * 0.6));
	float twinkle = 0.5 + 0.5 * sin(phase * 4.0 + hash(floor(p * 2.4)) * 6.28);
	color += SHINE * smoothstep(0.85, 0.95, glint) * twinkle * 0.38 * river_amount;

	// Cascada y espuma: rayas claras que caen y una espuma que respira.
	float fall_amount = fall * max(watery, foamy);
	float rain = noise(vec2(p.x * 3.2, drop));
	color += SHINE * smoothstep(0.55, 0.85, rain) * 0.38 * fall_amount * (1.0 - foamy * 0.6);
	float bubbles = noise(p * 3.0 + vec2(0.0, -phase * 0.8));
	float breath = 0.5 + 0.5 * sin(phase * 2.6 + bubbles * 5.0);
	color = mix(color, SHINE, foamy * fall * breath * 0.3);

	float strength = max(river_amount, fall_amount);
	return vec4(clamp(color, 0.0, 1.0), wet * clamp(strength * 1.5, 0.0, 1.0));
}
