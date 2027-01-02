class_name ExercisePlayer
extends RefCounted
## Juega un reto con toques, como lo haría un niño: lo resuelve (`solve`) o se equivoca a propósito
## (`make_mistake`). Lo comparten la prueba de contenido y el recorrido completo. La prueba que lo usa
## (`_host`) envía los toques y espera el instante que pide el juego.

## Lo más que se juega en vivo una prueba de acción antes de darla por atascada.
const LIVE_LIMIT_MSEC := 60000

## Los objetos que caen o suben se atrapan en tiempo real, en vez de adelantar el reloj del reto.
var plays_live: bool = false
var session: PointSession

var _host: FlowTestBase


func _init(host: FlowTestBase) -> void:
	_host = host


## El centro del objetivo o, si lo ocupa otro más pequeño (el fuego dentro de la nube), el primer
## lugar de su zona fuera de los demás.
func own_spot(data: SceneSearchExerciseData, target_index: int, shown: Rect2) -> Vector2:
	var area := ImageFitting.to_shown(data.target_areas[target_index], shown)
	var smaller: Array[Rect2] = []
	for other in data.target_areas:
		if other.get_area() < data.target_areas[target_index].get_area():
			smaller.append(ImageFitting.to_shown(other, shown))
	for fraction: Vector2 in [Vector2(0.5, 0.5), Vector2(0.12, 0.4), Vector2(0.88, 0.4), Vector2(0.5, 0.12), Vector2(0.5, 0.88)]:
		var spot := area.position + area.size * fraction
		if not smaller.any(func(other: Rect2) -> bool: return other.has_point(spot)):
			return spot
	return area.get_center()


# --- Solución por formato -----------------------------------------------------------

func solve(exercise: TriviaExerciseData) -> void:
	if exercise is ChoiceExerciseData:
		await _host._click(children("Cards")[(exercise as ChoiceExerciseData).correct_index])
	elif exercise is SelectAllExerciseData:
		for option_index in (exercise as SelectAllExerciseData).correct_indices:
			await _host._click(children("Cards")[option_index])
		await _host._click(find("PrimaryButton"))
	elif exercise is PairingExerciseData:
		for pair_index in (exercise as PairingExerciseData).get_pair_count():
			for column: String in ["LeftColumn", "RightColumn"]:
				for item: PairingItem in children(column):
					if item.item_index == pair_index:
						await _host._click(item)
	elif exercise is WordOrderExerciseData or exercise is StoryOrderExerciseData:
		await _solve_ordering(exercise)
	elif exercise is ArcadeExerciseData:
		if plays_live:
			await _play_arcade(true, session.get_round().is_solved)
		else:
			await _solve_arcade()
	elif exercise is StampSortExerciseData:
		await _solve_stamps(exercise as StampSortExerciseData)
	elif exercise is LanternSearchExerciseData:
		await _solve_lantern(exercise as LanternSearchExerciseData)
	elif exercise is ExcavationExerciseData:
		await _solve_excavation(exercise as ExcavationExerciseData)
	elif exercise is MemoryExerciseData:
		await _solve_memory()
	elif exercise is CombinationLockExerciseData:
		await _solve_lock(exercise as CombinationLockExerciseData)
	elif exercise is WaterPathExerciseData:
		await _solve_water()
	elif exercise is JigsawExerciseData:
		await _solve_jigsaw()
	elif exercise is SceneSearchExerciseData:
		await _solve_search(exercise as SceneSearchExerciseData)
	elif exercise is SceneBuildExerciseData:
		await _solve_build(exercise as SceneBuildExerciseData)
	elif exercise is CountShareExerciseData:
		var data := exercise as CountShareExerciseData
		for basket_index in data.get_basket_count():
			for token in data.basket_targets[basket_index]:
				await _host._wait(CountShareExerciseView.PRESS_GUARD_MSEC / 1000.0 + 0.02)
				await _host._click((exercise_view() as CountShareExerciseView).get_basket(basket_index).get_plus_button())
		await _host._click(find("PrimaryButton"))


func _solve_ordering(exercise: TriviaExerciseData) -> void:
	var texts := (exercise as WordOrderExerciseData).get_letters() if exercise is WordOrderExerciseData \
			else (exercise as StoryOrderExerciseData).captions
	for text in texts:
		for box: OrderBox in children("Tray"):
			if box.shown_text == text and box.state == OrderBox.State.FILLED:
				await _host._click(box)
				break
	await _host._click(find("PrimaryButton"))


