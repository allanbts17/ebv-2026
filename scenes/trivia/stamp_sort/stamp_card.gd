class_name StampCard
extends Control
## Tarjeta de «Inspector con sello»: dibujo opcional, texto y el sello que se le estampa.

enum State { NORMAL, WRONG, STAMPED }

const STAMP_FONT: Font = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const MARGIN := 22.0
const STAMP_ANGLE := -0.2
const STAMP_COLOR := Color("22551f")

var state: State = State.NORMAL

var _picture := TextureRect.new()
var _label := Label.new()
var _stamp := Label.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_override("font", ArcadeItem.FONT)
	_stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stamp.add_theme_font_override("font", STAMP_FONT)
	_stamp.add_theme_font_size_override("font_size", 40)
	_stamp.add_theme_color_override("font_color", STAMP_COLOR)
	var box := TriviaPalette.make_box(Color(0.95, 1.0, 0.92, 0.9), STAMP_COLOR, 12.0)
	box.set_border_width_all(6)
	_stamp.add_theme_stylebox_override("normal", box)
	for child: Control in [_picture, _label, _stamp]:
		add_child(child)
	resized.connect(_layout)


func show_card(text: String, image: Texture2D) -> void:
	_label.text = text
	_picture.texture = image
	_picture.visible = image != null
	set_state(State.NORMAL)
	_layout()


func set_state(new_state: State, stamp_text: String = "") -> void:
	state = new_state
	_stamp.visible = new_state == State.STAMPED
	_stamp.text = stamp_text
	if _stamp.visible:
		_stamp.size = Vector2.ZERO
		_stamp.size = _stamp.get_combined_minimum_size()
		_stamp.pivot_offset = _stamp.size / 2.0
		_stamp.position = (size - _stamp.size) / 2.0
		_stamp.rotation = STAMP_ANGLE
		_stamp.scale = Vector2.ONE * 1.7
		_stamp.create_tween().tween_property(_stamp, "scale", Vector2.ONE, 0.18).set_ease(Tween.EASE_IN)
	queue_redraw()


func _layout() -> void:
	var area := Rect2(Vector2.ONE * MARGIN, size - Vector2.ONE * MARGIN * 2.0)
	if area.size.x <= 0.0 or area.size.y <= 0.0:
		return
	if _picture.visible:
		var text_height := minf(96.0, area.size.y * 0.32)
		_picture.position = area.position
		_picture.size = area.size - Vector2(0.0, text_height)
		area = Rect2(area.position.x, area.end.y - text_height, area.size.x, text_height)
	_label.add_theme_font_size_override("font_size", ArcadeItem.fit_font_size(_label.text, area.size, 44))
	_label.position = area.position
	_label.size = area.size
	queue_redraw()


func _draw() -> void:
	var look: Dictionary = UiPalette.CARDS.wrong if state == State.WRONG else UiPalette.CARDS.normal
	var box := TriviaPalette.make_box(look.fill, look.edge)
	box.set_border_width_all(4)
	box.shadow_color = Color(0.35, 0.22, 0.1, 0.25)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 5)
	draw_style_box(box, Rect2(Vector2.ZERO, size))
