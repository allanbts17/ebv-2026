class_name MemoryCard
extends Button
## Carta del memorama. El giro encoge la carta de lado, cambia la cara y la vuelve a abrir.

const BACK_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const FLIP_SECONDS := 0.13
const BACK_FILL := Color("b9643f")
const BACK_EDGE := Color("80301d")

var slot: int
var is_face_up: bool = false
var is_matched: bool = false:
	set(value):
		is_matched = value
		_badge.visible = value
		queue_redraw()

var _picture := TextureRect.new()
var _label := Label.new()
var _badge := StateBadge.new()
var _tween: Tween


func _init(card_slot: int, card_text: String, image: Texture2D) -> void:
	slot = card_slot
	focus_mode = Control.FOCUS_NONE
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	_picture.texture = image
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.text = card_text
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_override("font", ArcadeItem.FONT)
	_badge.kind = StateBadge.Kind.CORRECT
	_badge.outlined = true
	_badge.size = Vector2(44, 44)
	_badge.visible = false
	for child: Control in [_picture, _label, _badge]:
		add_child(child)
	resized.connect(_layout)
	_show_face(false)


func turn(face_up: bool) -> void:
	if is_face_up == face_up:
		return
	is_face_up = face_up
	if _tween != null:
		_tween.kill()
	pivot_offset = size / 2.0
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2(0.02, 1.0), FLIP_SECONDS)
	_tween.tween_callback(_show_face.bind(face_up))
	_tween.tween_property(self, "scale", Vector2.ONE, FLIP_SECONDS * 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Celebra la pareja cuando termina el giro.
func play_match() -> void:
	var tween := create_tween()
	tween.tween_interval(FLIP_SECONDS * 2.4)
	tween.tween_callback(JuiceFx.bounce.bind(self, 0.1))
	tween.tween_callback(JuiceFx.burst_over.bind(self))


func _show_face(face_up: bool) -> void:
	_picture.visible = face_up and _picture.texture != null
	_label.visible = face_up
	accessibility_name = "Carta %d: %s" % [slot + 1, _label.text if face_up else "boca abajo"]
	_layout()


func _layout() -> void:
	pivot_offset = size / 2.0
	var area := Rect2(Vector2.ZERO, size).grow(-14.0)
	if _picture.texture != null:
		var text_height := 0.0 if _label.text.is_empty() else minf(62.0, area.size.y * 0.35)
		_picture.position = area.position
		_picture.size = area.size - Vector2(0.0, text_height)
		area = Rect2(area.position.x, area.end.y - text_height, area.size.x, text_height)
	if not _label.text.is_empty() and area.size.x > 0.0:
		_label.add_theme_font_size_override("font_size", ArcadeItem.fit_font_size(_label.text, area.size, 34))
	_label.position = area.position
	_label.size = area.size
	_badge.position = Vector2(size.x - _badge.size.x + 6.0, -6.0)
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	# La cara dibujada cambia a mitad del giro, junto con el texto.
	if not _label.visible:
		var back := TriviaPalette.make_box(BACK_FILL, BACK_EDGE)
		back.set_border_width_all(5)
		draw_style_box(back, rect)
		DashedOutline.draw(self, rect.grow(-14.0), Color("f3cf96"), 3.0, 14.0)
		var side := minf(size.x, size.y) * 0.85
		draw_texture_rect(BACK_IMAGE, Rect2((size - Vector2.ONE * side) / 2.0, Vector2.ONE * side), false)
		return
	var look: Dictionary = UiPalette.CARDS.correct if is_matched else UiPalette.CARDS.normal
	var front := TriviaPalette.make_box(look.fill, look.edge)
	front.set_border_width_all(6 if is_matched else 3)
	draw_style_box(front, rect)
