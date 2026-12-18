shader_type canvas_item;

// Deformación suave a 60 FPS sobre un único cuerpo maestro (4×1 parpadeo quirúrgico).
// Pies 100% fijos al suelo; pecho y hombros respiran con fluidez; cabeza y ojos giran juntos;
// brillo opcional recorriendo el lente de la lupa de la exploradora.

uniform float time_sec = 0.0;
uniform int frame_index = 0;
uniform int frame_count = 4;
uniform float breath_period = 3.2;
uniform float breath_lift = 0.0085;
uniform float chest_expand = 0.006;
uniform float head_tilt = 0.014;
uniform float sway_period = 4.6;
uniform float sway_amp = 0.004;
uniform bool lens_glint_enabled = false;
uniform vec2 lens_center = vec2(0.835, 0.285);
uniform float lens_radius = 0.095;

void fragment() {
	vec2 uv = UV;
	float safe_period = max(breath_period, 0.5);
	float safe_sway_period = max(sway_period, 0.5);

	float breath = 0.5 - 0.5 * cos(time_sec * 6.2831853 / safe_period);
	float sway = sin(time_sec * 6.2831853 / safe_sway_period);

	// 1. Pies (y > 0.84) completamente bloqueados al suelo (peso 0.0).
	float body_mask = smoothstep(0.84, 0.44, uv.y);

	// 2. Micro-balanceo lateral sutil pivoteando en las suelas (0.5, 0.985).
	float sway_mask = smoothstep(0.92, 0.20, uv.y);
	uv.x -= sway * sway_amp * sway_mask;

	// 3. Respiración vertical suave y leve expansión del pecho alrededor del centro.
	uv.y += breath * breath_lift * body_mask;
	float chest_mask = smoothstep(0.66, 0.44, uv.y) * smoothstep(0.24, 0.42, uv.y);
	uv.x = 0.5 + (uv.x - 0.5) / (1.0 + breath * chest_expand * chest_mask);

	// 4. Inclinación muy sutil de la cabeza alrededor del cuello (0.5, 0.30).
	// Al transformar UV del rostro y sombrero juntos, los ojos parpadeantes nunca se desfasan.
	float head_mask = smoothstep(0.36, 0.24, uv.y);
	float angle = -sin(time_sec * 6.2831853 / (safe_sway_period * 1.15)) * head_tilt * head_mask;
	vec2 neck_pivot = vec2(0.5, 0.30);
	vec2 rel = uv - neck_pivot;
	float ca = cos(angle);
	float sa = sin(angle);
	uv = neck_pivot + vec2(rel.x * ca - rel.y * sa, rel.x * sa + rel.y * ca);

	// Recorte estricto del fotograma para evitar sangrado desde celdas vecinas en la tira 4×1.
	if (uv.x < 0.002 || uv.x > 0.998 || uv.y < 0.002 || uv.y > 0.998) {
		COLOR = vec4(0.0);
	} else {
		float fcount = float(max(frame_count, 1));
		float findex = float(clamp(frame_index, 0, max(frame_count - 1, 0)));
		vec2 atlas_uv = vec2((findex + uv.x) / fcount, uv.y);
		vec4 tex = texture(TEXTURE, atlas_uv);

		// Destello diagonal periódico sobre el cristal claro de la lupa.
		if (lens_glint_enabled && tex.a > 0.2) {
			float dist = length(uv - lens_center);
			float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
			float glass_mask = smoothstep(lens_radius, lens_radius * 0.72, dist) * smoothstep(0.62, 0.78, lum);
			float cycle = fract(time_sec / 4.2);
			float sweep = mix(-0.18, 0.18, clamp(cycle * 3.8, 0.0, 1.0));
			float active = step(cycle, 0.28);
			float band = smoothstep(0.045, 0.0, abs((uv.x - lens_center.x) + (uv.y - lens_center.y) - sweep));
			tex.rgb = mix(tex.rgb, vec3(1.0, 0.99, 0.93), band * glass_mask * active * 0.58);
		}

		COLOR = tex;
	}
}
