class_name SandClock
extends PanelContainer
## Reloj de arena con los segundos que quedan, para la cabecera del reto. La arena baja con el
## tiempo; al final cambia de color y late suavemente. Marco vectorial y arena dinámica.

const GLASS_SIZE := Vector2(24, 34)
const NUMBER_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const SAND_COLOR := Color("e8a72b")
const FRAME: Texture2D = preload("res://assets/ui/dynamics/hourglass-frame.svg")
const SAND_SHADOW := Color("cc8e35")
## Latidos por segundo y cuánto se aclara el fondo.
const PULSE_SPEED := 1.0
const PULSE_AMOUNT := 0.45
const PULSE_SCALE := 0.12
## Últimos segundos, en los que suena un tic.
const TICK_SECONDS := 5
const GRAINS := 3
const GRAIN_COLOR := Color("fbe3a6")

var _label: Label
var _glass: Control
var _style := StyleBoxFlat.new()
var _ratio: float = 1.0
var _is_warning: bool = false
var _shown_seconds: int = -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style.set_border_width_all(2)
	_style.set_corner_radius_all(16)
	_style.content_margin_left = 10
	_style.content_margin_right = 12
	add_theme_stylebox_override(&"panel", _style)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 6)
	add_child(row)
	_glass = Control.new()
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass.custom_minimum_size = GLASS_SIZE
	_glass.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_glass.draw.connect(_draw_glass)
	row.add_child(_glass)
	_label = Label.new()
	_label.add_theme_font_override(&"font", NUMBER_FONT)
	_label.add_theme_font_size_override(&"font_size", 26)
	# Ancho fijo: la cabecera no se mueve cuando el número pierde una cifra.
	_label.custom_minimum_size.x = 66
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_label)
	_apply_look()


func show_time(seconds_left: float, limit: float, warning_seconds: float) -> void:
	var seconds := ceili(seconds_left)
	if seconds != _shown_seconds and seconds > 0 and seconds <= TICK_SECONDS and _shown_seconds != -1:
		AudioManager.play_sfx(&"clock_tick", 0.0)
	_shown_seconds = seconds
	_label.text = "%d s" % seconds
	accessibility_name = "Quedan %d segundos" % ceili(seconds_left)
	_ratio = clampf(seconds_left / limit, 0.0, 1.0) if limit > 0.0 else 0.0
	_glass.queue_redraw()
	if _is_warning != (seconds_left <= warning_seconds):
		_is_warning = not _is_warning
		_apply_look()


func get_text() -> String:
	return _label.text


func is_warning() -> bool:
	return _is_warning


func _process(_delta: float) -> void:
	if _is_warning:
		var wave := (sin(Time.get_ticks_msec() / 1000.0 * TAU * PULSE_SPEED) + 1.0) / 2.0
		_style.bg_color = (UiPalette.CARDS.wrong.fill as Color).lerp(UiPalette.WHITE, wave * PULSE_AMOUNT)
		_glass.pivot_offset = _glass.size / 2.0
		_glass.scale = Vector2.ONE * (1.0 + (0.0 if JuiceFx.reduce_motion else wave * PULSE_SCALE))


func _apply_look() -> void:
	var colors: Dictionary = UiPalette.CARDS.wrong if _is_warning else UiPalette.CARDS.normal
	_style.bg_color = colors.fill
	_style.border_color = colors.edge
	_glass.scale = Vector2.ONE
	_label.add_theme_color_override(&"font_color", colors.text)


func _draw_glass() -> void:
	var w := GLASS_SIZE.x
	var h := GLASS_SIZE.y
	var top := 4.0
	var bottom := h - 4.0
	var middle := h / 2.0
	var bulb := middle - top
	# Arena de arriba: baja hacia el cuello; abajo crece desde la base.
	var upper_y := middle - bulb * _ratio
	var upper_half := (w / 2.0 - 4.0) * _ratio
	if _ratio > 0.02:
		_glass.draw_colored_polygon(PackedVector2Array([Vector2(w / 2.0 - upper_half, upper_y),
				Vector2(w / 2.0 + upper_half, upper_y), Vector2(w / 2.0, middle)]), SAND_COLOR)
	if _ratio < 0.98:
		var lower_y := bottom - bulb * (1.0 - _ratio) * 0.85
		var lower_half := (w / 2.0 - 4.0) * (lower_y - middle) / bulb
		_glass.draw_colored_polygon(PackedVector2Array([Vector2(w / 2.0 - lower_half, lower_y),
				Vector2(w / 2.0 + lower_half, lower_y), Vector2(w - 4.0, bottom), Vector2(4.0, bottom)]), SAND_COLOR)
	if _ratio > 0.02 and _ratio < 0.98:
		_glass.draw_line(Vector2(w / 2.0, middle), Vector2(w / 2.0, bottom - 2.0), SAND_SHADOW, 1.0, true)
		if not JuiceFx.reduce_motion:
			for grain in GRAINS:
				var fall := fposmod(Time.get_ticks_msec() / 700.0 + float(grain) / GRAINS, 1.0)
				_glass.draw_circle(Vector2(w / 2.0, lerpf(middle, bottom - 3.0, fall * fall)), 1.3, GRAIN_COLOR)
	_glass.draw_texture_rect(FRAME, Rect2(Vector2.ZERO, GLASS_SIZE), false)