func _solve_search(data: SceneSearchExerciseData) -> void:
	var view := exercise_view() as SceneSearchExerciseView
	var image := view.find_child("SceneImage", true, false) as Control
	for target_index in data.get_target_count():
		var spot := own_spot(data, target_index, view.get_shown_image_rect())
		await _host._wait_ready()
		await _host._click_at(image.get_global_transform() * spot)


## Arrastra cada pieza que va en la escena; los distractores se quedan en la bandeja.
func _solve_build(data: SceneBuildExerciseData) -> void:
	for slot_index in data.get_slot_count():
		for piece_index in data.get_piece_count():
			var tile := children("Tray")[piece_index] as OrderBox
			if data.fits(piece_index, slot_index) and tile.state != OrderBox.State.USED:
				var slot := (exercise_view() as SceneBuildExerciseView)._slot_buttons[slot_index]
				await _host._wait_ready()
				await _drag(tile.get_global_rect().get_center(), slot.get_global_rect().get_center())
				_host._check(tile.state == OrderBox.State.USED, "«%s» queda en la escena" % data.piece_names[piece_index])
				break
	await _host._click(find("PrimaryButton"))


func _drag(from: Vector2, to: Vector2) -> void:
	_host._push_mouse_motion_at(from)
	_host._push_mouse_button_at(from, true)
	for step in 5:
		await _host.get_tree().process_frame
		_host._push_drag(from.lerp(to, (step + 1.0) / 5.0))
	_host._push_mouse_button_at(to, false)
	await _host._frames()


## El reloj lo mueve la prueba. Los objetos aparecen de los datos; todos deben poder mostrarse.
func _solve_arcade() -> void:
	var view := exercise_view() as ArcadeExerciseView
	view.set_process(false)
	await _host._wait_ready()
	await _host._click_at(_at(view._field, view._field.size * Vector2(0.5, 0.3)))
	for step in 80:
		view.advance(0.05)
	await _host._screenshot("contenido_%s_jugando" % file_id(view._data))
	_host._check(view.is_running() and not view.get_items().is_empty(), "%s: los objetos entran en juego" % file_id(view._data))
	view._clear_items()
	view._score = 0
	view._spawn_wait = 1000.0
	var guard := 12
	while not session.get_round().is_solved() and guard > 0:
		guard -= 1
		view._kind_bag = [true]
		view._spawn()
		var item := view.get_items()[0]
		await _host._wait_ready()
		if view is CatchExerciseView:
			var mouth := (view as CatchExerciseView).get_mouth_rect()
			item.position = Vector2(mouth.get_center().x - item.size.x / 2.0, mouth.position.y - item.size.y - 2.0)
			view.advance(0.05)
			view.advance(0.05)
		else:
			item.position.y = 120.0
			await _host._click_at(_at(item, item.size / 2.0))


func _solve_stamps(data: StampSortExerciseData) -> void:
	var view := exercise_view() as StampSortExerciseView
	for card_index in data.cards.size():
		await _host._click(view._buttons[data.card_sides[card_index]])
		await _host._wait(StampSortExerciseView.CLASSIFY_GUARD_MSEC / 1000.0 + 0.02)


## Lleva la luz a cada objetivo y lo toca cuando ya se ve.
func _solve_lantern(data: LanternSearchExerciseData) -> void:
	var view := exercise_view() as LanternSearchExerciseView
	for target_index in data.get_target_count():
		var spot := own_spot(data, target_index, view.get_shown_image_rect())
		for tap in 2:
			await _host._wait_ready()
			if not view._progress.is_found(target_index):
				await _host._click_at(_at(view._stage, spot))
		_host._check(view._progress.is_found(target_index), "la linterna descubre «%s»" % data.target_names[target_index])


func _solve_excavation(data: ExcavationExerciseData) -> void:
	await _dig_and_choose(data.correct_index)


## Frota la arena de un objeto, si aún la tiene, y lo toca.
func _dig_and_choose(index: int) -> void:
	var view := exercise_view() as ExcavationExerciseView
	var mound := view.get_items()[index]
	await _host._wait_ready()
	if not mound.is_excavated:
		var last := _at(mound, Vector2(12.0, mound.size.y * 0.1))
		_host._push_mouse_button_at(last, true)
		for row in 7:
			var y := mound.size.y * (0.08 + row * 0.13)
			for step in 5:
				var fraction := step / 4.0 if row % 2 == 0 else 1.0 - step / 4.0
				last = _at(mound, Vector2(lerpf(12.0, mound.size.x - 12.0, fraction), y))
				_host._push_drag(last)
				await _host.get_tree().process_frame
		_host._push_mouse_button_at(last, false)
		await _host._wait(0.4)
		_host._check(mound.is_excavated, "frotar desentierra «%s»" % mound.item_name)
	await _host._click_at(_at(mound, mound.size / 2.0))


