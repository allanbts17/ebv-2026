class_name LetterPhrase
extends Button
## Una frase de la Carta Sellada con su espacio. Por resolver muestra la línea en blanco y el
## espacio del sello (con el símbolo tenue en Fácil, «?» en Normal); resuelta se ilumina en
## verde, dice el valor y lleva su sello con ✓. Toda la frase se puede tocar.

enum Mark { NONE, READY, WRONG, HINT, SOLVED }

const TEXT_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const BLANK_LINE := "________"
const MIN_HEIGHT := 104.0
const BADGE_SIZE := Vector2(76, 76)
const CHECK_SIZE := Vector2(32, 32)
const CORNER_RADIUS := 18
const LOOKS: Dictionary[Mark, StringName] = {
	Mark.NONE: &"normal", Mark.READY: &"normal", Mark.WRONG: &"wrong", Mark.HINT: &"help", Mark.SOLVED: &"correct",
}
const READY_EDGE := Color("176c91")

var phrase_index: int = -1
var mark: Mark = Mark.NONE

var _phrase: String = ""
var _level: LevelData
var _shows_guide: bool = false
var _row: HBoxContainer
var _text_label: Label
var _badge: SealBadge
var _state_badge: StateBadge
var _outline: Control


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size.y = MIN_HEIGHT
	_row = HBoxContainer.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override(&"separation", 14)
	_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_row.offset_left = 18
	_row.offset_right = -16
	_row.minimum_size_changed.connect(_fit_to_content)
	add_child(_row)
	_text_label = Label.new()
	_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_font_override(&"font", TEXT_FONT)
	_text_label.add_theme_font_size_override(&"font_size", 27)
	_text_label.add_theme_constant_override(&"line_spacing", -8)
	_row.add_child(_text_label)
	_badge = SealBadge.new()
	_badge.custom_minimum_size = BADGE_SIZE
	_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_row.add_child(_badge)
	_state_badge = StateBadge.new()
	_state_badge.outlined = true
	_state_badge.size = CHECK_SIZE
	_state_badge.position = BADGE_SIZE - CHECK_SIZE + Vector2(6, 4)
	_badge.add_child(_state_badge)
	_outline = Control.new()
	_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outline.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_outline.draw.connect(_draw_outline)
	add_child(_outline)
	JuiceFx.attach_button_feel(self, false)


func setup(phrase: String, level: LevelData, index: int, shows_guide: bool) -> void:
	phrase_index = index
	name = "Phrase%d" % (index + 1)
	_phrase = phrase
	_level = level
	_shows_guide = shows_guide
	_badge.symbol = level.seal_icon
	show_mark(Mark.NONE)


func show_mark(new_mark: Mark) -> void:
	mark = new_mark
	var is_solved := mark == Mark.SOLVED
	disabled = is_solved
	_text_label.text = _phrase.replace(SealedLetterData.BLANK, _level.seal_name if is_solved else BLANK_LINE)
	if is_solved:
		_badge.look = SealBadge.Look.EARNED
	else:
		_badge.look = SealBadge.Look.GUIDE if _shows_guide else SealBadge.Look.BLANK
	_state_badge.visible = is_solved or mark == Mark.WRONG
	_state_badge.kind = StateBadge.Kind.CORRECT if is_solved else StateBadge.Kind.WRONG
	var colors: Dictionary = UiPalette.CARDS[String(LOOKS[mark])]
	var box := StyleBoxFlat.new()
	box.bg_color = colors.fill
	box.border_color = colors.edge
	box.set_border_width_all(4 if is_solved or mark == Mark.WRONG else 3)
	box.set_corner_radius_all(CORNER_RADIUS)
	box.shadow_color = Color(colors.edge, 0.38)
	box.shadow_offset = Vector2(0, 3)
	box.shadow_size = 1
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, box)
	_text_label.add_theme_color_override(&"font_color", colors.text)
	accessibility_name = _phrase.replace(SealedLetterData.BLANK, _level.seal_name if is_solved else "espacio en blanco")
	_outline.queue_redraw()


## El sello se rompe sobre la frase: entra grande y se asienta.
func play_solved() -> void:
	AudioManager.play_sfx(&"seal_stamp")
	JuiceFx.burst_over(self)
	JuiceFx.ripple(_badge, _badge.size / 2.0)
	if JuiceFx.reduce_motion:
		return
	_badge.scale = Vector2.ONE * 1.6
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_badge, ^"scale", Vector2.ONE, 0.45)


## La carta se completó: la frase brilla en su turno.
func play_glow() -> void:
	JuiceFx.bounce(self, 0.04)
	JuiceFx.burst_over(self, JuiceFx.GOLD, 16)


func get_phrase_text() -> String:
	return _text_label.text


func get_badge() -> SealBadge:
	return _badge


func _draw_outline() -> void:
	if mark == Mark.READY or mark == Mark.HINT:
		DashedOutline.draw(_outline, Rect2(Vector2.ZERO, size), READY_EDGE, 5.0 if mark == Mark.HINT else 3.0, CORNER_RADIUS)


## Button no consulta el tamaño de sus hijos: la frase crece con su texto.
func _fit_to_content() -> void:
	custom_minimum_size.y = maxf(_row.get_combined_minimum_size().y + 20.0, MIN_HEIGHT)

