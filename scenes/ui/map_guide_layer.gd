class_name MapGuideLayer
extends Control
## Sofía y Mateo al pie del mapa (`ImageBoard.show_guides`). Va encima del agua y del cielo, para
## que nubes, aves y viento pasen detrás de ellos, y debajo de medallones y etiquetas. Es solo
## decorativa: no recibe toques. Sus rectángulos los calcula `ImageBoard.get_guide_rects()`.

const SOFIA: Texture2D = preload("res://assets/personajes/sofia/base.webp")
const MATEO: Texture2D = preload("res://assets/personajes/mateo/base.webp")

var _board: ImageBoard


func _init(board: ImageBoard) -> void:
	_board = board
	name = "MapGuides"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


func _draw() -> void:
	var guides := _board.get_guide_rects()
	for index in guides.size():
		var area: Rect2 = guides[index]
		if area.has_area():
			draw_texture_rect(SOFIA if index == 0 else MATEO, area, false)
