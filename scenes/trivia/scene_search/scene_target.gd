class_name SceneTarget
extends Button
## Zona táctil sobre la ilustración de «Encuentra en la escena». Sin marcar es invisible para no
## delatar el objetivo. Encontrada lleva borde verde y ✓; la ayuda, contorno azul punteado. Cada
## estado se lee también en su etiqueta. La misma escena marca dónde tocó el niño al equivocarse.

enum State { HIDDEN, FOUND, HINTED, MISSED }

const STATE_LOOKS := {
	State.HIDDEN: {"zone": OverlayZoneStyle.Kind.NONE, "status": "", "badge": -1},
	State.FOUND: {"zone": OverlayZoneStyle.Kind.CORRECT, "status": "Hallazgo: %s", "badge": StateBadge.Kind.CORRECT},
	State.HINTED: {"zone": OverlayZoneStyle.Kind.HINT, "status": "Toca aquí", "badge": -1},
	State.MISSED: {"zone": OverlayZoneStyle.Kind.WRONG, "status": "Aquí no", "badge": StateBadge.Kind.WRONG},
}

## Ancho mínimo de la etiqueta antes de partirla en líneas, aunque la zona sea más estrecha.
const TAG_MIN_WIDTH := 150.0
const TAG_GAP := 6.0

## Índice del objetivo en los datos; NONE para la marca de error.
var target_index: int = SceneSearchProgress.NONE
var target_name: String = ""
var state: State = State.HIDDEN
var _shows_found_name: bool = true
var _own_area := Rect2()
var _all_areas: Array[Rect2] = []

@onready var _tag: PanelContainer = %Tag
@onready var _status_label: Label = %StatusText
@onready var _badge: StateBadge = %Badge


## Sin `shows_found_name`, un objetivo encontrado lleva solo el borde y el ✓.
func setup(index: int, name_text: String, shows_found_name: bool = true) -> void:
	target_index = index
	target_name = name_text
	_shows_found_name = shows_found_name
	set_state(State.HIDDEN)


func set_state(new_state: State) -> void:
	state = new_state
	var look: Dictionary = STATE_LOOKS[new_state]
	var status: String = look.status
	_status_label.text = status % target_name if status.contains("%s") else status
	_tag.visible = not status.is_empty() and (new_state != State.FOUND or _shows_found_name)
	OverlayZoneStyle.apply(self, look.zone)
	OverlayZoneStyle.style_tag(_tag, _status_label, look.zone)
	_badge.visible = look.badge != -1
	if _badge.visible:
		_badge.kind = look.badge
	_fit_tag()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _tag != null:
		_fit_tag()


## La etiqueta no pasa del ancho de su zona: dos zonas vecinas no se tapan los nombres.
func _fit_tag() -> void:
	if not _tag.visible:
		return
	var max_width := maxf(size.x, TAG_MIN_WIDTH)
	var padding := _tag.get_combined_minimum_size().x - _status_label.get_combined_minimum_size().x
	_status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_status_label.custom_minimum_size.x = 0.0
	if _status_label.get_combined_minimum_size().x + padding > max_width:
		_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_status_label.custom_minimum_size.x = max_width - padding
	_tag.reset_size()
	_tag.position = Vector2((size.x - _tag.size.x) / 2.0, size.y + TAG_GAP)


## Zonas reales, en coordenadas del padre: la propia y las de todas. Un toque en la zona real de
## una vecina le corresponde a ella, aunque esta zona agrandada la cubra.
func set_touch_areas(own: Rect2, all_areas: Array[Rect2]) -> void:
	_own_area = own
	_all_areas = all_areas


func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(point) and ImageFitting.owns_search_point(point + position, _own_area, _all_areas)


func _draw() -> void:
	OverlayZoneStyle.draw_outline(self, STATE_LOOKS[state].zone)
