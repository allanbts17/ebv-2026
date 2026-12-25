class_name LockBody
extends Control
## Cuerpo de madera y arco metálico del candado. `opening` levanta y gira el arco al resolverlo.

const SHACKLE_HEIGHT := 104.0
const SHACKLE_THICKNESS := 34.0
const ARCH_STEPS := 32

const METAL_OUTLINE := Color("594a3c")
const METAL_SHADOW := Color("7c6b5a")
const METAL := Color("a2907c")
const METAL_LIGHT := Color("cfc0ab")
const METAL_SPECULAR := Color(1.0, 0.98, 0.92, 0.72)

const COLLAR_FILL := Color("b68545")
const COLLAR_LIGHT := Color("e2b974")
const SOCKET_HOLE := Color("3b2512")

const WOOD := Color("a8713f")
const WOOD_EDGE := Color("65411f")
const WOOD_LINE := Color("8b572b")
const WOOD_LIGHT := Color("c89152")
const WOOD_SHADE := Color(0.28, 0.15, 0.05, 0.18)
const SHADOW := Color(0.24, 0.14, 0.06, 0.16)
const RIVET := Color("e7b75f")
const RIVET_SHINE := Color("fff2c6")

var opening: float = 0.0:
	set(value):
		opening = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var half := minf(84.0, size.x * 0.22)
	var center_x := size.x / 2.0
	_draw_shackle(center_x, half)
	_draw_body()
	_draw_collars(center_x, half)


func _draw_shackle(center_x: float, half: float) -> void:
	var arch_rx := half
	var arch_ry := 46.0
	var spring_y := SHACKLE_HEIGHT - 20.0
	var pivot := Vector2(center_x + half, SHACKLE_HEIGHT)
	var lift_y := 20.0 * opening
	var lift := Vector2(0.0, -lift_y)
	var tilt := 0.07 * opening

	var right_bottom_y := maxf(lift_y - 2.0, -2.0)
	var left_bottom_y := -4.0
	var spring_local_y := spring_y - pivot.y

	var points := PackedVector2Array()
	points.append(Vector2(0.0, right_bottom_y))
	for step in ARCH_STEPS + 1:
		var angle := -PI * step / float(ARCH_STEPS)
		points.append(Vector2(-arch_rx + arch_rx * cos(angle), spring_local_y + arch_ry * sin(angle)))
	var left_tip := Vector2(-arch_rx * 2.0, left_bottom_y)
	points.append(left_tip)

	var draw_tip_cap := opening > 0.05

	# Sombra suave detrás del arco.
	draw_set_transform(pivot + lift + Vector2(3.0, 4.0), tilt)
	_draw_shackle_stroke(points, left_tip, SHADOW, SHACKLE_THICKNESS + 6.0, draw_tip_cap)

	# Arco metálico con volumen cilíndrico (contorno, sombra, base y brillo superior izquierdo).
	draw_set_transform(pivot + lift, tilt)
	_draw_shackle_stroke(points, left_tip, METAL_OUTLINE, SHACKLE_THICKNESS + 7.0, draw_tip_cap)
	_draw_shackle_stroke(points, left_tip, METAL_SHADOW, SHACKLE_THICKNESS, draw_tip_cap)
	_draw_shackle_stroke(_offset_points(points, Vector2(-1.5, -2.0)), left_tip + Vector2(-1.5, -2.0), METAL, SHACKLE_THICKNESS - 6.0, draw_tip_cap)
	var highlight_points := points.slice(0, points.size() - 1)
	highlight_points.append(left_tip + Vector2(0.0, -4.0))
	draw_polyline(_offset_points(highlight_points, Vector2(-2.4, -3.2)), METAL_LIGHT, 8.5, true)

	# Reflejo especular en el hombro izquierdo del arco (estilo ilustración).
	var shine := PackedVector2Array()
	for step in 9:
		var t := float(step) / 8.0
		var angle := lerpf(-0.84 * PI, -0.54 * PI, t)
		shine.append(Vector2(-arch_rx + arch_rx * cos(angle), spring_local_y + arch_ry * sin(angle)) + Vector2(-4.0, -5.0))
	draw_polyline(shine, METAL_SPECULAR, 5.5, true)
	draw_circle(shine[0], 2.75, METAL_SPECULAR, true, -1.0, true)
	draw_circle(shine[shine.size() - 1], 2.75, METAL_SPECULAR, true, -1.0, true)

	draw_set_transform(Vector2.ZERO)


