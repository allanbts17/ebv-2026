extends NewTriviaFlowTest
## Recorre «Arma la escena» en el laboratorio arrastrando las piezas con el ratón, enviado al viewport.
## Ejecutar: godot --path . res://tests/lab/scene_build_flow_test.tscn
## Guarda capturas (prefijo «arma_») en user://test_screenshots y termina con código 0 si todo pasa.
##
## En los dos ejemplos, el lugar 0 es el lado izquierdo, el 1 el techo y el 2 el lado derecho.
## Ejemplo de la tienda: pieza 0 = techo, piezas 1 y 2 = banderas intercambiables.
## Ejemplo de las banderas: pieza 0 = techo, 1 = azul (derecha), 2 = roja (izquierda).

const TENT_SAMPLE := 11
const FLAGS_SAMPLE := 12
const ARCA_SAMPLE := 20
const DISTRACTOR_SAMPLE := 26
const LEFT := 0
const ROOF := 1
const RIGHT := 2

const SS := BuildSlot.State
const TS := OrderBox.State


func _run() -> void:
	_check_data_and_slots()
	await _frames()
	await _open_sample(TENT_SAMPLE)
	_check(_view() != null and _round().get_title() == "Arma la escena", "abre «Arma la escena» desde el catálogo")
	_check(_slots().size() == 3 and _tiles().size() == 3, "muestra tres lugares y tres piezas")
	var hidden := true
	for slot in _slots():
		hidden = hidden and slot.state == SS.EMPTY and slot.find_children("*", "Label", true, false).is_empty()
	_check(hidden and BuildSlot.ZONES[SS.EMPTY] == OverlayZoneStyle.Kind.NONE, "los lugares vacíos no se delatan")
	_check(_tiles()[0].state == TS.FILLED and _tiles()[0].shown_text == "Techo", "cada pieza muestra su nombre y dibujo")
	_check(_ready_button().disabled, "«Listo» espera a que todos los lugares tengan pieza")
	_check_layout()
	await _screenshot("arma_01_inicio")

	await _walk_drag()
	await _walk_place_replace_and_move()
	await _walk_first_error()
	await _walk_retry_and_help()
	await _walk_restart_and_double_taps()
	await _walk_distinct_pieces_and_layout()
	await _walk_arca_sample()
	await _walk_distractor_sample()
	await _walk_any_place()
	get_window().size = WIDE_SIZE
	await _open_sample(TENT_SAMPLE)
	await _frames(6)
	_check_layout()
	_check_round_fits("«Arma la escena» ancho")
	await _screenshot("arma_08_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	_run_finished = true


## La base conserva su proporción, todo cabe en el escenario y cada pieza ocupa su zona real.
func _check_layout() -> void:
	var base := _build().get_shown_base_rect()
	var image_size := _build()._data.base_image.get_size()
	_check(is_equal_approx(base.size.x / base.size.y, image_size.x / image_size.y), "la base conserva su proporción")
	var stage := Rect2(Vector2.ZERO, _stage().size).grow(0.5)
	var inside := true
	var aligned := true
	var comfortable := true
	for slot in _slots():
		var piece_rect := ImageFitting.to_shown(_build()._data.slot_areas[slot.slot_index], base)
		var image := slot.find_child("PieceImage", true, false) as TextureRect
		inside = inside and stage.encloses(piece_rect)
		aligned = aligned and Rect2(slot.position + image.position, image.size).is_equal_approx(piece_rect)
		comfortable = comfortable and slot.size.x >= SceneBuildExerciseView.MIN_TOUCH_SIZE.x - 0.01 \
				and slot.size.y >= SceneBuildExerciseView.MIN_TOUCH_SIZE.y - 0.01
	_check(inside, "la base y todos los lugares caben en el escenario")
	_check(aligned, "cada pieza se dibuja en su zona sobre la base")
	_check(comfortable, "cada lugar tiene una zona táctil cómoda")


func _walk_drag() -> void:
	await _click(_tiles()[1])
	await _wait(SceneBuildExerciseView.RETURN_SECONDS + 0.2)
	_check(_tiles()[1].state == TS.FILLED and not _is_floating(), "tocar una pieza sin arrastrarla la deja en la bandeja")
	var from := _center(_tiles()[0])
	var to := _center(_slot(ROOF))
	await _press_at(from)
	_push_drag_at(from.lerp(to, 0.5))
	await _frames()
	_check(_is_floating() and _tiles()[0].state == TS.USED, "la pieza sigue al dedo y deja su hueco en la bandeja")
	await _screenshot("arma_02_arrastrando")
	await _release_at(from + Vector2(0, 30))
	await _wait(SceneBuildExerciseView.RETURN_SECONDS + 0.1)
	_check(_tiles()[0].state == TS.FILLED and not _is_floating() and _slot(ROOF).state == SS.EMPTY,
			"soltada lejos de la escena, regresa a la bandeja")


func _walk_place_replace_and_move() -> void:
	var roof := _slot(ROOF).get_global_rect()
	var near := Vector2(roof.get_center().x, roof.position.y - 20.0)
	await _drag([_center(_tiles()[0]), near])
	_check(_piece_in(ROOF) == _piece_image(0), "soltada cerca de un lugar, se coloca sola en él")
	_check(_tiles()[0].state == TS.USED and _tiles()[0].disabled, "la pieza colocada deja su hueco en la bandeja")
	await _place(1, LEFT)
	await _place(2, LEFT)
	_check(_piece_in(LEFT) == _piece_image(2) and _tiles()[1].state == TS.FILLED, "poner una pieza sobre otra devuelve la anterior")
	_check(_ready_button().disabled, "«Listo» sigue bloqueado con un lugar libre")
	await _click(_slot(LEFT))
	_check(_piece_in(LEFT) == _piece_image(2), "tocar una pieza colocada no la mueve")
	await _move(LEFT, RIGHT)
	_check(_piece_in(RIGHT) == _piece_image(2) and _slot(LEFT).state == SS.EMPTY, "arrastrarla la lleva a otro lugar")
	await _drag([_center(_slot(ROOF)), _center(_tiles()[0])])
	_check(_slot(ROOF).state == SS.EMPTY and _tiles()[0].state == TS.FILLED, "arrastrarla fuera la devuelve a la bandeja")
	await _place(0, LEFT)
	await _place(1, ROOF)
	_check(not _ready_button().disabled, "«Listo» se activa con todos los lugares ocupados")
	await _screenshot("arma_03_armada_mal")


## Techo a la izquierda y bandera en el techo: dos lugares mal, la bandera de la derecha bien.
func _walk_first_error() -> void:
	await _press_primary()
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _feedback().get_message().contains(_sample(TENT_SAMPLE).hint),
			"un error muestra la pista")
	_check(_slot(LEFT).state == SS.WRONG and _slot(ROOF).state == SS.WRONG, "marca los lugares mal ocupados")
	_check(_slot(RIGHT).state == SS.CORRECT, "marca el lugar bien ocupado")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	_check(_slot(RIGHT).disabled, "la pieza bien puesta queda fija")
	await _screenshot("arma_04_error")


