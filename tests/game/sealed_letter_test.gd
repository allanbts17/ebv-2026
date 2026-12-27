extends GameFlowTestBase
## La Carta Sellada con clics de ratón: reglas y datos, «¡Los cinco sellos!», colocar los sellos con
## aciertos, errores, ayuda tras dos errores y dobles toques, el guardado al encajar el último, el
## mensaje, el resumen y la consulta posterior.
## Ejecutar: godot --path . res://tests/game/sealed_letter_test.tscn

const Outcome := SealedLetter.Outcome
const Mark := LetterPhrase.Mark


func _run() -> void:
	_check_data()
	_check_rules()
	_check_progress()
	await _walk_all_seals()
	await _walk_errors_and_help()
	await _walk_leave_and_return()
	await _walk_open_letter()
	await _walk_message_and_summary()
	await _walk_senior_letter()
	_clear_files()
	_run_finished = true


# --- Datos y reglas --------------------------------------------------------------

func _check_data() -> void:
	var letter := _expedition().letter
	_check(letter != null and letter.is_valid(5), "la Carta Sellada es válida para cinco zonas")
	_check(not letter.is_valid(4), "la carta necesita una frase por zona")
	var saved_order := letter.tray_order
	letter.tray_order = PackedInt32Array([0, 0, 1, 2, 3])
	_check(not letter.is_valid(5) and not _expedition().is_valid(), "la bandeja debe traer cada sello una vez")
	letter.tray_order = saved_order
	var saved_phrases := letter.phrases
	letter.phrases = PackedStringArray(["a", "b ___", "c ___", "d ___", "e ___"])
	_check(not letter.is_valid(5), "cada frase necesita su espacio")
	letter.phrases = saved_phrases
	_check(_expedition().is_valid(), "la expedición vuelve a ser válida")
	_check(letter.phrases[0].begins_with("Jesús es santo y digno") and letter.message.contains("Lucas 11:28"),
		"los dos modos comparten las frases y el mensaje")


func _check_rules() -> void:
	var letter := SealedLetter.new(5)
	_check(letter.touch_phrase(0) == Outcome.IGNORED, "sin sello elegido una frase no cambia")
	letter.select_seal(2)
	_check(letter.get_selected_seal() == 2, "se elige un sello")
	letter.select_seal(2)
	_check(letter.get_selected_seal() == SealedLetter.NONE, "tocar el sello elegido lo suelta")
	letter.select_seal(2)
	_check(letter.touch_phrase(0) == Outcome.WRONG and letter.get_selected_seal() == SealedLetter.NONE
		and letter.count_solved() == 0, "un sello que no encaja vuelve a la bandeja")
	_check(not letter.is_help_available(), "un error no ofrece ayuda")
	letter.select_seal(2)
	letter.touch_phrase(1)
	_check(letter.is_help_available() and letter.get_help_seal() == 2, "dos errores ofrecen ayuda para el sello que no encajó")
	letter.select_seal(2)
	_check(letter.touch_phrase(2) == Outcome.CORRECT and letter.is_solved(2), "un sello encaja en su frase")
	_check(not letter.is_help_available(), "al encajar, la cuenta de errores empieza de nuevo")
	_check(not letter.select_seal(2) and letter.get_help_seal() == 0, "un sello colocado ya no se elige")
	letter.select_seal(0)
	_check(letter.touch_phrase(2) == Outcome.IGNORED and letter.get_selected_seal() == 0, "una frase resuelta no cambia ni cuenta como error")
	for seal in [0, 1, 3, 4]:
		if letter.get_selected_seal() != seal:
			letter.select_seal(seal)
		letter.touch_phrase(seal)
	_check(letter.is_open() and not letter.is_help_available(), "con los cinco sellos la carta se abre")


func _check_progress() -> void:
	var expedition := _expedition()
	var progress := ExpeditionProgress.new()
	_check(not progress.open_letter(expedition) and not progress.is_letter_opened(), "sin los cinco sellos la carta no se abre")
	for level in expedition.levels:
		_complete_points(progress, level, level.get_point_count())
	_check(progress.open_letter(expedition) and progress.is_letter_opened(), "con los cinco sellos la carta se abre")
	_check(not progress.open_letter(expedition), "la carta se abre una sola vez")
	_store().save(progress)
	_check(_saved().is_letter_opened(), "la carta abierta se guarda")
	_store().clear()


# --- Recorrido -------------------------------------------------------------------

