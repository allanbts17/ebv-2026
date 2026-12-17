@tool
class_name BasketTokens
extends Control
## Fichas dibujadas dentro de la canasta (.basketItems del prototipo): una por cada ficha puesta,
## en filas sobre la boca de la canasta. Solo ilustra el número que dice el contador.

const TOKEN_SIZE := Vector2(34, 30)
const GAP := 5.0
const FILL := Color("fff8de")
const EDGE := Color("cc9d55")
const SHADOW := Color("af7c3e")
## Proporción del dibujo de la canasta (viewBox 120×88 de canasta-prueba.svg).
const ART_ASPECT := 120.0 / 88.0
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
	var per_row := maxi(int((area.size.x + GAP) / (TOKEN_SIZE.x + GAP)), 1)
	for index in count:
		var row := index / per_row
		var in_row := mini(count - row * per_row, per_row)
		var column := index % per_row
		var row_width := in_row * TOKEN_SIZE.x + (in_row - 1) * GAP
		# Las filas crecen hacia arriba, como fichas apiladas en la canasta.
		var origin := Vector2(area.get_center().x - row_width / 2.0 + column * (TOKEN_SIZE.x + GAP),
				area.end.y - TOKEN_SIZE.y - row * (TOKEN_SIZE.y + GAP))
		_draw_token(Rect2(origin, TOKEN_SIZE))


func _draw_token(rect: Rect2) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = FILL
	box.border_color = EDGE
	box.set_border_width_all(3)
	box.set_corner_radius_all(int(TOKEN_SIZE.y / 2.0))
	box.shadow_color = SHADOW
	box.shadow_size = 1
	box.shadow_offset = Vector2(0, 3)
	draw_style_box(box, rect)