func _walk_retry_and_help() -> void:
	await _click(_slot(LEFT))
	_check(_slot(LEFT).state == SS.FILLED and _slot(ROOF).state == SS.FILLED, "el siguiente toque quita las marcas")
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "el panel vuelve a la instrucción")
	await _drag([_center(_slot(RIGHT)), _center(_tiles()[2])])
	_check(_piece_in(RIGHT) == _piece_image(2), "una pieza fija no se puede arrastrar")
	await _press_primary()
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	_check(_slot(LEFT).state == SS.HINTED, "la ayuda vacía los lugares no fijos y señala el primero libre")
	_check(_tiles()[1].state == TS.HINTED and _tiles()[0].state == TS.FILLED, "la ayuda señala una pieza que encaja")
	await _screenshot("arma_05_ayuda")
	await _place(1, LEFT)
	_check(_slot(LEFT).state == SS.FILLED and _tiles()[1].state == TS.USED, "la ayuda se sigue arrastrando la pieza")
	await _place(0, ROOF)
	await _press_primary()
	_check(_feedback().get_message() == _sample(TENT_SAMPLE).explanation, "muestra la explicación al acertar")
	_check(_round().is_solved() and not _primary().disabled and _slots().all(func(slot: BuildSlot) -> bool: return slot.state == SS.FILLED), "habilita «Continuar» y deja la escena sin marcas")
	await _screenshot("arma_06_acierto")


