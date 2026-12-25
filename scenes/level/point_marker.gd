class_name PointMarker
extends MarkerButton
## Botón de una zona desafío sobre la ilustración del nivel: medallón con el número y, debajo, un rótulo
## con «Zona Desafío N» y su estado (nivel-1.html), o sus estrellas si se completó con puntaje. El rótulo monta un poco sobre el medallón. El alto
## total (unos 175) guarda la proporción del prototipo, para que las zonas desafío cercanas del nivel, a un
## 20 % de distancia, no se toquen.

const MEDAL_SIZE := Vector2(96, 117)
const MIN_WIDTH := 164.0
## «Zona Desafío N» debe caber en `MIN_WIDTH`: más ancho, tocaría el medallón vecino.
const TITLE_SIZE := 22
const SIGN_MARGIN := 8
const STATUS_SIZE := 20
## La fila de estrellas ocupa el mismo alto que el estado al que sustituye.
const STAR_SIZE := 28.0
## El rótulo sube sobre la base del medallón (margin-top: -10px del prototipo).
const SIGN_OVERLAP := 18
const STATE_NAMES: Dictionary[ExpeditionProgress.PointState, String] = {
	ExpeditionProgress.PointState.LOCKED: "Bloqueada",
	ExpeditionProgress.PointState.AVAILABLE: "Disponible",
	ExpeditionProgress.PointState.IN_PROGRESS: "En curso",
	ExpeditionProgress.PointState.COMPLETED: "Completada",
}
const LOOKS: Dictionary[ExpeditionProgress.PointState, MedalBadge.Look] = {
	ExpeditionProgress.PointState.LOCKED: MedalBadge.Look.LOCKED,
	ExpeditionProgress.PointState.AVAILABLE: MedalBadge.Look.AVAILABLE,
	ExpeditionProgress.PointState.IN_PROGRESS: MedalBadge.Look.CURRENT,
	ExpeditionProgress.PointState.COMPLETED: MedalBadge.Look.COMPLETED,
}

var _sign: PanelContainer
var _stars: StarRow
var _state: ExpeditionProgress.PointState


func _init() -> void:
	super()
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.custom_minimum_size.x = MIN_WIDTH
	column.add_theme_constant_override(&"separation", -SIGN_OVERLAP)
	_content.add_child(column)
	_medal.custom_minimum_size = MEDAL_SIZE
	_medal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_medal)
	_sign = PanelContainer.new()
	_sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sign.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var texts := VBoxContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_theme_constant_override(&"separation", -8)
	_sign.add_child(texts)
	for label in [_title_label, _status_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texts.add_child(label)
	_title_label.add_theme_font_size_override(&"font_size", TITLE_SIZE)
	_status_label.add_theme_font_size_override(&"font_size", STATUS_SIZE)
	_stars = StarRow.new(0, STAR_SIZE)
	texts.add_child(_stars)
	column.add_child(_sign)


## `point_index` desde 0.
func show_point(point_index: int, state: ExpeditionProgress.PointState, stars: int = 0) -> void:
	_state = state
	_show(LOOKS[state], point_index + 1, "Zona Desafío %d" % (point_index + 1), STATE_NAMES[state], _sign)
	_stars.filled = stars
	_stars.visible = stars > 0
	_status_label.visible = stars == 0
	if stars > 0:
		accessibility_name += ", %d de %d estrellas" % [stars, StarRow.TOTAL]


func get_stars() -> int:
	return _stars.filled


func get_state() -> ExpeditionProgress.PointState:
	return _state


func _make_sign_style(colors: Dictionary) -> StyleBoxFlat:
	var style := super(colors)
	style.content_margin_left = SIGN_MARGIN
	style.content_margin_right = SIGN_MARGIN
	return style