## Las cinco zonas completas, con el último sello ganado pero sin entregar.
func _walk_all_seals() -> void:
	for level in _expedition().levels:
		_complete_points(_game.get_progress(), level, level.get_point_count())
	for level_index in 4:
		_game.get_progress().deliver_seal(_level(level_index))
	_save()
	_game.show_map()
	await _wait_shield()
	_check(_map().get_notebook_button().get_detail() == "5 de 5 sellos", "el mapa cuenta los cinco sellos")
	_check(_map().get_letter_button().look == FooterAction.Look.GOLD and _map().get_letter_button().get_detail() == "Disponible",
		"con los cinco sellos la Carta Sellada se vuelve dorada")
	_check_map_layout("mapa completo")
	await _screenshot("carta_01_mapa")
	await _click(_map().get_marker(4))
	await _click(_level_view().get_play_button())
	var complete := _game.get_screen() as LevelCompleteScreen
	_check(complete != null and complete.get_panels()[0].get_title() == "Sello de Confianza", "entrega el quinto sello")
	_check(complete.get_panels()[1].get_text() == "Los cinco sellos abren la Carta Sellada."
		and complete.get_primary_button().get_title() == "¡Abrir la carta!", "el último sello lleva a la carta")
	_check_reward_layout(complete, "último sello")
	await _screenshot("carta_02_ultimo_sello")
	await _click(complete.get_primary_button())
	var ready_screen := _game.get_screen() as SealsReadyScreen
	_check(ready_screen != null and ready_screen.get_header().get_title() == "¡Los cinco sellos!", "aparece «¡Los cinco sellos!»")
	_check(ready_screen.get_collection().get_earned() == [true, true, true, true, true], "la colección está completa")
	_check_reward_layout(ready_screen, "cinco sellos")
	await _screenshot("carta_03_cinco_sellos")
	await _click(ready_screen.get_secondary_button())
	_check(_notebook().get_letter_panel().get_title() == "¡La carta te espera!" and not _notebook().get_primary_button().disabled
		and _notebook().get_primary_button().get_title() == "Abrir la carta", "el cuaderno completo ofrece abrir la carta")
	_check_reward_layout(_notebook(), "cuaderno completo")
	await _screenshot("carta_04_cuaderno")
	await _click(_notebook().get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.SEALED_LETTER, "el cuaderno lleva a la carta")
	await _click(_header_back())
	await _click(_map().get_letter_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.SEALED_LETTER, "el mapa lleva a la carta")


func _walk_errors_and_help() -> void:
	var screen := _letter()
	_check(screen.get_header().get_title() == "La Carta Sellada" and screen.get_header().get_progress_text() == "0 de 5 sellos",
		"la carta empieza sin sellos puestos")
	_check(screen.get_tokens().map(func(token: SealToken) -> int: return token.seal) == [2, 4, 0, 3, 1],
		"la bandeja trae los cinco sellos en el orden de los datos")
	_check(screen.get_phrases().all(func(phrase: LetterPhrase) -> bool:
		return phrase.get_badge().look == SealBadge.Look.GUIDE and phrase.get_phrase_text().contains(LetterPhrase.BLANK_LINE)),
		"en Fácil cada espacio muestra el contorno de su símbolo")
	_check(screen.get_primary_button().get_title() == "Ver ayuda" and screen.get_primary_button().disabled, "la ayuda empieza desactivada")
	_check_letter_layout("carta Fácil")
	await _screenshot("carta_05_facil")

	await _click(screen.get_phrase(0))
	_check(screen.get_status_text() == "Primero toca uno de tus sellos.", "tocar una frase sin sello explica qué hacer")
	await _wait_shield()
	_double_click(screen.get_token(1))
	await _frames()
	_check(screen.get_letter().get_selected_seal() == 1 and screen.get_token(1).selected, "un doble toque en un sello lo deja elegido")
	_check(screen.get_phrase(3).mark == Mark.READY and screen.get_status_text() == "Ahora toca la frase que se completa con Perdón.",
		"con un sello elegido las frases se marcan")
	await _screenshot("carta_06_sello_elegido")
	await _click(screen.get_phrase(3))
	_check(screen.get_phrase(3).mark == Mark.WRONG and not screen.get_token(1).selected and not screen.get_token(1).placed,
		"un sello equivocado marca la frase y vuelve a la bandeja")
	_check(screen.get_status_text().begins_with("Perdón no encaja") and screen.get_primary_button().disabled, "un error anima a probar otra vez, sin ayuda")
	await _wait(0.5)
	await _screenshot("carta_07_error")
	await _pick(1)
	_check(screen.get_phrase(3).mark == Mark.READY, "el siguiente toque quita la marca de error")
	await _click(screen.get_phrase(4))
	_check(not screen.get_primary_button().disabled, "dos errores activan «Ver ayuda»")
	await _click(screen.get_primary_button())
	_check(screen.get_phrase(1).mark == Mark.HINT and screen.get_token(1).hinted and not screen.get_letter().is_solved(1),
		"la ayuda señala el sello y su frase, sin colocarlo")
	_check(screen.get_status_text() == "Perdón va en la frase señalada. ¡Colócalo tú!", "la ayuda pide colocarlo")
	await _screenshot("carta_08_ayuda")
	await _place(1)
	_check(screen.get_phrase(1).mark == Mark.SOLVED and screen.get_phrase(1).get_phrase_text() == "Dio su vida en la cruz para cubrir nuestros errores con Perdón.",
		"el acierto ilumina la frase completa")
	_check(screen.get_phrase(1).get_badge().look == SealBadge.Look.EARNED and screen.get_token(1).disabled
		and screen.get_header().get_progress_text() == "1 de 5 sellos", "el sello queda en la carta")
	_check(screen.get_primary_button().disabled, "tras el acierto la ayuda se desactiva")