## Las banderas son intercambiables: aquí cada una va en el lado contrario al de antes.
func _walk_restart_and_double_taps() -> void:
	await _click(_restart_button())
	var all_empty := true
	for slot in _slots():
		all_empty = all_empty and slot.state == SS.EMPTY and not slot.disabled
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and all_empty and _tiles().size() == 3, "el reinicio deja los lugares vacíos y activos")
	await _place(2, RIGHT)
	_double_click(_slot(RIGHT))
	await _frames()
	_check(_piece_in(RIGHT) == _piece_image(2), "doble toque en una pieza colocada no la quita")
	_double_click(_tiles()[1])
	await _wait(SceneBuildExerciseView.RETURN_SECONDS + 0.2)
	_check(_tiles()[1].state == TS.FILLED and not _is_floating(), "doble toque en una pieza de la bandeja la deja ahí")
	await _place(1, LEFT)
	await _place(0, ROOF)
	# «Continuar» aparece donde estaba «Listo»: el segundo toque no debe saltar la explicación.
	await _wait_round_guard()
	_double_click(_ready_button())
	await _frames()
	_check(_completed_count == 0 and _round() != null, "doble toque en «Listo» no pulsa «Continuar»")
	if _round() == null:
		return
	_check(_round().is_solved(), "acepta las banderas intercambiadas")
	_push_mouse_button(_primary(), true)
	_push_mouse_button(_primary(), false)
	await _frames()
	_check(_completed_count == 0, "«Continuar» ignora un toque justo al aparecer")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("con ayuda"), "vuelve al catálogo; reiniciar no borra la ayuda usada")


## Piezas que no son intercambiables y diseño con el panel de error abierto.
func _walk_distinct_pieces_and_layout() -> void:
	await _open_sample(FLAGS_SAMPLE)
	await _place(0, ROOF)
	await _place(2, RIGHT)
	await _place(1, LEFT)
	await _press_primary()
	await _frames(4)
	_check(_slot(LEFT).state == SS.WRONG and _slot(RIGHT).state == SS.WRONG and _slot(ROOF).state == SS.CORRECT, "las banderas cambiadas de lado no valen")
	_check_layout()
	_check_round_fits("escena, bandeja y panel de error")
	await _screenshot("arma_07_vertical_error")
	await _leave()


## Piezas aprobadas del Arca (datos de prueba): tapa y un querubín a cada lado.
func _walk_arca_sample() -> void:
	await _open_sample(ARCA_SAMPLE)
	var sample := _sample(ARCA_SAMPLE)
	_check(sample.base_image.resource_path == "res://assets/arca/arca-base.webp", "usa la base aprobada del Arca")
	_check(_slots().size() == 3 and _tiles()[0].shown_text == "Tapa", "muestra la tapa y los dos querubines")
	_check_layout()
	await _place(2, 1)
	await _place(1, 2)
	await _place(0, 0)
	await _press_primary()
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _slot(0).state == SS.CORRECT, "los querubines no son intercambiables")
	await _move(1, 2)
	_check(_piece_in(2) == _piece_image(2) and _tiles()[1].state == TS.FILLED, "mover un querubín devuelve el otro a la bandeja")
	await _place(1, 1)
	await _press_primary()
	_check(_round().is_solved(), "arma el Arca con cada querubín en su lado")
	await _screenshot("arma_09_arca")
	await _leave()


