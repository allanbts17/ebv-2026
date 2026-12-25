extends PanelContainer
## Cinta de pergamino decorativa, no interactiva. Se dibuja a escala de la
## portada con extremos enrollados, muescas sutiles y lema arqueado editable.

const OUTLINE := Color("#5E3616")
const SHADOW := Color(0.28, 0.16, 0.08, 0.22)

const FACE_BASE := Color("#FBD990")
const FACE_HIGHLIGHT := Color(1.0, 0.95, 0.80, 0.78)
const FACE_SHADE := Color(0.92, 0.70, 0.34, 0.70)
const FACE_EDGE_SHADE := Color(0.84, 0.58, 0.24, 0.42)

const ROLL_BACK := Color("#9E6224")
const ROLL_BODY := Color("#E9AF54")
const ROLL_HIGHLIGHT := Color("#FCE3A6")
const ROLL_SHADE := Color("#C98830")
const ROLL_HOLLOW := Color("#7D4918")
const CREASE := Color(0.65, 0.39, 0.14, 0.42)
const TEXT_HIGHLIGHT := Color(1.0, 0.95, 0.82, 0.65)

const FACE_LEFT_TOP := 0.092
const FACE_LEFT_BOT := 0.114
const FACE_RIGHT_TOP := 1.0 - FACE_LEFT_TOP
const FACE_RIGHT_BOT := 1.0 - FACE_LEFT_BOT
const TOP_BASE := 0.285
const BOT_BASE := 0.825
const ARCH_RISE := 0.195

const TOP_NICKS: Array[Vector3] = [
	Vector3(0.26, 0.015, 0.045),
	Vector3(0.73, 0.014, 0.042),
]
const BOT_NICKS: Array[Vector3] = [
	Vector3(0.17, 0.014, 0.042),
	Vector3(0.55, 0.016, 0.048),
	Vector3(0.82, 0.013, 0.038),
]


func _ready() -> void:
	resized.connect(queue_redraw)
	var tagline := _get_tagline()
	if tagline != null:
		tagline.self_modulate.a = 0.0
	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var tagline := _get_tagline()
	if tagline != null and tagline.self_modulate.a > 0.0:
		tagline.self_modulate.a = 0.0

	var stroke := maxf(2.0, size.x * 0.0045)
	var thin_stroke := maxf(1.2, stroke * 0.60)

	var left_back := _left_back_fold()
	var left_roll := _left_roll_body()
	var face := _build_face_polygon()

	# 1. Sombra suave proyectada detrás de todo el pergamino.
	_draw_soft_shadow(left_roll, _mirrored(left_roll), face)

	# 2. Pliegues traseros donde el pergamino gira hacia los rollos.
	_draw_filled_outlined(left_back, ROLL_BACK, stroke)
	_draw_filled_outlined(_mirrored(left_back), ROLL_BACK, stroke)

	# 3. Extremos enrollados (izquierdo y derecho).
	_draw_scroll_roll(false, stroke, thin_stroke)
	_draw_scroll_roll(true, stroke, thin_stroke)

	# 4. Paño central arqueado con planos de luz, sombra y muescas orgánicas.
	_draw_main_face(face, stroke, thin_stroke)

	# 5. Lema editable siguiendo la curva del pergamino.
	_draw_arched_tagline()


func _arch_offset(t: float) -> float:
	return ARCH_RISE * 4.0 * t * (1.0 - t)


func _arch_top(t: float) -> float:
	return TOP_BASE - _arch_offset(t)


func _arch_bot(t: float) -> float:
	return BOT_BASE - _arch_offset(t)


func _face_x(t: float, v: float) -> float:
	var left_x := lerpf(FACE_LEFT_TOP, FACE_LEFT_BOT, v)
	var right_x := lerpf(FACE_RIGHT_TOP, FACE_RIGHT_BOT, v)
	return lerpf(left_x, right_x, t)


func _build_face_polygon() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var top_pts := _sample_arch_edge(true, TOP_NICKS)
	var bot_pts := _sample_arch_edge(false, BOT_NICKS)
	for p in top_pts:
		pts.append(p)
	for i in range(bot_pts.size() - 1, -1, -1):
		pts.append(bot_pts[i])
	return pts


func _sample_arch_edge(is_top: bool, nicks: Array[Vector3]) -> PackedVector2Array:
	const SAMPLES := 36
	var ts: Array[float] = []
	for i in range(SAMPLES + 1):
		ts.append(float(i) / float(SAMPLES))
	for nick in nicks:
		var center := nick.x
		var half_w := nick.y * 0.5
		ts.append(clampf(center - half_w, 0.01, 0.99))
		ts.append(clampf(center, 0.01, 0.99))
		ts.append(clampf(center + half_w, 0.01, 0.99))
	ts.sort()

	var result := PackedVector2Array()
	var last_t := -1.0
	var v := 0.0 if is_top else 1.0
	for t in ts:
		if absf(t - last_t) < 0.0015:
			continue
		last_t = t
		var x := _face_x(t, v)
		var y := _arch_top(t) if is_top else _arch_bot(t)
		for nick in nicks:
			var dist := absf(t - nick.x)
			var half_w := nick.y * 0.5
			if dist < half_w:
				var factor := 1.0 - dist / half_w
				y += (nick.z if is_top else -nick.z) * factor
		result.append(Vector2(x, y))
	return result


