class_name NotebookScreen
extends RewardScreen
## «Mi cuaderno» (recompensas.html, cuaderno con 0, 2 y 5 pistas): cuántos sellos hay, una fila
## por zona con su sello (tenue y con candado si falta) y el estado de la Carta Sellada. Tocar
## una fila avisa `seal_selected` para mostrar el sello o explicar cómo ganarlo. Pie: «Mapa» y
## «Abrir la carta», que solo se activa con todos los sellos; abierta la carta, «Ver mensaje».

signal seal_selected(level_index: int)

const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")
const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")
const TITLE_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const TEXT_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-600.ttf")

var _rows: Array[NotebookRow] = []
var _count_label: Label
var _letter_panel: RewardPanel


func show_notebook(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	var level_count := expedition.get_level_count()
	var seals := progress.count_seals(expedition)
	var is_complete := progress.has_all_seals(expedition)
	_set_heading("Cuaderno de exploración", "Mi cuaderno", "Volver al mapa")
	_add_summary(seals, level_count, is_complete)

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
		row.show_seal(expedition, level_index, progress.has_seal(expedition.get_level(level_index)))
		row.pressed.connect(seal_selected.emit.bind(level_index))
		rows.add_child(row)
		_rows.append(row)
	_content.add_child(journal)

	if progress.is_letter_opened():
		_letter_panel = _add_panel(RewardPanel.Look.GREEN, "¡Carta abierta!",
				"Puedes volver a leer y escuchar su mensaje.", SCROLL_IMAGE)
	elif is_complete:
		_letter_panel = _add_panel(RewardPanel.Look.GREEN, "¡La carta te espera!",
				"Usa tus sellos para descubrir su mensaje.", SCROLL_IMAGE)
	else:
		var missing := level_count - seals
		_letter_panel = _add_panel(RewardPanel.Look.PAPER, "Carta Sellada",
				"Falta 1 sello para abrirla." if missing == 1 else "Faltan %d sellos para abrirla." % missing,
				SCROLL_IMAGE)
	_set_actions("Mapa", "Ver mensaje" if progress.is_letter_opened() else "Abrir la carta", is_complete)


func get_rows() -> Array[NotebookRow]:
	return _rows


func get_count_text() -> String:
	return _count_label.text


func get_letter_panel() -> RewardPanel:
	return _letter_panel


func _add_summary(seals: int, level_count: int, is_complete: bool) -> void:
	var summary := HBoxContainer.new()
	summary.name = "Summary"
	summary.alignment = BoxContainer.ALIGNMENT_CENTER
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
	_count_label.text = "%d de %d sellos" % [seals, level_count]
	_count_label.add_theme_font_override(&"font", TITLE_FONT)
	_count_label.add_theme_font_size_override(&"font_size", 38)
	texts.add_child(_count_label)
	var hint := Label.new()
	hint.text = "¡Colección completa!" if is_complete else "Reúne los %s Sellos de Valor." % _count_word(level_count)
	hint.add_theme_font_override(&"font", TEXT_FONT)
	hint.add_theme_font_size_override(&"font_size", 26)
	texts.add_child(hint)
	var steps := StepProgress.new()
	steps.total = level_count
	steps.filled = seals
	steps.segment_size = Vector2(42, 14)
	steps.filled_fill = ScreenSound.PROGRESS_FILL
	steps.filled_edge = ScreenSound.PROGRESS_EDGE
	steps.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	texts.add_child(steps)
	summary.add_child(texts)
	_content.add_child(summary)
