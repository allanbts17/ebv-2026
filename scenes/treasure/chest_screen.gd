class_name ChestScreen
extends RewardScreen
## «¡Encontraste el cofre!» (recompensas.html, cofre encontrado): el cofre cerrado y las pistas
## que llevaron hasta él. Pie: «Volver al mapa» y «¡Abrir cofre!».

const CHEST_IMAGE: Texture2D = preload("res://assets/ui/rewards/treasure-chest.png")
const SCENE_HEIGHT := 440.0

var _chest: ChestScene


func show_chest(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	_set_heading("Expedición final", "¡Encontraste el cofre!", "Volver al mapa")
	_add_hero(null, "¡Lo encontraste!", "Llegaste al final de la aventura.")
	_chest = ChestScene.new()
	_chest.name = "Chest"
	_chest.art = CHEST_IMAGE
	_chest.art_scale = 0.82
	_chest.custom_minimum_size.y = SCENE_HEIGHT
	_content.add_child(_chest)
	var clues := progress.count_clues(expedition)
	_add_panel(RewardPanel.Look.GREEN, "%d pistas encontradas" % clues,
			"¡Las %s pistas te guiaron hasta el tesoro!" % _count_word(clues), null, true)
	_set_actions("Volver al mapa", "¡Abrir cofre!")


func get_chest() -> ChestScene:
	return _chest