func _build_arch_band(top_frac: float, bot_frac: float, t_start: float = 0.0, t_end: float = 1.0) -> PackedVector2Array:
	const STEPS := 24
	var pts := PackedVector2Array()
	for i in range(STEPS + 1):
		var t := lerpf(t_start, t_end, float(i) / float(STEPS))
		var x := _face_x(t, top_frac)
		var y := lerpf(_arch_top(t), _arch_bot(t), top_frac)
		pts.append(Vector2(x, y))
	for i in range(STEPS, -1, -1):
		var t := lerpf(t_start, t_end, float(i) / float(STEPS))
		var x := _face_x(t, bot_frac)
		var y := lerpf(_arch_top(t), _arch_bot(t), bot_frac)
		pts.append(Vector2(x, y))
	return pts


func _left_back_fold() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.092, 0.72),
		Vector2(0.148, 0.78),
		Vector2(0.136, 0.925),
		Vector2(0.076, 0.905),
	])


func _left_roll_body() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.096, 0.285),
		Vector2(0.084, 0.235),
		Vector2(0.068, 0.212),
		Vector2(0.056, 0.212),
		Vector2(0.052, 0.244),
		Vector2(0.042, 0.220),
		Vector2(0.026, 0.252),
		Vector2(0.015, 0.318),
		Vector2(0.013, 0.390),
		Vector2(0.022, 0.540),
		Vector2(0.036, 0.715),
		Vector2(0.052, 0.865),
		Vector2(0.066, 0.930),
		Vector2(0.088, 0.950),
		Vector2(0.110, 0.925),
		Vector2(0.122, 0.835),
	])


func _left_roll_highlight() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.086, 0.280),
		Vector2(0.070, 0.232),
		Vector2(0.042, 0.242),
		Vector2(0.024, 0.335),
		Vector2(0.028, 0.510),
		Vector2(0.042, 0.690),
		Vector2(0.056, 0.815),
		Vector2(0.070, 0.785),
		Vector2(0.058, 0.570),
		Vector2(0.054, 0.370),
	])


func _left_roll_shade() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.076, 0.305),
		Vector2(0.096, 0.292),
		Vector2(0.118, 0.830),
		Vector2(0.088, 0.865),
		Vector2(0.074, 0.575),
	])


func _ellipse_points(center: Vector2, radii: Vector2, segments: int = 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segments)
	for i in range(segments):
		var a := TAU * float(i) / float(segments)
		pts[i] = center + Vector2(cos(a) * radii.x, sin(a) * radii.y)
	return pts


func _left_roll_spiral() -> PackedVector2Array:
	var pts := PackedVector2Array()
	const STEPS := 18
	for i in range(STEPS + 1):
		var u := float(i) / float(STEPS)
		var angle := lerpf(2.55, -2.65, u)
		var rx := lerpf(0.024, 0.008, u)
		var ry := lerpf(0.068, 0.024, u)
		pts.append(Vector2(0.090 + cos(angle) * rx, 0.862 + sin(angle) * ry))
	return pts


func _draw_scroll_roll(mirrored: bool, stroke: float, thin_stroke: float) -> void:
	var body := _maybe_mirror(_left_roll_body(), mirrored)
	var hi := _maybe_mirror(_left_roll_highlight(), mirrored)
	var sh := _maybe_mirror(_left_roll_shade(), mirrored)
	var lip := _maybe_mirror(_ellipse_points(Vector2(0.090, 0.862), Vector2(0.032, 0.088), 18), mirrored)
	var hollow := _maybe_mirror(_ellipse_points(Vector2(0.091, 0.864), Vector2(0.020, 0.054), 16), mirrored)
	var spiral := _maybe_mirror(_left_roll_spiral(), mirrored)

	_draw_poly(body, ROLL_BODY)
	_draw_poly(hi, ROLL_HIGHLIGHT)
	_draw_poly(sh, ROLL_SHADE)
	_draw_outline(body, OUTLINE, stroke)

	_draw_poly(lip, ROLL_BODY)
	_draw_outline(lip, OUTLINE, thin_stroke)
	_draw_poly(hollow, ROLL_HOLLOW)
	_draw_open_polyline(spiral, OUTLINE, thin_stroke)


