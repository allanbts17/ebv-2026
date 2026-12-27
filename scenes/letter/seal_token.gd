class_name SealToken
extends Button
## Un Sello de Valor en la bandeja de la Carta Sellada: su lacre y, al lado, su nombre. Elegido lleva
## contorno azul; señalado por la ayuda, contorno punteado; colocado en la carta queda tenue y
## deja de tocarse.

const NAME_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const FILL := Color("fff7e5")
const EDGE := Color("b79560")
const ACTIVE_EDGE := Color("176c91")
const SELECTED_FILL := Color("d9f3ff")
const TOKEN_HEIGHT := 96.0
const BADGE_SIZE := Vector2(56, 56)
const USED_ALPHA := 0.35
const CORNER_RADIUS := 16

var seal: int = -1
var selected: bool = false
var hinted: bool = false
var placed: bool = false

var _badge: SealBadge
var _name_label: Label
var _outline: Control


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size.y = TOKEN_HEIGHT
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 4)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 6
	row.offset_right = -6
	add_child(row)
	_badge = SealBadge.new()
	_badge.custom_minimum_size = BADGE_SIZE
	_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_badge)
	_name_label = Label.new()
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name_label.add_theme_font_override(&"font", NAME_FONT)
	_name_label.add_theme_font_size_override(&"font_size", 28)
	_name_label.add_theme_constant_override(&"line_spacing", -8)
	_name_label.add_theme_color_override(&"font_color", UiPalette.INK)
	row.add_child(_name_label)
	_outline = Control.new()
	_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outline.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_outline.draw.connect(_draw_outline)
	add_child(_outline)
	JuiceFx.attach_button_feel(self, false)


func setup(level: LevelData, seal_index: int) -> void:
	seal = seal_index
	name = "Seal%d" % (seal_index + 1)
	_badge.show_seal(level)
	_name_label.text = level.seal_name
	show_state(false, false, false)


func show_state(is_selected: bool, is_hinted: bool, is_placed: bool) -> void:
	selected = is_selected
	hinted = is_hinted
	placed = is_placed
	disabled = placed
	modulate.a = USED_ALPHA if placed else 1.0
	var box := StyleBoxFlat.new()
	box.bg_color = SELECTED_FILL if selected else FILL
	box.border_color = ACTIVE_EDGE if selected else EDGE
	box.set_border_width_all(3)
	box.set_corner_radius_all(CORNER_RADIUS)
	box.shadow_color = Color("b7956044")
	box.shadow_size = 1
	box.shadow_offset = Vector2(0, 3)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, box)
	var state_name := "en la carta" if placed else ("elegido" if selected else "en la bandeja")
	accessibility_name = "Sello de %s, %s" % [_name_label.text, state_name]
	_outline.queue_redraw()


## El sello que no encajó vuelve a la bandeja con un rebote suave.
func play_return() -> void:
	if JuiceFx.reduce_motion:
		return
	_badge.scale = Vector2.ONE * 0.6
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_badge, ^"scale", Vector2.ONE, 0.4)


func get_seal_name() -> String:
	return _name_label.text


func _draw_outline() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if selected:
		var box := StyleBoxFlat.new()
		box.draw_center = false
		box.border_color = ACTIVE_EDGE
		box.set_border_width_all(5)
		box.set_corner_radius_all(CORNER_RADIUS)
		_outline.draw_style_box(box, rect)
	elif hinted:
		DashedOutline.draw(_outline, rect, ACTIVE_EDGE, 5.0, CORNER_RADIUS)

