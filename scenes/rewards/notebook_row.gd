class_name NotebookRow
extends Button
## Una pista en el cuaderno (recompensas.html, `.journal-row`): el fragmento, el nombre del
## símbolo y el nivel, y a la derecha ✓ si ya se tiene o un candado si falta. Toda la fila se
## puede tocar.

const PADLOCK_IMAGE: Texture2D = preload("res://assets/ui/rewards/padlock.png")
const NAME_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const LEVEL_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-600.ttf")
const ROW_HEIGHT := 104.0
const FRAGMENT_SIZE := Vector2(130, 72)
const MARK_SIZE := Vector2(46, 46)

var level_index: int = -1
var has_clue: bool = false

var _fragment: ClueFragment
var _name_label: Label
var _level_label: Label
var _check: StateBadge
var _padlock: TextureRect


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size.y = ROW_HEIGHT
	for state: StringName in [&"normal", &"hover", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, _make_style(Color("fff7e5")))
	for state: StringName in [&"pressed", &"hover_pressed"]:
		add_theme_stylebox_override(state, _make_style(Color("f6e5c2")))

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 16)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12
	row.offset_right = -14
	add_child(row)

	_fragment = ClueFragment.new()
	_fragment.custom_minimum_size = FRAGMENT_SIZE
	_fragment.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fragment.corner_radius = 12.0
	_fragment.symbol_size = 32.0
	row.add_child(_fragment)

	var texts := VBoxContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override(&"separation", -2)
	_name_label = _make_label(NAME_FONT, 28)
	_level_label = _make_label(LEVEL_FONT, 21)
	texts.add_child(_name_label)
	texts.add_child(_level_label)
	row.add_child(texts)

	_check = StateBadge.new()
	_check.kind = StateBadge.Kind.CORRECT
	_check.custom_minimum_size = MARK_SIZE
	_check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_check)
	_padlock = TextureRect.new()
	_padlock.texture = PADLOCK_IMAGE
	_padlock.custom_minimum_size = MARK_SIZE
	_padlock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_padlock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_padlock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_padlock)


func show_clue(expedition: ExpeditionData, index: int, is_found: bool) -> void:
	level_index = index
	has_clue = is_found
	var level := expedition.get_level(index)
	_fragment.show_clue(expedition, index, not is_found)
	_name_label.text = level.clue_name
	_level_label.text = level.title
	_check.visible = is_found
	_padlock.visible = not is_found
	accessibility_name = "%s, %s, %s" % [level.clue_name, level.title, "encontrada" if is_found else "bloqueada"]


func get_fragment() -> ClueFragment:
	return _fragment


func get_clue_name() -> String:
	return _name_label.text


static func _make_label(font: Font, font_size: int) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.clip_text = true
	return label


static func _make_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("d8bb8a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	return style