## Una pieza que no va en la escena: ponerla es un error, la ayuda no la señala y al acertar se
## queda en la bandeja.
func _walk_distractor_sample() -> void:
	await _open_sample(DISTRACTOR_SAMPLE)
	_check(_slots().size() == 1 and _tiles().size() == 2, "con un distractor hay más piezas que lugares")
	for attempt in 2:
		await _place(0, 0)
		await _press_primary()
		_check(_feedback_state() == TriviaFeedback.State.WRONG and not _round().is_solved(), "poner el distractor es un error (%d)" % (attempt + 1))
		await _drag([_center(_slot(0)), _center(_tiles()[0])])
	await _press_help()
	_check(_tiles()[1].state == TS.HINTED and _tiles()[0].state == TS.FILLED, "la ayuda señala la pieza que sí va")
	await _place(1, 0)
	_check(not _ready_button().disabled, "«Listo» no espera al distractor")
	await _press_primary()
	_check(_round().is_solved() and _tiles()[0].state == TS.FILLED, "se resuelve con el distractor en la bandeja")
	await _leave()


## El lugar no importa: las mismas banderas valen en cualquier sitio y sobre toda la ilustración, y
## una pieza soltada sobre otra va al lugar libre más cercano.
func _walk_any_place() -> void:
	var data := _sample(FLAGS_SAMPLE)
	data.any_place = true
	await _open_sample(FLAGS_SAMPLE)
	var base := _build().get_shown_base_rect()
	await _place(0, LEFT)
	_check(_piece_in(LEFT) == _piece_image(0), "el techo se acepta en un lado")
	var piece_rect := ImageFitting.to_shown(data.get_piece_area(0, LEFT), base)
	_check(piece_rect.size.is_equal_approx(ImageFitting.to_shown(data.slot_areas[ROOF], base).size)
			and Rect2(Vector2.ZERO, _stage().size).grow(0.5).encloses(piece_rect), "la pieza conserva su tamaño y cabe en el escenario")
	await _place(1, LEFT)
	_check(_piece_in(LEFT) == _piece_image(0) and _tiles()[1].state == TS.USED, "soltada sobre otra, va a un lugar libre")
	await _wait_round_guard()
	await _drag([_center(_tiles()[2]), _stage().get_global_transform() * base.get_center()])
	_check(_tiles()[2].state == TS.USED, "soltada en cualquier parte de la ilustración, se coloca")
	await _screenshot("arma_10_sin_lugar_fijo")
	await _press_primary()
	_check(_round().is_solved(), "con las piezas correctas se resuelve en cualquier orden")
	await _leave()
	data.any_place = false


func _check_touch_areas() -> void:
	var own := Rect2(0, 0, 50, 10)
	var neighbors: Array[Rect2] = [own, Rect2(0, 12, 50, 10)]
	_check(ImageFitting.owns_point(Vector2(5, 5), own, neighbors), "una zona recibe los toques de su zona real")
	_check(not ImageFitting.owns_point(Vector2(5, 15), own, neighbors), "una zona agrandada cede los toques de su vecina")
	_check(ImageFitting.owns_point(Vector2(5, 11), own, neighbors), "conserva el espacio entre las dos")


