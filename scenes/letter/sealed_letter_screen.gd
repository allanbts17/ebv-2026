class_name SealedLetterScreen
extends RewardScreen
## La Carta Sellada (GDD, «Los 5 Sellos de Valor y el Desenlace»): cinco frases sobre Jesús con un
## espacio y, debajo, los sellos ganados. El niño toca un sello y luego la frase que completa. Al
## encajar el último avisa `letter_unlocked` una sola vez, para guardarlo, y tras un instante con
## todas las frases iluminadas, `letter_opened`, para mostrar el mensaje.
## Pie: «Cuaderno» y «Ver ayuda», que se activa tras dos errores.
## Los sellos colocados no se guardan a medias: al volver se empieza de nuevo.

signal letter_unlocked
signal letter_opened

## Un segundo toque del mismo control dentro de este tiempo se ignora: un doble toque no suelta el
## sello que se acaba de elegir.
const PRESS_GUARD_MSEC := 350
## Sellos por fila en la bandeja, para que sus nombres se lean con letra grande.
const TRAY_ROW_TOKENS := 3
## Pausa para ver la carta completa antes de desplegarla.
const OPEN_DELAY_SECONDS := 1.6
## Ola que recorre las frases durante esa pausa.
const WAVE_START_SECONDS := 0.45
const WAVE_STEP_SECONDS := 0.14

var _letter: SealedLetter
var _tray_order: PackedInt32Array
var _seal_names: PackedStringArray = PackedStringArray()
var _phrases: Array[LetterPhrase] = []
var _tokens: Array[SealToken] = []
var _wrong_phrase: int = SealedLetter.NONE
var _help_seal: int = SealedLetter.NONE
var _notice: String = ""
var _status_panel: RewardPanel
var _last_press_target: Object
var _last_press_msec: int = -PRESS_GUARD_MSEC


## `with_guides`: cada espacio muestra el contorno del símbolo de su sello.
func show_letter(expedition: ExpeditionData, with_guides: bool) -> void:
	var data := expedition.letter
	_letter = SealedLetter.new(expedition.get_level_count())
	_tray_order = data.tray_order
	_set_heading("Expedición final", "La Carta Sellada", "Volver al mapa")
	_content.add_theme_constant_override(&"separation", 12)

	var phrase_box := VBoxContainer.new()
	phrase_box.name = "Phrases"
	phrase_box.add_theme_constant_override(&"separation", 8)
	for index in expedition.get_level_count():
		var level := expedition.get_level(index)
		_seal_names.append(level.seal_name)
		var phrase := LetterPhrase.new()
		phrase.setup(data.phrases[index], level, index, with_guides)
		phrase.pressed.connect(_on_phrase_pressed.bind(index))
		phrase_box.add_child(phrase)
		_phrases.append(phrase)
	_content.add_child(phrase_box)

	var tray := VBoxContainer.new()
	tray.name = "Tray"
	tray.add_theme_constant_override(&"separation", 8)
	var row: HBoxContainer
	for seal in _tray_order:
		var token := SealToken.new()
		token.setup(expedition.get_level(seal), seal)
		token.pressed.connect(_on_seal_pressed.bind(seal))
		if _tokens.size() % TRAY_ROW_TOKENS == 0:
			row = HBoxContainer.new()
			row.add_theme_constant_override(&"separation", 8)
			tray.add_child(row)
		row.add_child(token)
		_tokens.append(token)
	_content.add_child(tray)

	_status_panel = _add_panel(RewardPanel.Look.PAPER, "", "")
	_status_panel.name = "Status"
	_status_panel.set_centered(true)
	primary_pressed.connect(_on_help_pressed)
	_refresh()


func get_letter() -> SealedLetter:
	return _letter


## La frase de la zona `index`.
func get_phrase(index: int) -> LetterPhrase:
	return _phrases[index]


func get_phrases() -> Array[LetterPhrase]:
	return _phrases


## El sello de la zona `seal` en la bandeja.
func get_token(seal: int) -> SealToken:
	return _tokens[_tray_order.find(seal)]


func get_tokens() -> Array[SealToken]:
	return _tokens


