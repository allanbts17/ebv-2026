class_name NotebookScreen
extends RewardScreen
## «Mi cuaderno» (recompensas.html, cuaderno con 0, 2 y 5 pistas): cuántas pistas hay, una fila
## por nivel con su fragmento (tenue y con candado si falta) y el estado del tesoro final. Tocar
## una fila avisa `clue_selected` para mostrarla o explicar cómo conseguirla. Pie: «Mapa» y
## «Buscar tesoro», que solo se activa con todas las pistas; encontrado el tesoro, «Ver mensaje».

signal clue_selected(level_index: int)

const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")
const CHEST_IMAGE: Texture2D = preload("res://assets/ui/rewards/treasure-chest.png")
const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const TITLE_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const TEXT_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-600.ttf")

var _rows: Array[NotebookRow] = []
var _count_label: Label
var _treasure_panel: RewardPanel


func show_notebook(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	var level_count := expedition.get_level_count()
	var clues := progress.count_clues(expedition)
	var is_complete := progress.has_all_clues(expedition)
	_set_heading("Cuaderno de exploración", "Mi cuaderno", "Volver al mapa")
	_add_summary(clues, level_count, is_complete)

	var journal := PanelContainer.new()
	journal.name = "Journal"
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fffae8")
	style.border_color = Color("b58b55")
	style.set_border_width_all(3)
	style.border_width_left = 9
	style.set_corner_radius_all(26)
	style.set_content_margin_all(14)
	journal.add_theme_stylebox_override(&"panel", style)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 12)
	journal.add_child(rows)
	for level_index in level_count:
		var row := NotebookRow.new()
		row.show_clue(expedition, level_index, progress.has_clue(expedition.get_level(level_index)))
		row.pressed.connect(clue_selected.emit.bind(level_index))
		rows.add_child(row)
		_rows.append(row)
	_content.add_child(journal)

	if progress.is_treasure_found():
		_treasure_panel = _add_panel(RewardPanel.Look.GREEN, "¡Tesoro descubierto!",
				"Puedes volver a escuchar la enseñanza.", COMPASS_IMAGE)
	elif is_complete:
		_treasure_panel = _add_panel(RewardPanel.Look.GREEN, "¡La búsqueda te espera!",
				"Une tus fragmentos y busca el cofre.", COMPASS_IMAGE)
	else:
		var missing := level_count - clues
		_treasure_panel = _add_panel(RewardPanel.Look.PAPER, "Tesoro final bloqueado",
				"Falta 1 pista para descubrirlo." if missing == 1 else "Faltan %d pistas para descubrirlo." % missing,
				CHEST_IMAGE)
	_set_actions("Mapa", "Ver mensaje" if progress.is_treasure_found() else "Buscar tesoro", is_complete)


func get_rows() -> Array[NotebookRow]:
	return _rows


func get_count_text() -> String:
	return _count_label.text


func get_treasure_panel() -> RewardPanel:
	return _treasure_panel


func _add_summary(clues: int, level_count: int, is_complete: bool) -> void:
	var summary := HBoxContainer.new()
	summary.name = "Summary"
	summary.add_theme_constant_override(&"separation", 18)
	var book := TextureRect.new()
	book.texture = BOOK_IMAGE
	book.custom_minimum_size = Vector2(96, 96)
	book.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	book.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	summary.add_child(book)
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override(&"separation", 2)
	_count_label = Label.new()
	_count_label.text = "%d de %d pistas" % [clues, level_count]
	_count_label.add_theme_font_override(&"font", TITLE_FONT)
	_count_label.add_theme_font_size_override(&"font_size", 38)
	texts.add_child(_count_label)
	var hint := Label.new()
	hint.text = "¡Mapa completo!" if is_complete else "Reúne los %s fragmentos." % _count_word(level_count)
	hint.add_theme_font_override(&"font", TEXT_FONT)
	hint.add_theme_font_size_override(&"font_size", 26)
	texts.add_child(hint)
	var steps := StepProgress.new()
	steps.total = level_count
	steps.filled = clues
	steps.segment_size = Vector2(42, 14)
	steps.filled_fill = ScreenSound.PROGRESS_FILL
	steps.filled_edge = ScreenSound.PROGRESS_EDGE
	steps.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	texts.add_child(steps)
	summary.add_child(texts)
	_content.add_child(summary)
