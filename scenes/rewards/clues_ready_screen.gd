class_name CluesReadyScreen
extends RewardScreen
## «¡Las cinco pistas!» (recompensas.html, búsqueda desbloqueada): la brújula, la colección
## completa y el cuaderno lleno. Pie: «Mi cuaderno» y «¡Buscar tesoro!».

const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")

var _collection: ClueCollection


func show_clues(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	var level_count := expedition.get_level_count()
	_set_heading("Expedición final", "¡Las %s pistas!" % _count_word(level_count), "Volver al mapa")
	_add_hero(null, "¡Ya puedes buscar el tesoro!", "Reuniste todos los fragmentos del mapa.")
	var art := CelebrationArt.new()
	art.texture = COMPASS_IMAGE
	art.image_scale = 0.86
	art.custom_minimum_size = Vector2(0, 260)
	_add_card(art, 260.0)

	var collection_panel := _add_panel(RewardPanel.Look.PAPER, "",
			"Une las %s piezas para descubrir dónde está escondido el cofre." % _count_word(level_count))
	_collection = ClueCollection.new()
	_collection.show_clues(expedition, progress)
	collection_panel.add_body(_collection, false)
	_add_panel(RewardPanel.Look.GREEN, "%d de %d pistas encontradas" % [progress.count_clues(expedition), level_count],
			"Tu cuaderno está completo.", BOOK_IMAGE)
	_set_actions("Mi cuaderno", "¡Buscar tesoro!")


func get_collection() -> ClueCollection:
	return _collection

