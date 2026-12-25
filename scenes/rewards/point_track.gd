class_name PointTrack
extends HBoxContainer
## Las zonas desafío de un nivel en fila (recompensas.html, `.point-progress`): las completadas en verde
## con ✓, el siguiente en azul claro con su número y los demás en papel con su número.

enum Mark { DONE, NEXT, PENDING }

const LOOKS: Dictionary[Mark, Dictionary] = {
	Mark.DONE: {"fill": Color("397d32"), "edge": Color("22551f"), "ink": Color.WHITE},
	Mark.NEXT: {"fill": Color("d9f3ff"), "edge": Color("36a5ce"), "ink": Color("123347")},
	Mark.PENDING: {"fill": Color("fff6df"), "edge": Color("b79560"), "ink": UiPalette.INK},
}
const NUMBER_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const CHECK_ICON: Texture2D = preload("res://assets/theme/icons/check_light.svg")
const BOX_HEIGHT := 66.0

var _marks: Array[Mark] = []


func _init() -> void:
	add_theme_constant_override(&"separation", 9)


## `next_point` es la primera zona desafío sin completar, o -1 si están todas.
func show_points(level: LevelData, progress: ExpeditionProgress) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_marks.clear()
	var next_point := progress.get_next_point(level)
	for point_index in level.get_point_count():
		var mark := Mark.PENDING
		if progress.is_point_completed(level, point_index):
			mark = Mark.DONE
		elif point_index == next_point:
			mark = Mark.NEXT
		_marks.append(mark)
		add_child(_make_box(mark, point_index + 1))


func get_marks() -> Array[Mark]:
	return _marks


static func _make_box(mark: Mark, number: int) -> PanelContainer:
	var colors: Dictionary = LOOKS[mark]
	var box := PanelContainer.new()
	box.custom_minimum_size.y = BOX_HEIGHT
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = colors.fill
	style.border_color = colors.edge
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	box.add_theme_stylebox_override(&"panel", style)
	if mark == Mark.DONE:
		var check := TextureRect.new()
		check.texture = CHECK_ICON
		check.custom_minimum_size = Vector2(38, 38)
		check.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		check.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		check.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box.add_child(check)
	else:
		var label := Label.new()
		label.text = str(number)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_override(&"font", NUMBER_FONT)
		label.add_theme_font_size_override(&"font_size", 32)
		label.add_theme_color_override(&"font_color", colors.ink)
		box.add_child(label)
	return box
