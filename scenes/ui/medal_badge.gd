class_name MedalBadge
extends Control
## Medallón de zona o de desafío (DESIGN.md §5). Disponible: azul con el número; en curso: el
## mismo con un resplandor suave; completado: verde con check; bloqueado: neutro con candado.
## El número es un Label, no parte del dibujo, y la forma de cada estado lo distingue sin color.

enum Look { AVAILABLE, CURRENT, COMPLETED, LOCKED }

const TEXTURES: Dictionary[Look, Texture2D] = {
	Look.AVAILABLE: preload("res://assets/ui/markers/medal-open-blank.svg"),
	Look.CURRENT: preload("res://assets/ui/markers/medal-open-blank.svg"),
	Look.COMPLETED: preload("res://assets/ui/markers/medal-done.svg"),
	Look.LOCKED: preload("res://assets/ui/markers/medal-locked.svg"),
}
const NUMBER_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
## Resplandor «en curso» (#FFF3A9 del prototipo nivel-1.html).
const GLOW_COLOR := Color("fff3a9")
## El resplandor respira en el siguiente paso; uno disponible brilla menos que el que está en curso.
const BREATH_SPEED := 3.2
const AVAILABLE_GLOW := 0.6
const SHADOW_COLOR := Color("5c3b2840")
## El número va en el disco del medallón, que empieza al 17 % del alto (prototipo).
const NUMBER_TOP := 0.17
const NUMBER_HEIGHT := 0.42

var look: Look = Look.AVAILABLE
var number: int = 1

var _number_label: Label
var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_number_label = Label.new()
	_number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_number_label.add_theme_font_override(&"font", NUMBER_FONT)
	_number_label.add_theme_color_override(&"font_color", Color.WHITE)
	_number_label.add_theme_color_override(&"font_shadow_color", Color("15526c"))
	_number_label.add_theme_constant_override(&"shadow_offset_y", 2)
	_number_label.add_theme_constant_override(&"shadow_offset_x", 0)
	add_child(_number_label)


func show_state(new_look: Look, new_number: int) -> void:
	look = new_look
	number = new_number
	_number_label.text = str(number)
	_number_label.visible = look == Look.AVAILABLE or look == Look.CURRENT
	_layout_number()
	set_process(is_number_visible() and not JuiceFx.reduce_motion)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func get_texture() -> Texture2D:
	return TEXTURES[look]


func is_number_visible() -> bool:
	return _number_label.visible


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout_number()


func _layout_number() -> void:
	_number_label.position = Vector2(0, size.y * NUMBER_TOP)
	_number_label.size = Vector2(size.x, size.y * NUMBER_HEIGHT)
	_number_label.add_theme_font_size_override(&"font_size", int(size.y * 0.3))


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var disc_center := Vector2(size.x / 2.0, size.y * 0.38)
	if is_number_visible():
		var breath := 0.5 + 0.5 * sin(_time * BREATH_SPEED)
		var strength := (1.0 if look == Look.CURRENT else AVAILABLE_GLOW) * lerpf(0.7, 1.0, breath)
		for step in 6:
			var radius := size.x * (0.60 + 0.05 * breath - step * 0.035)
			draw_circle(disc_center, radius, Color(GLOW_COLOR, (0.12 + step * 0.05) * strength))
	draw_texture_rect(get_texture(), Rect2(rect.position + Vector2(0, 3), rect.size), false, SHADOW_COLOR)
	draw_texture_rect(get_texture(), rect, false)

