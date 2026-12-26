@tool
class_name StepProgress
extends Control
## Segmentos de avance de las cabeceras («Reto 2 de 3», «2 de 5 desafíos»). Es solo un
## refuerzo visual: el texto que lo acompaña dice el avance con palabras.

@export_range(0, 10) var total: int = 3:
	set(value):
		total = maxi(value, 0)
		filled = mini(filled, total)
		_refresh()
@export_range(0, 10) var filled: int = 0:
	set(value):
		var before := filled
		filled = clampi(value, 0, total)
		if filled > before:
			_play_growth()
		_refresh()
@export var segment_size := Vector2(32, 14):
	set(value):
		segment_size = value
		_refresh()
@export var gap: float = 6.0:
	set(value):
		gap = value
		_refresh()

## Colores de la barra de los prototipos (.steps).
@export var empty_fill := Color(1, 1, 1, 0.69)
@export var empty_edge := Color("b89a67")
@export var filled_fill := UiPalette.FOCUS
@export var filled_edge := Color("104b68")

const EDGE_WIDTH := 2.0
const GROWTH := 5.0

## Cuánto sobresale ahora el último segmento lleno.
var _growth: float = 0.0
var _growth_tween: Tween


func _play_growth() -> void:
	if Engine.is_editor_hint() or not is_inside_tree() or JuiceFx.reduce_motion:
		return
	if _growth_tween != null:
		_growth_tween.kill()
	_growth_tween = create_tween()
	_growth_tween.tween_method(_set_growth, GROWTH, 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _set_growth(value: float) -> void:
	_growth = value
	queue_redraw()


func _refresh() -> void:
	update_minimum_size()
	queue_redraw()


func _get_minimum_size() -> Vector2:
	if total == 0:
		return Vector2.ZERO
	return Vector2(total * segment_size.x + (total - 1) * gap, segment_size.y)


func _draw() -> void:
	var origin_y := (size.y - segment_size.y) / 2.0
	for index in total:
		var rect := Rect2(Vector2(index * (segment_size.x + gap), origin_y), segment_size)
		if index == filled - 1:
			rect = rect.grow(_growth)
		var box := StyleBoxFlat.new()
		var is_filled := index < filled
		box.bg_color = filled_fill if is_filled else empty_fill
		box.border_color = filled_edge if is_filled else empty_edge
		box.set_border_width_all(int(EDGE_WIDTH))
		box.set_corner_radius_all(int(segment_size.y / 2.0))
		draw_style_box(box, rect)
		if is_filled:
			var start := rect.position + Vector2(6.0, 4.0)
			var end := Vector2(rect.end.x - 6.0, start.y)
			if end.x > start.x:
				draw_line(start, end, Color.WHITE.lerp(filled_fill, 0.72), 2.0, true)

