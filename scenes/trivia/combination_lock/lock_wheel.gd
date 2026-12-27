class_name LockWheel
extends Control
## Rueda del candado: flecha arriba, ventana con la opción elegida entre sus vecinas y flecha
## abajo. También gira al deslizar el dedo sobre la ventana.

signal turned

enum State { NORMAL, CORRECT, WRONG }

const ARROW_HEIGHT := 96.0
## Si falta alto para ver las opciones vecinas se encogen las flechas, nunca el texto.
const MIN_ARROW_HEIGHT := 64.0
const FACE_HEIGHT := 84.0
const FONT_SIZE := 34
const GAP := 8.0
const SWIPE_STEP := 54.0
const TURN_SECONDS := 0.22

var options := PackedStringArray()
var selected: int = 0
var state: State = State.NORMAL
var is_enabled: bool = false
## Alto que se reserva a cada lado de la elegida para sus vecinas. Es el mismo en todas las ruedas
## del candado, para que sus flechas queden iguales.
var neighbor_height: float = 0.0:
	set(value):
		neighbor_height = value
		_layout()

var _up := IconTouchButton.new()
var _down := IconTouchButton.new()
var _window := Control.new()
## Desplazamiento animado, en opciones: 0 = quieta.
var _slide: float = 0.0:
	set(value):
		_slide = value
		_window.queue_redraw()
var _tween: Tween
var _is_swiping: bool = false
var _swipe_y: float = 0.0


func _init(wheel_options: PackedStringArray, start_index: int) -> void:
	options = wheel_options
	selected = start_index
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for arrow: Button in [_up, _down]:
		arrow.theme_type_variation = &"BlueButton"
		arrow.focus_mode = Control.FOCUS_NONE
		add_child(arrow)
	_up.accessibility_name = "Opción anterior"
	_down.accessibility_name = "Opción siguiente"
	_up.draw.connect(_draw_arrow.bind(_up, -1.0))
	_down.draw.connect(_draw_arrow.bind(_down, 1.0))
	_up.pressed.connect(turn.bind(-1))
	_down.pressed.connect(turn.bind(1))
	_window.clip_contents = true
	_window.draw.connect(_draw_window)
	_window.gui_input.connect(_on_window_gui_input)
	add_child(_window)
	resized.connect(_layout)


func get_selected_text() -> String:
	return options[selected]


func get_down_button() -> Button:
	return _down


func turn(step: int) -> void:
	if not is_enabled or state == State.CORRECT:
		return
	AudioManager.play_sfx(&"lock_click")
	selected = posmod(selected + step, options.size())
	if _tween != null:
		_tween.kill()
	_slide = step
	_tween = create_tween()
	_tween.tween_property(self, "_slide", 0.0, TURN_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	turned.emit()


func set_state(new_state: State) -> void:
	state = new_state
	refresh()


func refresh() -> void:
	for arrow: Button in [_up, _down]:
		arrow.disabled = not is_enabled or state == State.CORRECT
		arrow.queue_redraw()
	_window.queue_redraw()


func _on_window_gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_is_swiping = button.pressed
		_swipe_y = button.position.y
	elif event is InputEventMouseMotion and _is_swiping:
		var y := (event as InputEventMouseMotion).position.y
		if absf(y - _swipe_y) >= SWIPE_STEP:
			# La rueda acompaña al dedo: hacia arriba trae la opción de abajo.
			turn(1 if y < _swipe_y else -1)
			_swipe_y = y


func _layout() -> void:
	var arrow_height := clampf((size.y - FACE_HEIGHT) / 2.0 - GAP - neighbor_height, MIN_ARROW_HEIGHT, ARROW_HEIGHT)
	_up.size = Vector2(size.x, arrow_height)
	_up.position = Vector2.ZERO
	_down.size = _up.size
	_down.position = Vector2(0.0, size.y - arrow_height)
	_window.position = Vector2(0.0, arrow_height + GAP)
	_window.size = Vector2(size.x, maxf(size.y - (arrow_height + GAP) * 2.0, 0.0))
	_window.queue_redraw()


func _draw_arrow(arrow: Button, direction: float) -> void:
	var center := arrow.size / 2.0 - Vector2(0.0, 3.0)
	var color := Color(1, 1, 1, 0.45 if arrow.disabled else 1.0)
	arrow.draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, 18.0 * direction),
		center + Vector2(-26.0, -14.0 * direction),
		center + Vector2(26.0, -14.0 * direction),
	]), color)


func _draw_window() -> void:
	var look: Dictionary = UiPalette.CARDS.normal
	if state == State.CORRECT:
		look = UiPalette.CARDS.correct
	elif state == State.WRONG:
		look = UiPalette.CARDS.wrong
	var area := Rect2(Vector2.ZERO, _window.size)
	var spare := (area.size.y - FACE_HEIGHT) / 2.0
	_window.draw_style_box(TriviaPalette.make_box(Color("e3c791"), Color("79552b")), area)
	var face := Rect2(4.0, (area.size.y - FACE_HEIGHT) / 2.0, area.size.x - 8.0, FACE_HEIGHT)
	var face_box := TriviaPalette.make_box(look.fill, look.edge)
	face_box.set_border_width_all(5)
	_window.draw_style_box(face_box, face)
	for offset in range(-2, 3):
		var option := options[posmod(selected + offset, options.size())]
		# La vecina que no cabe entera asoma por el borde, sin montarse sobre la elegida.
		var row := (FACE_HEIGHT + maxf(spare, _text_height(option))) / 2.0
		var center_y := area.size.y / 2.0 + (offset + _slide) * row
		if center_y < -row or center_y > area.size.y + row:
			continue
		var is_center := absf(offset + _slide) < 0.5
		var color := Color(look.text, 1.0) if is_center else Color(UiPalette.INK, 0.5)
		_draw_option(option, center_y, color)


## Tamaño de letra de una opción: depende del ancho, no del alto de la rueda, que cambia con el panel
## de abajo.
func get_font_size(text: String) -> int:
	return ArcadeItem.fit_font_size(text, Vector2(_window.size.x - 20.0, FACE_HEIGHT - 12.0), FONT_SIZE)


func _text_height(text: String) -> float:
	return ArcadeItem.FONT.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, _window.size.x - 20.0, get_font_size(text)).y


## Alto de la opción más alta con el ancho actual de la rueda.
func get_tallest_text() -> float:
	var tallest := 0.0
	for option in options:
		tallest = maxf(tallest, _text_height(option))
	return tallest


func _draw_option(text: String, center_y: float, color: Color) -> void:
	var font := ArcadeItem.FONT
	var width := _window.size.x - 20.0
	var font_size := get_font_size(text)
	var baseline := center_y - _text_height(text) / 2.0 + font.get_ascent(font_size)
	_window.draw_multiline_string(font, Vector2(10.0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, -1, color)
