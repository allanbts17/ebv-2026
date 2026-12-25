extends PanelContainer
## Cinta decorativa, no interactiva. Se dibuja a escala de la portada,
## con el texto editable encima y los pliegues detrás del paño central.

const OUTLINE := Color("#855323")
const TAIL := Color("#DEA14D")
const FOLD := Color("#B87C34")
const FACE := Color("#F8D18B")


func _ready() -> void:
	resized.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var left := PackedVector2Array([
		Vector2(0.016, 0.32), Vector2(0.19, 0.25),
		Vector2(0.19, 0.85), Vector2(0.016, 0.93), Vector2(0.064, 0.62)
	])
	_draw_shape(left, TAIL)
	_draw_shape(_mirrored(left), TAIL)
	var fold := PackedVector2Array([
		Vector2(0.10, 0.80), Vector2(0.19, 0.85), Vector2(0.19, 0.61)
	])
	_draw_shape(fold, FOLD)
	_draw_shape(_mirrored(fold), FOLD)
	# Curva suave y continua; sin bisel ni sombra de botón.
	var face := PackedVector2Array()
	for i in range(17):
		var t := float(i) / 16.0
		face.append(Vector2(lerpf(0.10, 0.90, t), 0.24 - 0.115 * 4.0 * t * (1.0 - t)))
	for i in range(16, -1, -1):
		var t := float(i) / 16.0
		face.append(Vector2(lerpf(0.10, 0.90, t), 0.84 - 0.115 * 4.0 * t * (1.0 - t)))
	_draw_shape(face, FACE)


func _mirrored(points: PackedVector2Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for p in points:
		result.append(Vector2(1.0 - p.x, p.y))
	return result


func _draw_shape(points: PackedVector2Array, fill: Color) -> void:
	var scaled := PackedVector2Array()
	for p in points:
		scaled.append(p * size)
	draw_colored_polygon(scaled, fill)
	scaled.append(scaled[0])
	draw_polyline(scaled, OUTLINE, maxf(1.5, size.x * 0.005), true)
