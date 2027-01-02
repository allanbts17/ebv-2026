class_name LevelUnlockedScreen
extends RewardScreen
## «¡Nueva zona!» (recompensas.html, siguiente zona desbloqueada): la ilustración de la zona que
## se abre, los sellos reunidos y la colección. Pie: «Mi cuaderno» y «¡Explorar zona!».

const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")
const BADGE_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const CARD_HEIGHT := 300.0
## Parte de la ilustración que se ve en el recuadro (object-position del prototipo).
const PREVIEW_FOCUS := Vector2(0.5, 0.57)

var _preview: RoundedImage
var _badge_label: Label
var _collection: SealCollection


func show_unlocked(expedition: ExpeditionData, level_index: int, progress: ExpeditionProgress) -> void:
	var level := expedition.get_level(level_index)
	_set_heading("Sello guardado", "¡Nueva zona!", "Volver al mapa")
	_add_hero(null, "¡Tu aventura continúa!", "Ahora puedes explorar %s." % level.title)

	_preview = RoundedImage.new()
	_preview.texture = level.get_background()
	_preview.focus = PREVIEW_FOCUS
	_preview.corner_radius = 32.0
	_preview.border_width = 0.0
	_preview.bottom_shade = Color("513616b0")
	_preview.add_child(_make_badge("Zona %d disponible" % level.number))
	_add_card(_preview, CARD_HEIGHT)

	var seals := progress.count_seals(expedition)
	_add_panel(RewardPanel.Look.GREEN, "%d de %d sellos" % [seals, expedition.get_level_count()],
			"Tu sello quedó guardado.", BOOK_IMAGE, true)
	var collection_panel := _add_panel(RewardPanel.Look.PAPER, "",
			"Completa la siguiente zona para ganar otro sello.")
	_collection = SealCollection.new()
	_collection.show_seals(expedition, progress)
	collection_panel.add_body(_collection, false)
	_set_actions("Mi cuaderno", "¡Explorar zona!")


func play_celebration() -> void:
	AudioManager.play_sfx(&"zone_unlock")
	var card := _preview.get_parent() as Control
	JuiceFx.pop_in(card, 0.0, 0.4, 0.7)
	JuiceFx.burst_over(card, JuiceFx.GOLD, 28)
	_collection.play_reveal()
	JuiceFx.add_sheen(_primary_button)


func get_preview() -> RoundedImage:
	return _preview


func get_badge_text() -> String:
	return _badge_label.text


func get_collection() -> SealCollection:
	return _collection


func _make_badge(text: String) -> PanelContainer:
	var badge := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.FOCUS
	style.border_color = Color("104b68")
	style.set_border_width_all(3)
	style.border_width_bottom = 7
	style.set_corner_radius_all(22)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 10
	style.content_margin_bottom = 12
	badge.add_theme_stylebox_override(&"panel", style)
	_badge_label = Label.new()
	_badge_label.text = text
	_badge_label.add_theme_font_override(&"font", BADGE_FONT)
	_badge_label.add_theme_font_size_override(&"font_size", 36)
	_badge_label.add_theme_color_override(&"font_color", Color.WHITE)
	badge.add_child(_badge_label)
	badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 26)
	badge.grow_horizontal = Control.GROW_DIRECTION_BOTH
	badge.grow_vertical = Control.GROW_DIRECTION_BEGIN
	return badge