func _walk_leave_and_return() -> void:
	_check(not _saved().is_letter_opened(), "una carta a medias no se guarda")
	await _click(_letter().get_secondary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.NOTEBOOK, "«Cuaderno» abre el cuaderno")
	await _click(_notebook().get_primary_button())
	_check(_letter().get_letter().count_solved() == 0, "al volver la carta empieza de nuevo")
	await _resize_window(WIDE_SIZE)
	_check_letter_layout("carta Fácil en ancho")
	await _screenshot("carta_09_ancho")
	await _resize_window(PORTRAIT_SIZE)


func _walk_open_letter() -> void:
	var screen := _letter()
	var unlocked := [0]
	screen.letter_unlocked.connect(func() -> void: unlocked[0] += 1)
	for seal in 4:
		await _place(seal)
	_check(not _saved().is_letter_opened(), "con cuatro sellos la carta sigue cerrada")
	await _pick(4)
	await _wait_shield()
	_double_click(screen.get_phrase(4))
	await _frames()
	_check(unlocked[0] == 1 and _saved().is_letter_opened(), "el quinto sello abre la carta una sola vez y se guarda al instante")
	_check(_game.get_screen_kind() == GameFlow.Screen.SEALED_LETTER and screen.get_status_text() == "¡La carta se está abriendo!"
		and screen.get_phrases().all(func(phrase: LetterPhrase) -> bool: return phrase.mark == Mark.SOLVED),
		"las cinco frases se ven iluminadas antes del mensaje")
	_check_letter_layout("carta completa")
	await _wait(0.6)
	await _screenshot("carta_10_completa")
	await _wait_letter_opening()
	_check(_game.get_screen_kind() == GameFlow.Screen.LETTER_MESSAGE, "la carta se despliega y muestra el mensaje")
	_check(AudioManager.is_trivia_voice_playing() and not _dialog().is_open(), "el mensaje se escucha solo al abrir la carta por primera vez")
	PromptNarrator.stop()


func _walk_message_and_summary() -> void:
	var message := _message()
	var letter := _expedition().letter
	_check(message.get_message_title() == "Una promesa de amor para ti" and message.get_message_text() == letter.message,
		"muestra el mensaje")
	_check(message.get_seal_count() == 5, "la carta abierta luce los cinco sellos")
	_check_reward_layout(message, "mensaje Fácil")
	_check(message.get_listen_button().size.y >= MIN_TOUCH, "«Escuchar mensaje» es cómodo de tocar")
	await _screenshot("carta_11_mensaje_facil")
	await _click(message.get_listen_button())
	_check(AudioManager.is_trivia_voice_playing() and not _dialog().is_open(),
		"«Escuchar mensaje» reproduce el audio grabado de la carta")
	PromptNarrator.stop()
	if _dialog().is_open():
		await _close_dialog()
	await _click(message.get_primary_button())
	var summary := _game.get_screen() as ExpeditionSummaryScreen
	_check(summary != null and summary.get_stat_texts() == ["5 / 5", "5 / 5", "0 puntos"], "el resumen cuenta zonas, sellos y puntos")
	_check_reward_layout(summary, "resumen")
	await _screenshot("carta_12_resumen")
	await _resize_window(WIDE_SIZE)
	_check_reward_layout(summary, "resumen en ancho")
	await _resize_window(PORTRAIT_SIZE)
	await _click(summary.get_secondary_button())
	_check(_notebook().get_letter_panel().get_title() == "¡Carta abierta!" and _notebook().get_primary_button().get_title() == "Ver mensaje",
		"el cuaderno ofrece volver a ver el mensaje")
	await _reopen_game()
	await _click(_find(&"PlayButton") as Control)
	_check(_map().get_letter_button().get_detail() == "Abierta", "el mapa recuerda la carta abierta tras cerrar el juego")
	await _click(_map().get_letter_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LETTER_MESSAGE, "la carta abierta muestra su mensaje sin repetir los sellos")
	_check(not AudioManager.is_trivia_voice_playing(), "al volver a abrirla ya no se lee sola")
	await _click(_message().get_listen_button())
	_check(AudioManager.is_trivia_voice_playing(), "«Escuchar mensaje» la vuelve a leer")
	await _click(_message().get_primary_button())
	_check(not AudioManager.is_trivia_voice_playing(), "al salir del mensaje la lectura se calla")
	await _click((_game.get_screen() as ExpeditionSummaryScreen).get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "«Volver al inicio» lleva a la portada")