func get_status_text() -> String:
	return _status_panel.get_text()


func _on_seal_pressed(seal: int) -> void:
	if _is_repeated_press(get_token(seal)) or not _letter.select_seal(seal):
		return
	_clear_marks()
	_refresh()


func _on_phrase_pressed(index: int) -> void:
	if _letter.is_open() or _is_repeated_press(_phrases[index]):
		return
	var seal := _letter.get_selected_seal()
	var outcome := _letter.touch_phrase(index)
	_clear_marks()
	match outcome:
		SealedLetter.Outcome.IGNORED:
			_notice = "Primero toca uno de tus sellos."
		SealedLetter.Outcome.WRONG:
			_wrong_phrase = index
			_notice = "%s no encaja en esta frase. ¡Prueba otra vez!" % _seal_names[seal]
			if _letter.is_help_available():
				_notice += " También puedes ver la ayuda."
			get_token(seal).play_return()
			AudioManager.play_sfx(&"answer_wrong")
			JuiceFx.shake(_phrases[index], 0.012)
		SealedLetter.Outcome.CORRECT:
			_notice = "¡Muy bien! Sigue con otro sello."
			_phrases[index].play_solved()
	_refresh()
	if _letter.is_open():
		letter_unlocked.emit()
		_play_wave()
		# El tween muere con la pantalla: si el niño vuelve al mapa antes, no se abre nada encima.
		create_tween().tween_callback(letter_opened.emit).set_delay(OPEN_DELAY_SECONDS)


func _play_wave() -> void:
	var wave := create_tween()
	wave.tween_interval(WAVE_START_SECONDS)
	wave.tween_callback(AudioManager.play_sfx.bind(&"letter_unlock"))
	for phrase in _phrases:
		wave.tween_callback(phrase.play_glow)
		wave.tween_interval(WAVE_STEP_SECONDS)


## Señala un sello y su frase; el niño los coloca.
func _on_help_pressed() -> void:
	if not _letter.is_help_available():
		return
	_clear_marks()
	_help_seal = _letter.get_help_seal()
	_notice = "%s va en la frase señalada. ¡Colócalo tú!" % _seal_names[_help_seal]
	_refresh()


func _clear_marks() -> void:
	_wrong_phrase = SealedLetter.NONE
	_help_seal = SealedLetter.NONE
	_notice = ""


func _is_repeated_press(target: Object) -> bool:
	var now := Time.get_ticks_msec()
	var is_repeated := target == _last_press_target and now - _last_press_msec < PRESS_GUARD_MSEC
	_last_press_target = target
	_last_press_msec = now
	return is_repeated


func _refresh() -> void:
	var solved := _letter.count_solved()
	_header.set_progress("%d de %d sellos" % [solved, _phrases.size()], solved, _phrases.size())
	var selected := _letter.get_selected_seal()
	for phrase in _phrases:
		phrase.show_mark(_mark_for(phrase.phrase_index))
	for token in _tokens:
		token.show_state(token.seal == selected, token.seal == _help_seal, _letter.is_solved(token.seal))
	_status_panel.set_texts("", _status_text(selected))
	_status_panel.set_look(RewardPanel.Look.GREEN if _letter.is_open() else RewardPanel.Look.PAPER)
	_set_actions("Cuaderno", "Ver ayuda", _letter.is_help_available())


func _mark_for(index: int) -> LetterPhrase.Mark:
	if _letter.is_solved(index):
		return LetterPhrase.Mark.SOLVED
	if index == _wrong_phrase:
		return LetterPhrase.Mark.WRONG
	if index == _help_seal:
		return LetterPhrase.Mark.HINT
	if _letter.get_selected_seal() != SealedLetter.NONE:
		return LetterPhrase.Mark.READY
	return LetterPhrase.Mark.NONE


func _status_text(selected: int) -> String:
	if _letter.is_open():
		return "¡La carta se está abriendo!"
	if not _notice.is_empty():
		return _notice
	if selected != SealedLetter.NONE:
		return "Ahora toca la frase que se completa con %s." % _seal_names[selected]
	return "Toca un sello y después la frase que completa."