func _solve_memory() -> void:
	var view := exercise_view() as MemoryExerciseView
	while view.is_showing():
		await _host.get_tree().process_frame
	while not view.get_board().is_complete():
		for slot: int in view.get_board().next_pair():
			await _host._click(view._cards[slot])


func _solve_lock(data: CombinationLockExerciseData) -> void:
	var view := exercise_view() as CombinationLockExerciseView
	for wheel_index in data.wheels.size():
		while not view._is_wheel_right(wheel_index):
			await _host._click(view.get_wheels()[wheel_index].get_down_button())
	if data.has_sentence():
		var text := data.sentence
		for wheel_index in data.wheels.size():
			var gap := text.find(FillBlankExerciseData.BLANK)
			text = text.substr(0, gap) + data.wheels[wheel_index][data.solution_indices[wheel_index]] \
					+ text.substr(gap + FillBlankExerciseData.BLANK.length())
		_host._check(view.get_sentence_text() == text, "el candado forma la frase «%s»" % text)
	await _host._click(find("PrimaryButton"))


func _solve_water() -> void:
	var view := exercise_view() as WaterPathExerciseView
	var guard := 60
	while not view.get_board().is_solved() and guard > 0:
		guard -= 1
		await _host._click(view._tiles[view.get_board().next_wrong_cell()])


func _solve_jigsaw() -> void:
	var view := exercise_view() as JigsawExerciseView
	for piece_index in view.get_pieces().size():
		var piece := view.get_pieces()[piece_index]
		await _host._wait(0.3)
		await _host._wait_ready()
		await _host._click_at(_at(piece, piece.size / 2.0))
		await _host._click(view.get_cells()[piece_index])
	await _host._wait(0.3)
	await _host._click(find("PrimaryButton"))


# --- Errores a propósito --------------------------------------------------------------

## Falso en «Flujo de agua», que no tiene errores: ofrece ayuda tras muchos giros (`turn_until_help`).
func can_fail(exercise: TriviaExerciseData) -> bool:
	return not exercise is WaterPathExerciseData


## Comete un error. Se puede repetir en el mismo reto; no toma en cuenta lo ya resuelto.
func make_mistake(exercise: TriviaExerciseData) -> void:
	var mistakes := session.get_run().mistakes
	await _host._wait_ready()
	if exercise is ChoiceExerciseData:
		var correct := (exercise as ChoiceExerciseData).correct_index
		await _host._click(children("Cards")[0 if correct != 0 else 1])
	elif exercise is SelectAllExerciseData:
		await _fail_select_all(exercise as SelectAllExerciseData)
	elif exercise is PairingExerciseData:
		var view := exercise_view() as PairingExerciseView
		await _host._click(view._left_items[0])
		await _host._click(view._right_items[1])
	elif exercise is WordOrderExerciseData or exercise is StoryOrderExerciseData:
		await _fail_ordering()
	elif exercise is ArcadeExerciseData:
		await _play_arcade(false, func() -> bool: return session.get_run().mistakes > mistakes)
	elif exercise is StampSortExerciseData:
		var view := exercise_view() as StampSortExerciseView
		await _host._click(view._buttons[1 - (exercise as StampSortExerciseData).card_sides[view.get_card_index()]])
	elif exercise is LanternSearchExerciseData:
		await _fail_lantern(mistakes)
	elif exercise is ExcavationExerciseData:
		var data := exercise as ExcavationExerciseData
		await _dig_and_choose((data.correct_index + 1) % data.item_names.size())
	elif exercise is MemoryExerciseData:
		await _fail_memory(mistakes)
	elif exercise is CombinationLockExerciseData:
		await _fail_lock()
	elif exercise is JigsawExerciseData:
		await _fail_jigsaw()
	elif exercise is SceneSearchExerciseData:
		await _fail_search()
	elif exercise is SceneBuildExerciseData:
		await _fail_build(exercise as SceneBuildExerciseData)
	elif exercise is CountShareExerciseData:
		await _fail_count(exercise as CountShareExerciseData)


## Gira una loseta que no puede resolver el camino hasta que se ofrece la ayuda.
func turn_until_help(data: WaterPathExerciseData) -> void:
	var view := exercise_view() as WaterPathExerciseView
	for cell in view._tiles.size():
		var probe := WaterPathBoard.new(data)
		var is_safe := true
		for turn in 4:
			is_safe = probe.rotate_tile(cell) and not probe.is_solved() and is_safe
		if is_safe:
			while not view.offers_help():
				await _host._click(view._tiles[cell])
			return