func _check_data_and_slots() -> void:
	_check_touch_areas()
	var texture := PlaceholderTexture2D.new()
	var data := SceneBuildExerciseData.new()
	data.prompt = "Prueba"
	data.piece_names = PackedStringArray(["a", "b"])
	data.piece_images = [texture, texture]
	data.piece_kinds = PackedStringArray(["x", "y"])
	data.slot_areas = [Rect2(0, -0.5, 1, 0.5), Rect2(1.0, 0.2, 0.3, 0.3)]
	data.slot_kinds = PackedStringArray(["y", "x"])
	_check(not data.is_valid(), "exige una ilustración base")
	data.base_image = texture
	_check(data.is_valid(), "datos completos son válidos")
	_check(data.fits(0, 1) and not data.fits(0, 0), "una pieza encaja en un lugar de su clase")
	_check(data.get_scene_bounds().is_equal_approx(Rect2(0, -0.5, 1.3, 1.5)), "la escena abarca los lugares que salen de la base")
	data.any_place = true
	_check(data.is_valid() and data.fits(0, 0) and data.fits(0, 1), "si el lugar no importa, una pieza encaja en todos")
	data.slot_kinds = PackedStringArray(["y", "z"])
	_check(not data.fits(0, 0) and not data.fits(0, 1), "un distractor no encaja en ninguno")
	data.any_place = false
	data.slot_kinds = PackedStringArray(["x", "x"])
	_check(not data.is_valid(), "rechaza lugares sin una pieza que encaje")
	data.slot_areas = [Rect2(0, 0, 1, 1)]
	data.slot_kinds = PackedStringArray(["x"])
	_check(data.is_valid() and data.get_slot_count() == 1, "acepta una pieza de más de otra clase")
	data.piece_kinds = PackedStringArray(["x", "x"])
	_check(not data.is_valid(), "rechaza una pieza de más que también encajaría")
	data.piece_kinds = PackedStringArray(["x", "y"])
	data.slot_areas = [Rect2(0, -0.5, 1, 0.5), Rect2(1.0, 0.2, 0.3, 0.3)]
	data.slot_kinds = PackedStringArray(["y", "x"])
	data.piece_images = [texture]
	_check(not data.is_valid(), "rechaza listas de distinto tamaño")

	var slots := OrderSlots.new(2)
	_check(slots.place_at(1, 1) == OrderSlots.EMPTY and slots.slot_of(1) == 1, "coloca una ficha en una casilla concreta")
	_check(slots.place_at(0, 1) == 1 and not slots.is_tile_placed(1), "devuelve la ficha desplazada")
	_check(slots.place_at(0, 0) == OrderSlots.EMPTY and slots.tile_at(0) == OrderSlots.EMPTY, "una ficha no ocupa dos casillas")
	slots.lock(1)
	_check(slots.place_at(1, 1) == OrderSlots.EMPTY and slots.tile_at(1) == 0, "una casilla bloqueada no se reemplaza")


# --- Ayudantes ---------------------------------------------------------------

func _place(piece_index: int, slot_index: int) -> void:
	await _wait_round_guard()
	await _drag([_center(_tiles()[piece_index]), _center(_slot(slot_index))])


func _move(from_slot: int, to_slot: int) -> void:
	await _wait_round_guard()
	await _drag([_center(_slot(from_slot)), _center(_slot(to_slot))])


func _center(control: Control) -> Vector2:
	return control.get_global_rect().get_center()


func _is_floating() -> bool:
	return (_view() as SceneBuildExerciseView)._floating.visible


func _view() -> TriviaExerciseView:
	return _lab.find_child("SceneBuildExercise", true, false) as SceneBuildExerciseView


func _build() -> SceneBuildExerciseView:
	return _view() as SceneBuildExerciseView


func _sample(index: int) -> SceneBuildExerciseData:
	return _lab.samples[index] as SceneBuildExerciseData


func _stage() -> Control:
	return _view().find_child("Stage", true, false) as Control


func _ready_button() -> Button:
	return _primary()


func _slots() -> Array[BuildSlot]:
	var slots: Array[BuildSlot] = []
	for child in _view().find_child("Slots", true, false).get_children():
		if child is BuildSlot and not child.is_queued_for_deletion():
			slots.append(child)
	return slots


func _slot(index: int) -> BuildSlot:
	return _slots()[index]


func _tiles() -> Array[OrderBox]:
	var tiles: Array[OrderBox] = []
	for child in _view().find_child("Tray", true, false).get_children():
		if child is OrderBox and not child.is_queued_for_deletion():
			tiles.append(child)
	return tiles


func _piece_image(piece_index: int) -> Texture2D:
	return _build()._data.piece_images[piece_index]


func _piece_in(slot_index: int) -> Texture2D:
	return _slot(slot_index).shown_piece
