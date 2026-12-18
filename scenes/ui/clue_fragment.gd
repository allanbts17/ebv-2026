@tool
class_name ClueFragment
extends RoundedImage
## La pista de un nivel: su tramo del mapa general con el símbolo del elemento estudiado en un
## círculo, abajo a la derecha (recompensas.html, `.fragment`). Una pista que aún no se tiene se
## ve tenue y sin símbolo.

const SYMBOL_FILL := Color("fff4d8")
const SYMBOL_EDGE := Color("bd8a42")
const LOCKED_TINT := Color(0.55, 0.5, 0.45, 0.2)

@export var symbol: Texture2D:
	set(value):
		symbol = value
		queue_redraw()
## Diámetro del círculo del símbolo; con 0 no se dibuja.
@export var symbol_size: float = 44.0:
	set(value):
		symbol_size = value
		queue_redraw()
@export var locked: bool = false:
	set(value):
		locked = value
		image_tint = LOCKED_TINT if locked else Color.WHITE
		queue_redraw()

var level_index: int = -1


## El tramo del mapa y el símbolo del nivel `index` de la expedición.
func show_clue(expedition: ExpeditionData, index: int, is_locked: bool = false) -> void:
	level_index = index
	texture = expedition.map_background
	region = expedition.get_clue_region(index)
	symbol = expedition.get_level(index).clue_icon
	locked = is_locked


func _draw() -> void:
	super()
	if locked or symbol == null or symbol_size <= 0.0:
		return
	var radius := symbol_size / 2.0
	var margin := maxf(4.0, symbol_size * 0.14)
	var center := size - Vector2.ONE * (radius + margin)
	draw_circle(center + Vector2(0, 2), radius, Color(0.42, 0.28, 0.14, 0.2))
	draw_circle(center, radius, SYMBOL_FILL)
	draw_circle(center, radius - 1.0, SYMBOL_EDGE, false, 2.0, true)
	var icon_size := Vector2.ONE * symbol_size * 0.78
	draw_texture_rect(symbol, Rect2(center - icon_size / 2.0, icon_size), false)