func _draw_body() -> void:
	var body := Rect2(0.0, SHACKLE_HEIGHT, size.x, size.y - SHACKLE_HEIGHT)

	# Sombra suave bajo el cuerpo del candado.
	var drop := TriviaPalette.make_box(SHADOW, Color.TRANSPARENT)
	drop.set_border_width_all(0)
	drop.set_corner_radius_all(30)
	draw_style_box(drop, Rect2(body.position + Vector2(0.0, 6.0), body.size))

	var box := TriviaPalette.make_box(WOOD, WOOD_EDGE)
	box.set_border_width_all(6)
	box.set_corner_radius_all(30)
	draw_style_box(box, body)

	# Bisel superior cálido y sombra inferior sutil.
	var top_bevel := TriviaPalette.make_box(Color(1.0, 0.92, 0.78, 0.14), Color.TRANSPARENT)
	top_bevel.set_border_width_all(0)
	top_bevel.set_corner_radius_all(24)
	draw_style_box(top_bevel, Rect2(body.position + Vector2(8.0, 7.0), Vector2(body.size.x - 16.0, 18.0)))

	var bottom_shade := TriviaPalette.make_box(WOOD_SHADE, Color.TRANSPARENT)
	bottom_shade.set_border_width_all(0)
	bottom_shade.set_corner_radius_all(24)
	draw_style_box(bottom_shade, Rect2(Vector2(body.position.x + 8.0, body.end.y - 24.0), Vector2(body.size.x - 16.0, 17.0)))

	var highlight := TriviaPalette.make_box(Color.TRANSPARENT, WOOD_LIGHT)
	highlight.set_corner_radius_all(22)
	highlight.set_border_width_all(3)
	draw_style_box(highlight, body.grow(-12.0))

	for line in range(1, 5):
		var y := body.position.y + body.size.y * line / 5.0
		draw_line(Vector2(18.0, y), Vector2(size.x - 18.0, y), WOOD_LINE, 3.0, true)
		draw_line(Vector2(18.0, y + 2.5), Vector2(size.x - 18.0, y + 2.5), Color(1.0, 0.9, 0.74, 0.12), 1.5, true)

	for x: float in [25.0, size.x - 25.0]:
		for y: float in [body.position.y + 25.0, body.end.y - 25.0]:
			draw_circle(Vector2(x, y + 1.0), 8.5, WOOD_EDGE, true, -1.0, true)
			draw_circle(Vector2(x, y), 6.0, RIVET, true, -1.0, true)
			draw_circle(Vector2(x - 1.8, y - 1.8), 2.0, RIVET_SHINE, true, -1.0, true)


func _draw_collars(center_x: float, half: float) -> void:
	var collar_w := SHACKLE_THICKNESS + 20.0
	var collar_h := 16.0
	var collar_y := SHACKLE_HEIGHT - 8.0
	for side: float in [-1.0, 1.0]:
		var cx := center_x + side * half
		var rect := Rect2(cx - collar_w / 2.0, collar_y, collar_w, collar_h)
		# Hueco oscuro visible cuando sale la pata izquierda.
		if side < 0.0 and opening > 0.25:
			var hole := Rect2(cx - (SHACKLE_THICKNESS - 2.0) / 2.0, collar_y - 3.0, SHACKLE_THICKNESS - 2.0, 8.0)
			var hole_box := TriviaPalette.make_box(SOCKET_HOLE, Color.TRANSPARENT)
			hole_box.set_border_width_all(0)
			hole_box.set_corner_radius_all(4)
			draw_style_box(hole_box, hole)
		var collar := TriviaPalette.make_box(COLLAR_FILL, WOOD_EDGE)
		collar.set_border_width_all(4)
		collar.set_corner_radius_all(7)
		draw_style_box(collar, rect)
		draw_line(
			Vector2(rect.position.x + 8.0, rect.position.y + 5.0),
			Vector2(rect.end.x - 8.0, rect.position.y + 5.0),
			COLLAR_LIGHT, 2.5, true
		)


func _draw_shackle_stroke(points: PackedVector2Array, tip: Vector2, color: Color, width: float, capped: bool) -> void:
	draw_polyline(points, color, width, true)
	if capped:
		draw_circle(tip, width / 2.0, color, true, -1.0, true)


func _offset_points(points: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	var shifted := PackedVector2Array()
	shifted.resize(points.size())
	for index in points.size():
		shifted[index] = points[index] + offset
	return shifted

