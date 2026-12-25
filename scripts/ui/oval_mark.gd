class_name OvalMark
extends Control
## Óvalo que rodea un objeto de una ilustración sin taparlo: verde si es correcto, rojo si no y azul
## punteado para la ayuda. El verde y el rojo son finos y translúcidos, para que se siga viendo el
## dibujo; la ayuda resalta, porque hay que encontrarla. Lo dibujan las búsquedas (`SceneTarget`) y la excavación.

enum Kind { NONE, CORRECT, WRONG, HINT }

const EDGES := {
	Kind.CORRECT: Color("397d32"),
	Kind.WRONG: Color("c23b22"),
	Kind.HINT: UiPalette.FOCUS,
}
const HALO := Color(1.0, 1.0, 1.0, 0.8)
const EDGE_WIDTH := 5.0
const HALO_WIDTH := 9.0
const SOFT_EDGE_ALPHA := 0.6
const SOFT_HALO_ALPHA := 0.25
const SOFT_EDGE_WIDTH := 2.5
const SOFT_HALO_WIDTH := 5.0
const SEGMENTS := 64
## Tramos del óvalo punteado: uno sí y uno no.
const DASH_SEGMENTS := 2
const DRAW_SECONDS := 0.26

var kind: Kind = Kind.NONE:
	set(value):
		var is_new := value != kind
		kind = value
		if is_new:
			_tween = trace(self, _set_progress, kind)
		queue_redraw()
var _progress: float = 1.0
var _tween: Tween:
	set(value):
		if _tween != null:
			_tween.kill()
		_tween = value


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_oval(self, Rect2(Vector2.ZERO, size), kind, _progress)


func _set_progress(value: float) -> void:
	_progress = value
	queue_redraw()


## Traza el óvalo de principio a fin: llama a `set_progress` de 0 a 1. La ayuda aparece entera.
static func trace(canvas: CanvasItem, set_progress: Callable, oval_kind: Kind) -> Tween:
	if not canvas.is_inside_tree() or JuiceFx.reduce_motion or oval_kind not in [Kind.CORRECT, Kind.WRONG]:
		set_progress.call(1.0)
		return null
	set_progress.call(0.0)
	var tween := canvas.create_tween()
	tween.tween_method(set_progress, 0.0, 1.0, DRAW_SECONDS)
	return tween


## Un halo claro debajo distingue el óvalo sobre cualquier color de la ilustración.
static func draw_oval(canvas: CanvasItem, oval: Rect2, oval_kind: Kind, progress: float = 1.0) -> void:
	if oval_kind == Kind.NONE or progress <= 0.0:
		return
	var points := PackedVector2Array()
	for index in SEGMENTS + 1:
		points.append(oval.get_center() + Vector2.from_angle(TAU * progress * index / SEGMENTS - PI / 2.0) * oval.size / 2.0)
	if oval_kind != Kind.HINT:
		_draw_line(canvas, points, oval_kind)
		return
	for start in range(0, SEGMENTS, DASH_SEGMENTS * 2):
		_draw_line(canvas, points.slice(start, start + DASH_SEGMENTS + 1), oval_kind)


static func _draw_line(canvas: CanvasItem, points: PackedVector2Array, oval_kind: Kind) -> void:
	if oval_kind == Kind.HINT:
		canvas.draw_polyline(points, HALO, HALO_WIDTH, true)
		canvas.draw_polyline(points, EDGES[oval_kind], EDGE_WIDTH, true)
		return
	canvas.draw_polyline(points, Color(HALO, SOFT_HALO_ALPHA), SOFT_HALO_WIDTH, true)
	canvas.draw_polyline(points, Color(EDGES[oval_kind], SOFT_EDGE_ALPHA), SOFT_EDGE_WIDTH, true)
