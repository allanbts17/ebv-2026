class_name LevelMarker
extends MarkerButton
## Botón de una zona en el mapa general: medallón junto a la zona y rótulo con el nombre y el
## estado («Zona 1 · Disponible»). Alterna de lado para no tapar el camino (mapa.html).

const MEDAL_SIZE := Vector2(82, 100)
const TITLE_SIZE := 30
const STATUS_SIZE := 28
## Con márgenes mayores, «Zona 1 · Completada» saldría del mapa.
const SIGN_MARGIN := 8
const STATE_NAMES: Dictionary[ExpeditionProgress.LevelState, String] = {
	ExpeditionProgress.LevelState.LOCKED: "Bloqueada",
	ExpeditionProgress.LevelState.AVAILABLE: "Disponible",
	ExpeditionProgress.LevelState.COMPLETED: "Completada",
}
const LOOKS: Dictionary[ExpeditionProgress.LevelState, MedalBadge.Look] = {
	ExpeditionProgress.LevelState.LOCKED: MedalBadge.Look.LOCKED,
	ExpeditionProgress.LevelState.AVAILABLE: MedalBadge.Look.AVAILABLE,
	ExpeditionProgress.LevelState.COMPLETED: MedalBadge.Look.COMPLETED,
}

var _sign: PanelContainer
var _state: ExpeditionProgress.LevelState


## Con `medal_first` el medallón queda a la izquierda del rótulo; si no, a la derecha.
func _init(medal_first: bool = true) -> void:
	super()
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 0)
	_content.add_child(row)
	_medal.custom_minimum_size = MEDAL_SIZE
	_medal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_sign = PanelContainer.new()
	_sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sign.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sign.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var texts := VBoxContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_theme_constant_override(&"separation", -4)
	_sign.add_child(texts)
	_title_label.add_theme_font_size_override(&"font_size", TITLE_SIZE)
	_status_label.add_theme_font_size_override(&"font_size", STATUS_SIZE)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# El rótulo se ensancha con el mapa: centrado, el espacio sobrante queda igual a ambos lados.
	for label: Label in [_title_label, _status_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texts.add_child(label)
	if medal_first:
		row.add_child(_medal)
		row.add_child(_sign)
	else:
		row.add_child(_sign)
		row.add_child(_medal)


func show_level(level: LevelData, state: ExpeditionProgress.LevelState) -> void:
	_state = state
	_show(LOOKS[state], level.number, level.title, "Zona %d · %s" % [level.number, STATE_NAMES[state]], _sign)


func _make_sign_style(colors: Dictionary) -> StyleBoxFlat:
	var style := super(colors)
	style.content_margin_left = SIGN_MARGIN
	style.content_margin_right = SIGN_MARGIN
	return style


func get_state() -> ExpeditionProgress.LevelState:
	return _state