## La primera vez marca una que sobra; después repite la misma selección.
func _fail_select_all(data: SelectAllExerciseData) -> void:
	var view := exercise_view() as SelectAllExerciseView
	if view.get_selected().is_empty():
		var chosen := 0
		for option_index in data.options.size():
			if not data.is_option_correct(option_index):
				chosen = option_index
		await _host._click(children("Cards")[chosen])
	await _host._click(find("PrimaryButton"))


## La bandeja nunca sale resuelta: colocarla tal cual es un error. Después devuelve una ficha
## equivocada y la pone otra vez.
func _fail_ordering() -> void:
	for box: OrderBox in children("SlotRow"):
		if box.state != OrderBox.State.EMPTY and not box.disabled:
			await _host._click(box)
			break
	for box: OrderBox in children("Tray"):
		if box.state == OrderBox.State.FILLED:
			await _host._click(box)
	await _host._click(find("PrimaryButton"))


func _fail_search() -> void:
	var view := exercise_view() as SceneSearchExerciseView
	var image := view.find_child("SceneImage", true, false) as Control
	var spot := _empty_spot(view, func(point: Vector2) -> bool:
		return not view._targets.any(func(target: SceneTarget) -> bool: return target._has_point(point - target.position)))
	await _host._click_at(image.get_global_transform() * spot)


## En la oscuridad el primer toque solo lleva la luz; el error es tocar algo ya iluminado.
func _fail_lantern(mistakes: int) -> void:
	var view := exercise_view() as LanternSearchExerciseView
	var spot := _empty_spot(view, func(point: Vector2) -> bool: return view._target_at(point) == SceneSearchProgress.NONE)
	for tap in 2:
		if session.get_run().mistakes == mistakes:
			await _host._wait_ready()
			await _host._click_at(_at(view._stage, spot))


## Un lugar de la ilustración donde no hay nada que encontrar.
func _empty_spot(view: SceneSearchExerciseView, is_empty: Callable) -> Vector2:
	var shown := view.get_shown_image_rect()
	for row in range(1, 20):
		for column in range(1, 20):
			var spot := shown.position + shown.size * Vector2(column, row) / 20.0
			if is_empty.call(spot):
				return spot
	_host._check(false, "la ilustración tiene un lugar sin objetivos")
	return shown.get_center()


## Solo es error volver a fallar una pareja cuya carta ya se vio.
func _fail_memory(mistakes: int) -> void:
	var view := exercise_view() as MemoryExerciseView
	var partner := view.get_board().get_partner(0)
	var other := 1 if partner != 1 else 2
	for first: int in [0, partner]:
		if session.get_run().mistakes > mistakes:
			return
		for slot: int in [first, other]:
			while view.is_showing():
				await _host.get_tree().process_frame
			await _host._click(view._cards[slot])


func _fail_lock() -> void:
	var view := exercise_view() as CombinationLockExerciseView
	await _host._click(view.get_wheels()[0]._up)
	if view._is_wheel_right(0):
		await _host._click(view.get_wheels()[0]._up)
	await _host._click(find("PrimaryButton"))


## Primero cada pieza en la casilla siguiente a la suya; después intercambia dos arrastrando.
func _fail_jigsaw() -> void:
	var view := exercise_view() as JigsawExerciseView
	var pieces := view.get_pieces()
	if view.placed_count() == 0:
		for index in pieces.size():
			await _host._wait(0.3)
			await _host._wait_ready()
			await _host._click_at(_at(pieces[index], pieces[index].size / 2.0))
			await _host._click(view.get_cells()[(index + 1) % pieces.size()])
	else:
		await _drag(_at(pieces[0], pieces[0].size / 2.0), _at(pieces[2], pieces[2].size / 2.0))
	await _host._wait(0.3)
	await _host._click(find("PrimaryButton"))


func _fail_build(data: SceneBuildExerciseData) -> void:
	var view := exercise_view() as SceneBuildExerciseView
	for slot_index in data.get_slot_count():
		if view._slots.tile_at(slot_index) != SceneBuildExerciseView.NONE:
			continue
		var free := range(data.get_piece_count()).filter(func(piece: int) -> bool: return not view._slots.is_tile_placed(piece))
		var wrong := free.filter(func(piece: int) -> bool: return not data.fits(piece, slot_index))
		var piece: int = wrong[0] if not wrong.is_empty() else free[0]
		await _host._wait_ready()
		await _drag(view._tiles[piece].get_global_rect().get_center(), view._slot_buttons[slot_index].get_global_rect().get_center())
	await _host._click(find("PrimaryButton"))


