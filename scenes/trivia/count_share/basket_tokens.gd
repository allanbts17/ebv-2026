@tool
class_name BasketTokens
extends Control
## Fichas dibujadas dentro de la canasta (.basketItems del prototipo): una por cada ficha puesta,
## en filas sobre la boca de la canasta. Solo ilustra el número que dice el contador.

const TOKEN_SIZE := Vector2(34, 30)
const GAP := 5.0
## Con muchas fichas se dibujan más pequeñas, para que no tapen el nombre de la canasta.
const MANY_TOKENS := 7
const SMALL_TOKEN_SIZE := Vector2(24, 21)
const FILL := Color("fff8de")
const EDGE := Color("cc9d55")
const SHADOW := Color("af7c3e")
## Proporción del PNG definitivo (720 × 540), compartido con Atrapa en la canasta.
const ART_ASPECT := 720.0 / 540.0
## Zona de las fichas en fracciones del dibujo: la boca de la canasta, un poco por encima.
const AREA := Rect2(0.2, 0.24, 0.6, 0.36)

@export_range(0, 24) var count: int = 0:
	set(value):
		count = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var art_size := Vector2(minf(size.x, size.y * ART_ASPECT), 0.0)
	art_size.y = art_size.x / ART_ASPECT
	var art := Rect2((size - art_size) / 2.0, art_size)
	var area := Rect2(art.position + AREA.position * art.size, AREA.size * art.size)
	var token := SMALL_TOKEN_SIZE if count >= MANY_TOKENS else TOKEN_SIZE
	var per_row := maxi(int((area.size.x + GAP) / (token.x + GAP)), 1)
	for index in count:
		var row := index / per_row
		var in_row := mini(count - row * per_row, per_row)
		var column := index % per_row
		var row_width := in_row * token.x + (in_row - 1) * GAP
		# Las filas crecen hacia arriba, como fichas apiladas en la canasta.
		var origin := Vector2(area.get_center().x - row_width / 2.0 + column * (token.x + GAP),
				area.end.y - token.y - row * (token.y + GAP))
		_draw_token(Rect2(origin, token))


func _draw_token(rect: Rect2) -> void:
	draw_style_box(_make_box(rect.size.y), rect)


## Una ficha suelta, para verla volar a la canasta.
static func make_token() -> Panel:
	var token := Panel.new()
	token.mouse_filter = Control.MOUSE_FILTER_IGNORE
	token.size = TOKEN_SIZE
	token.add_theme_stylebox_override(&"panel", _make_box(TOKEN_SIZE.y))
	return token


static func _make_box(height: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = FILL
	box.border_color = EDGE
	box.set_border_width_all(3)
	box.set_corner_radius_all(int(height / 2.0))
	box.shadow_color = SHADOW
	box.shadow_size = 1
	box.shadow_offset = Vector2(0, 3)
	return box