## En Normal: las mismas frases, espacios sin símbolo y salir mientras la carta se abre.
func _walk_senior_letter() -> void:
	await _click(_find(&"OptionsButton") as Control)
	await _click((_find(&"DifficultySelector") as DifficultySelector).get_button(Difficulty.SENIOR))
	_check(not _game.get_progress().is_letter_opened(), "la carta de Normal sigue cerrada aunque la de Fácil esté abierta")
	for level in _expedition().levels:
		_complete_points(_game.get_progress(), level, level.get_point_count())
		_game.get_progress().deliver_seal(level)
	_save()
	_game.show_sealed_letter()
	await _wait_shield()
	var screen := _letter()
	_check(screen.get_phrase(3).get_phrase_text().begins_with("No vino para mandar"), "usa las mismas frases")
	_check(screen.get_phrases().all(func(phrase: LetterPhrase) -> bool: return phrase.get_badge().look == SealBadge.Look.BLANK),
		"en Normal los espacios no muestran el símbolo")
	_check_letter_layout("carta Normal")
	await _screenshot("carta_13_reto")
	await _resize_window(WIDE_SIZE)
	_check_letter_layout("carta Normal en ancho")
	await _resize_window(PORTRAIT_SIZE)
	for seal in 5:
		await _place(seal)
	_check_letter_layout("carta Normal completa")
	await _click(_header_back())
	await _wait_letter_opening()
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "si se sale mientras se abre, el mensaje no aparece encima del mapa")
	_check(_saved(Difficulty.SENIOR).is_letter_opened(), "aun así la carta queda abierta")
	await _click(_map().get_letter_button())
	_check(_message().get_message_text() == _expedition().letter.message, "muestra el mismo mensaje")
	_check_reward_layout(_message(), "mensaje Normal")
	await _screenshot("carta_14_mensaje_reto")
	await _resize_window(WIDE_SIZE)
	_check_reward_layout(_message(), "mensaje Normal en ancho")
	await _resize_window(PORTRAIT_SIZE)


# --- Ayudantes -------------------------------------------------------------------

func _letter() -> SealedLetterScreen:
	return _game.get_screen() as SealedLetterScreen


func _message() -> LetterMessageScreen:
	return _game.get_screen() as LetterMessageScreen


func _pick(seal: int) -> void:
	await _wait_press_guard()
	await _click(_letter().get_token(seal))


func _place(seal: int) -> void:
	await _pick(seal)
	await _wait_press_guard()
	await _click(_letter().get_phrase(seal))


func _wait_press_guard() -> void:
	await _wait(SealedLetterScreen.PRESS_GUARD_MSEC / 1000.0 + 0.02)


func _wait_letter_opening() -> void:
	await _wait(SealedLetterScreen.OPEN_DELAY_SECONDS + LetterMessageScreen.UNFOLD_SECONDS + 0.2)
	await _wait_shield()


## Además de lo común a las recompensas: frases y sellos cómodos de tocar, sin tocarse, y con sus
## textos dentro.
func _check_letter_layout(context: String) -> void:
	var screen := _letter()
	_check_reward_layout(screen, context)
	var controls: Array = screen.get_phrases() + []
	controls.append_array(screen.get_tokens())
	_check(controls.all(func(control: Control) -> bool: return control.size.x >= MIN_TOUCH and control.size.y >= MIN_TOUCH),
		"%s: frases y sellos son cómodos de tocar" % context)
	_check(_none_overlap(controls), "%s: frases y sellos no se tocan" % context)
	var texts_fit := true
	for control: Control in controls:
		for label: Label in control.find_children("*", "Label", true, false):
			texts_fit = texts_fit and control.get_global_rect().encloses(label.get_global_rect()) \
					and label.get_minimum_size().x <= label.size.x + 0.5
	_check(texts_fit, "%s: los textos caben" % context)