## Pone una ficha y la devuelve, y comprueba un reparto que no es el pedido.
func _fail_count(data: CountShareExerciseData) -> void:
	var view := exercise_view() as CountShareExerciseView
	var basket := view.get_basket(0)
	var guard := CountShareExerciseView.PRESS_GUARD_MSEC / 1000.0 + 0.02
	await _host._click(basket.get_plus_button())
	await _host._click(basket.get_minus_button())
	await _host._wait(guard)
	await _host._click(basket.get_plus_button())
	if data.is_distribution_correct(view.get_counts()):
		await _host._wait(guard)
		await _host._click(basket.get_plus_button())
	await _host._click(find("PrimaryButton"))


# --- Pruebas de acción en tiempo real -------------------------------------------------

## Atrapa o revienta los objetos que encajan (`wants_good`) o los que no, hasta que `is_done`.
func _play_arcade(wants_good: bool, is_done: Callable) -> void:
	var view := exercise_view() as ArcadeExerciseView
	var deadline := Time.get_ticks_msec() + LIVE_LIMIT_MSEC
	await _host._wait_ready()
	if view is CatchExerciseView:
		await _play_catch(view as CatchExerciseView, wants_good, is_done, deadline)
		return
	if not view.is_running():
		await _host._click_at(_at(view._field, view._field.size / 2.0))
	while not is_done.call() and Time.get_ticks_msec() < deadline:
		var bubble := _reachable_bubble(view, wants_good)
		if bubble != null and session.get_round().is_accepting_input():
			await _host._click_at(_at(view._field, bubble.position + bubble.size / 2.0))
		else:
			await _host.get_tree().process_frame


## Una burbuja del grupo pedido que se ve entera y no tiene otra encima.
func _reachable_bubble(view: ArcadeExerciseView, wants_good: bool) -> ArcadeItem:
	var items := view.get_items()
	for item in items:
		var center := item.position + item.size / 2.0
		if item.is_good != wants_good or item.state == ArcadeItem.State.WRONG \
				or center.y < item.size.y / 2.0 or center.y > view._field.size.y - 30.0:
			continue
		var touched := items.filter(func(other: ArcadeItem) -> bool: return other.is_touched(center))
		if touched.back() == item:
			return item
	return null


## Desliza el dedo sin soltarlo: va al carril del objeto que busca y se aparta de los otros.
func _play_catch(view: CatchExerciseView, wants_good: bool, is_done: Callable, deadline: int) -> void:
	var at := _at(view._field, view._field.size / 2.0)
	_host._push_mouse_motion_at(at)
	_host._push_mouse_button_at(at, true)
	while not is_done.call() and Time.get_ticks_msec() < deadline:
		var falling := view.get_items().filter(func(item: ArcadeItem) -> bool:
			return item.position.y + item.size.y - 24.0 < view.get_mouth_rect().end.y)
		falling.sort_custom(func(a: ArcadeItem, b: ArcadeItem) -> bool: return a.position.y + a.size.y > b.position.y + b.size.y)
		if not falling.is_empty():
			var nearest: ArcadeItem = falling[0]
			var wanted := falling.filter(func(item: ArcadeItem) -> bool: return item.is_good == wants_good)
			var lane: int = nearest.lane if wanted.is_empty() else (wanted[0] as ArcadeItem).lane
			if nearest.is_good != wants_good and lane == nearest.lane:
				lane = (lane + 1) % ArcadeExerciseView.LANES
			at = _at(view._field, Vector2(view.lane_center(lane), view._field.size.y / 2.0))
			_host._push_drag(at)
		await _host.get_tree().process_frame
	_host._push_mouse_button_at(at, false)
	await _host._frames()


# --- Ayudantes ----------------------------------------------------------------------

func file_id(exercise: TriviaExerciseData) -> String:
	return exercise.resource_path.get_file().get_basename()


## Punto de un control en coordenadas de la pantalla.
func _at(control: Control, local: Vector2) -> Vector2:
	return control.get_global_transform() * local


func find(node_name: String) -> Control:
	return session.get_round().find_child(node_name, true, false) as Control


func exercise_view() -> TriviaExerciseView:
	return find("ExerciseHolder").get_child(0) as TriviaExerciseView


func children(node_name: String) -> Array[Node]:
	return exercise_view().find_child(node_name, true, false).get_children()