func _draw_main_face(face: PackedVector2Array, stroke: float, thin_stroke: float) -> void:
	_draw_poly(face, FACE_BASE)

	# Banda luminosa superior y sombra inferior cálida (2-3 planos vectoriales).
	var upper_hi := _build_arch_band(0.06, 0.25, 0.03, 0.97)
	_draw_poly(upper_hi, FACE_HIGHLIGHT)
	var lower_shade := _build_arch_band(0.76, 0.96, 0.015, 0.985)
	_draw_poly(lower_shade, FACE_SHADE)

	# Sombra lateral suave junto a los extremos enrollados.
	var left_edge := _build_arch_band(0.02, 0.98, 0.0, 0.048)
	var right_edge := _build_arch_band(0.02, 0.98, 0.952, 1.0)
	_draw_poly(left_edge, FACE_EDGE_SHADE)
	_draw_poly(right_edge, FACE_EDGE_SHADE)

	# Líneas sutiles de pliegue siguiendo la inclinación natural del rollo.
	for t_crease in [0.020, 0.980]:
		var p0 := Vector2(_face_x(t_crease, 0.14), lerpf(_arch_top(t_crease), _arch_bot(t_crease), 0.14))
		var p1 := Vector2(_face_x(t_crease, 0.86), lerpf(_arch_top(t_crease), _arch_bot(t_crease), 0.86))
		draw_line(p0 * size, p1 * size, CREASE, thin_stroke, true)

	_draw_outline(face, OUTLINE, stroke)


func _draw_soft_shadow(left_roll: PackedVector2Array, right_roll: PackedVector2Array, face: PackedVector2Array) -> void:
	const LAYERS := 3
	for i in range(LAYERS, 0, -1):
		var spread := float(i) * 0.014
		var offset := Vector2(0.0, 0.038 + spread * 0.8) * size
		var alpha := SHADOW.a * (1.0 - float(i - 1) * 0.28) / float(LAYERS) * 1.45
		var col := Color(SHADOW.r, SHADOW.g, SHADOW.b, alpha)
		for shape in [left_roll, right_roll, face]:
			var shifted := PackedVector2Array()
			for p in shape:
				shifted.append(p * size + offset)
			draw_colored_polygon(shifted, col)


func _draw_arched_tagline() -> void:
	var tagline := _get_tagline()
	if tagline == null or tagline.text.is_empty():
		return
	var text := tagline.text
	var font := tagline.get_theme_font(&"font")
	if font == null:
		return
	var font_size := tagline.get_theme_font_size(&"font_size")
	var font_color := tagline.get_theme_color(&"font_color")

	var mid_left := lerpf(FACE_LEFT_TOP, FACE_LEFT_BOT, 0.5)
	var mid_right := lerpf(FACE_RIGHT_TOP, FACE_RIGHT_BOT, 0.5)
	var span_w := (mid_right - mid_left) * size.x
	var max_text_w := span_w * 0.90
	var total_w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	while total_w > max_text_w and font_size > 12:
		font_size -= 1
		total_w = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x

	var ascent := font.get_ascent(font_size)
	var descent := font.get_descent(font_size)
	var baseline_offset := (ascent - descent) * 0.5
	var emboss_shift := maxf(1.2, size.y * 0.018)

	for i in range(text.length()):
		var ch := text.substr(i, 1)
		if ch == " ":
			continue
		var prev_w := font.get_string_size(text.substr(0, i), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var next_w := font.get_string_size(text.substr(0, i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var char_w := next_w - prev_w
		var char_center := (prev_w + next_w) * 0.5
		var offset_x := char_center - total_w * 0.5
		var t := clampf(0.5 + offset_x / span_w, 0.04, 0.96)

		var cx := lerpf(mid_left, mid_right, t) * size.x
		var cy := lerpf(_arch_top(t), _arch_bot(t), 0.50) * size.y
		var dy_dt := -ARCH_RISE * 4.0 * (1.0 - 2.0 * t) * size.y
		var dx_dt := span_w
		var angle := atan2(dy_dt, dx_dt)

		draw_set_transform(Vector2(cx, cy), angle)
		font.draw_string(
			get_canvas_item(),
			Vector2(-char_w * 0.5, baseline_offset + emboss_shift),
			ch,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size,
			TEXT_HIGHLIGHT
		)
		font.draw_string(
			get_canvas_item(),
			Vector2(-char_w * 0.5, baseline_offset),
			ch,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size,
			font_color
		)

	draw_set_transform(Vector2.ZERO, 0.0)


func _get_tagline() -> Label:
	return get_node_or_null("Tagline") as Label


func _maybe_mirror(points: PackedVector2Array, mirrored: bool) -> PackedVector2Array:
	return _mirrored(points) if mirrored else points


func _mirrored(points: PackedVector2Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for p in points:
		result.append(Vector2(1.0 - p.x, p.y))
	return result


func _draw_poly(points: PackedVector2Array, fill: Color) -> void:
	var scaled := PackedVector2Array()
	for p in points:
		scaled.append(p * size)
	draw_colored_polygon(scaled, fill)


func _draw_outline(points: PackedVector2Array, color: Color, width: float) -> void:
	var scaled := PackedVector2Array()
	for p in points:
		scaled.append(p * size)
	scaled.append(scaled[0])
	draw_polyline(scaled, color, width, true)


func _draw_open_polyline(points: PackedVector2Array, color: Color, width: float) -> void:
	var scaled := PackedVector2Array()
	for p in points:
		scaled.append(p * size)
	draw_polyline(scaled, color, width, true)


func _draw_filled_outlined(points: PackedVector2Array, fill: Color, width: float) -> void:
	_draw_poly(points, fill)
	_draw_outline(points, OUTLINE, width)
