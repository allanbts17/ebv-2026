class_name SealCollection
extends HBoxContainer
## Los sellos de la expedición en fila (recompensas.html, `.collection-grid`): el sello de cada
## zona con ✓ si ya está en el cuaderno, o tenue con «—» si falta.

const CHECK_ICON: Texture2D = preload("res://assets/ui/icons/check.svg")
const DASH_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const EARNED_FILL := Color("fff6de")
const PENDING_FILL := Color("e7d5b5")
const EDGE := Color("b79560")
const TILE_HEIGHT := 112.0

var _earned: Array[bool] = []


func _init() -> void:
	add_theme_constant_override(&"separation", 10)


func show_seals(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_earned.clear()
	for level_index in expedition.get_level_count():
		var level := expedition.get_level(level_index)
		var is_earned := progress.has_seal(level)
		_earned.append(is_earned)
		add_child(_make_tile(level, is_earned))


## Los sellos ganados aparecen uno por uno.
func play_reveal(delay: float = 0.2) -> void:
	for index in _earned.size():
		if _earned[index]:
			JuiceFx.pop_in(get_child(index).find_child("Seal", true, false) as Control, delay + index * 0.12, 0.34, 0.4)


func get_earned() -> Array[bool]:
	return _earned


static func _make_tile(level: LevelData, is_earned: bool) -> PanelContainer:
	var tile := PanelContainer.new()
	tile.custom_minimum_size.y = TILE_HEIGHT
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.tooltip_text = "%s, %s" % [level.seal_name, "ganado" if is_earned else "pendiente"]
	var style := StyleBoxFlat.new()
	style.bg_color = EARNED_FILL if is_earned else PENDING_FILL
	style.border_color = EDGE
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(8)
	tile.add_theme_stylebox_override(&"panel", style)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 2)
	tile.add_child(column)
	var badge := SealBadge.new()
	badge.name = "Seal"
	badge.custom_minimum_size = Vector2(60, 60)
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	badge.show_seal(level, is_earned)
	column.add_child(badge)
	badge.owner = tile
	if is_earned:
		column.add_child(_make_icon(CHECK_ICON, Vector2(30, 30)))
	else:
		var dash := Label.new()
		dash.text = "—"
		dash.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dash.add_theme_font_override(&"font", DASH_FONT)
		dash.add_theme_font_size_override(&"font_size", 26)
		column.add_child(dash)
	return tile


static func _make_icon(texture: Texture2D, icon_size: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = icon_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return icon
