class_name SealsReadyScreen
extends RewardScreen
## «¡Los cinco sellos!» (composición de recompensas.html, búsqueda desbloqueada): el pergamino, la
## colección completa y el cuaderno lleno. Pie: «Mi cuaderno» y «¡Abrir la carta!».

const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")
const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")

var _collection: SealCollection


func show_seals(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	var level_count := expedition.get_level_count()
	_set_heading("Expedición final", "¡Los %s sellos!" % _count_word(level_count), "Volver al mapa")
	_add_hero(null, "¡Ya puedes abrir la carta!", "Reuniste todos los Sellos de Valor.")
	var art := CelebrationArt.new()
	art.texture = SCROLL_IMAGE
	art.image_scale = 0.86
	art.custom_minimum_size = Vector2(0, 260)
	_add_card(art, 260.0)

	var collection_panel := _add_panel(RewardPanel.Look.PAPER, "",
			"Usa tus %s sellos para descubrir el mensaje de la Carta Sellada." % _count_word(level_count))
	_collection = SealCollection.new()
	_collection.show_seals(expedition, progress)
	collection_panel.add_body(_collection, false)
	_add_panel(RewardPanel.Look.GREEN, "%d de %d sellos ganados" % [progress.count_seals(expedition), level_count],
			"Tu cuaderno está completo.", BOOK_IMAGE)
	_set_actions("Mi cuaderno", "¡Abrir la carta!")


func play_celebration() -> void:
	AudioManager.play_sfx(&"letter_unlock")
	JuiceFx.confetti_rain(self)
	_collection.play_reveal()
	JuiceFx.add_sheen(_primary_button)


func get_collection() -> SealCollection:
	return _collection

