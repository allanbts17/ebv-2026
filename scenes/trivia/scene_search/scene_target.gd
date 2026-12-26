class_name SceneTarget
extends Button
## Zona táctil sobre la ilustración de «Encuentra en la escena». Sin marcar es invisible para no
## delatar el objetivo. Encontrada se rodea con un óvalo verde ajustado al objetivo, sin texto ni
## símbolos que tapen el dibujo; la ayuda lo señala con un óvalo azul punteado. La misma escena marca
## en rojo dónde tocó el niño al equivocarse.

enum State { HIDDEN, FOUND, HINTED, MISSED }

const MARKS := {
	State.HIDDEN: OvalMark.Kind.NONE,
	State.FOUND: OvalMark.Kind.CORRECT,
	State.HINTED: OvalMark.Kind.HINT,
	State.MISSED: OvalMark.Kind.WRONG,
}
## El óvalo rodea la zona por fuera, para no pisar el objetivo.
const OVAL_SCALE := 1.12

## Índice del objetivo en los datos; NONE para la marca de error.
var target_index: int = SceneSearchProgress.NONE
var target_name: String = ""
var state: State = State.HIDDEN
var _own_area := Rect2()
## Parte ya trazada del óvalo.
var _progress: float = 1.0
var _trace: Tween
var _all_areas: Array[Rect2] = []


func _ready() -> void:
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, StyleBoxEmpty.new())


func setup(index: int, name_text: String) -> void:
	target_index = index
	target_name = name_text
	set_state(State.HIDDEN)


func set_state(new_state: State) -> void:
	if new_state != state:
		if _trace != null:
			_trace.kill()
		_trace = OvalMark.trace(self, _set_progress, MARKS[new_state])
	state = new_state
	accessibility_name = "Encontrado: %s" % target_name if new_state == State.FOUND else ""
	queue_redraw()


## Zonas reales, en coordenadas del padre: la propia y las de todas. Un toque en la zona real de
## una vecina le corresponde a ella, aunque esta zona agrandada la cubra.
func set_touch_areas(own: Rect2, all_areas: Array[Rect2]) -> void:
	_own_area = own
	_all_areas = all_areas
	queue_redraw()


## El óvalo visible, en coordenadas propias: sigue la zona real, no la táctil agrandada.
func get_oval_rect() -> Rect2:
	var oval_size := _own_area.size * OVAL_SCALE
	return Rect2(_own_area.get_center() - oval_size / 2.0 - position, oval_size)


func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(point) and ImageFitting.owns_search_point(point + position, _own_area, _all_areas)


func _draw() -> void:
	OvalMark.draw_oval(self, get_oval_rect(), MARKS[state], _progress)


func _set_progress(value: float) -> void:
	_progress = value
	queue_redraw()
