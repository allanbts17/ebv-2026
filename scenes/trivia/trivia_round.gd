class_name TriviaRound
extends VBoxContainer
## Presenta un reto con la plantilla aprobada: cabecera (volver, zona y desafío, formato,
## avance y reiniciar), consigna con audio opcional, reto, panel de respuesta y pie con
## «Ver ayuda» y la acción principal. Aplica las reglas comunes del GDD:
## - Un error muestra la pista y el niño sigue jugando, sin botón de reintento.
## - Tras dos errores se habilita «Ver ayuda», que resuelve el siguiente paso.
## - Los formatos de varios toques se comprueban con «Listo»; tras el acierto, la misma acción
##   pasa a «Continuar» y avisa `completed` una sola vez. Algunos formatos avanzan solos.
## - «Reiniciar» vuelve a empezar el reto.

signal completed(used_help: bool)
signal back_requested
signal audio_settings_requested
## Cada error y cada «Ver ayuda», para el puntaje. «Reiniciar» no los deshace.
signal mistake_made
signal help_used

## Tras cambiar la acción principal (o tras un error), los toques se ignoran este tiempo: así el
## segundo toque de un doble toque no pulsa un botón que acaba de cambiar ni cuenta dos errores.
const INPUT_GUARD_SECONDS := 0.35
## En los formatos que avanzan solos, cuánto se ve la explicación.
const AUTO_FINISH_SECONDS := 1.6
## Una consigna larga usa letra más pequeña para dejar sitio al reto: desde cuántos
## caracteres y con qué tamaño, de más larga a más corta.
const LONG_PROMPT_SIZES: Array[Vector2i] = [Vector2i(100, 28), Vector2i(55, 32)]
## La voz tarda un poco en empezar, y si se quedara colgada no debe detener el reloj para siempre.
const NARRATION_START_MSEC := 1000
const NARRATION_MAX_MSEC := 20000
const BACK_ICON: Texture2D = preload("res://assets/ui/icons/back.svg")
const PAUSE_ICON: Texture2D = preload("res://assets/theme/icons/pause.svg")
const RESET_ICON: Texture2D = preload("res://assets/theme/icons/reset.svg")

## Si está activo, lee la consigna automáticamente al empezar el reto.
var auto_narrate: bool = false
## «Modo con pistas» de los formatos que lo ofrecen. Asignar antes de `start()`.
var with_clues: bool = false
## Muestra la pista escrita (`hint`) tras un error. Sin ella queda qué revisar o un mensaje de ánimo.
var shows_hint: bool = true

var _data: TriviaExerciseData
var _view: TriviaExerciseView
var _attempts := AttemptTracker.new()
var _used_help: bool = false
var _is_solved: bool = false
var _has_completed: bool = false
var _actions_changed_msec: int = -100000
## Lectura automática de la consigna en curso.
var _is_narrating: bool = false
var _narration_msec: int = 0
## Terminó la lectura automática o el niño ya empezó a jugar. «Reiniciar» no lo deshace.
var _has_started: bool = false
## Invalida las esperas pendientes al reiniciar.
var _generation: int = 0
var _finish_tween: Tween
var _caption: String = ""
var _exercise_index: int = 0
var _exercise_total: int = 1
var _sound_enabled: bool = true
var _shows_audio_action: bool = false

@onready var _header: ScreenHeader = %Header
@onready var _prompt_label: Label = %PromptLabel
@onready var _audio_button: Button = %AudioButton
@onready var _exercise_holder: Container = %ExerciseHolder
@onready var _feedback: TriviaFeedback = %Feedback
@onready var _help_button: Button = %HelpButton
@onready var _primary_button: Button = %PrimaryButton


func _ready() -> void:
	_header.set_left_action(BACK_ICON, "Volver")
	_header.set_right_action(RESET_ICON, "Reiniciar reto")
	_header.left_pressed.connect(back_requested.emit)
	_header.right_pressed.connect(restart)
	_header.right_extra_pressed.connect(audio_settings_requested.emit)
	if _shows_audio_action:
		ScreenSound.show_on_header_extra(_header, _sound_enabled)
	_help_button.pressed.connect(_on_help_pressed)
	_primary_button.pressed.connect(_on_primary_pressed)
	_audio_button.pressed.connect(_on_audio_pressed)
	for button: Button in [_help_button, _primary_button]:
		JuiceFx.attach_button_feel(button)
	refresh_voice()


## `caption` ubica el reto («Zona 1 · Desafío 1»); `exercise_index` empieza en 0.
## Llamar antes de `start()`.
func set_context(caption: String, exercise_index: int, exercise_total: int) -> void:
	_caption = caption
	_exercise_index = exercise_index
	_exercise_total = maxi(exercise_total, 1)


## El botón de la cabecera abre la pausa en lugar de salir (sigue avisando `back_requested`).
func show_pause_action() -> void:
	_header.set_left_action(PAUSE_ICON, "Pausa")


## Muestra el botón de ajustes de audio en la esquina superior derecha de la cabecera.
func set_sound_enabled(is_enabled: bool) -> void:
	_sound_enabled = is_enabled
	_shows_audio_action = true
	if is_node_ready():
		ScreenSound.show_on_header_extra(_header, is_enabled)


func get_header() -> ScreenHeader:
	return _header


func show_clock(clock: SandClock) -> void:
	_header.add_status(clock)


## Con la lectura en voz alta desactivada no se ofrece escuchar la consigna.
func refresh_voice() -> void:
	_audio_button.visible = _view != null and PromptNarrator.is_enabled


func start(data: TriviaExerciseData) -> void:
	_data = data
	_header.set_texts(_caption, data.get_format_name() if data != null else "Reto")
	var number := _exercise_index + 1
	_header.set_progress("Reto %d de %d" % [number, _exercise_total], number, _exercise_total)
	var view := TriviaViewFactory.create_view(data)
	_replace_view(view)
	if view == null:
		PromptNarrator.stop()
		_generation += 1
		_is_solved = false
		_has_completed = false
		_show_prompt("Este reto no está disponible.")
		_feedback.show_neutral("Vuelve al desafío o avisa a un adulto. Tu avance se conserva.")
		_audio_button.hide()
		_primary_button.disabled = true
		_help_button.disabled = true
		push_warning("Reto inválido o sin vista registrada.")
		return
	refresh_voice()
	_show_prompt(data.prompt)
	restart()
	JuiceFx.fade_in(_exercise_holder)
	if auto_narrate:
		_is_narrating = PromptNarrator.speak(_prompt_label.text, _prompt_clip_id())
		_narration_msec = Time.get_ticks_msec()


## El primer toque sobre el reto cuenta como empezar a jugar, aunque el formato no avise
## `interacted` en ese momento. Se mira aquí porque cada vista consume sus propios toques.
func _input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if _has_started or _view == null or button == null or not button.pressed \
			or button.button_index != MOUSE_BUTTON_LEFT or TapShield.is_any_blocking(get_tree()):
		return
	var local := _exercise_holder.make_input_local(button) as InputEventMouseButton
	if Rect2(Vector2.ZERO, _exercise_holder.size).has_point(local.position):
		_has_started = true


func restart() -> void:
	if _view == null:
		return
	_stop_auto_finish()
	_generation += 1
	_attempts.reset()
	_used_help = false
	_is_solved = false
	_has_completed = false
	_view.with_clues = with_clues
	_view.show_exercise(_data)
	_view.set_interactive(true)
	_feedback.show_intro(_view.get_intro_message())
	_refresh_actions()


## La respuesta sigue acertada; permite volver a intentar «Continuar» si no se guardó.
func allow_completion_retry() -> void:
	if _is_solved:
		_has_completed = false
		_refresh_actions()


func get_title() -> String:
	return _header.get_title()


func is_solved() -> bool:
	return _is_solved


func is_playable() -> bool:
	return _view != null


## El tiempo ya puede correr: el niño tocó el reto o terminó la lectura automática, lo que ocurra
## primero. Sin lectura en voz alta, solo cuenta el toque.
func has_started() -> bool:
	is_narrating()
	return _has_started


## Se está leyendo la consigna al empezar. Escucharla otra vez con el botón no cuenta.
func is_narrating() -> bool:
	if _is_narrating:
		var msec := Time.get_ticks_msec() - _narration_msec
		_is_narrating = msec < NARRATION_START_MSEC or (msec < NARRATION_MAX_MSEC and PromptNarrator.is_speaking())
		if not _is_narrating and PromptNarrator.is_enabled:
			_has_started = true
	return _is_narrating


## Falso durante el instante que sigue a un cambio de la acción principal o a un error.
func is_accepting_input() -> bool:
	return Time.get_ticks_msec() - _actions_changed_msec >= int(INPUT_GUARD_SECONDS * 1000.0)


func _show_prompt(prompt: String) -> void:
	_prompt_label.text = prompt
	_prompt_label.remove_theme_font_size_override("font_size")
	for step in LONG_PROMPT_SIZES:
		if prompt.length() >= step.x:
			_prompt_label.add_theme_font_size_override("font_size", step.y)
			return


func _replace_view(new_view: TriviaExerciseView) -> void:
	if _view != null:
		_exercise_holder.remove_child(_view)
		_view.queue_free()
	_view = new_view
	if _view == null:
		return
	_exercise_holder.add_child(_view)
	_view.answered.connect(_on_answered)
	_view.interacted.connect(_on_interacted)


func _on_answered(is_correct: bool) -> void:
	if _is_solved:
		return
	_has_started = true
	_mark_input_guard()
	if is_correct:
		_is_solved = true
		_view.set_interactive(false)
		_feedback.show_success(_data.explanation)
		_celebrate()
		if _view.finishes_by_itself():
			# Ligado a la ronda: la pausa también lo detiene.
			_finish_tween = create_tween()
			_finish_tween.tween_interval(AUTO_FINISH_SECONDS)
			_finish_tween.tween_callback(_finish)
	else:
		_attempts.register_failure()
		mistake_made.emit()
		_feedback.show_error(_data.hint if shows_hint else "", _view.get_error_detail())
		AudioManager.play_sfx(&"answer_wrong")
		JuiceFx.shake(_feedback, 0.012)
		_resume_after_guard()
	_refresh_actions()


## Tras un error la vista sigue activa, pero no en el mismo instante: un doble toque sobre la
## misma tarjeta no cuenta como dos errores.
func _resume_after_guard() -> void:
	_view.set_interactive(false)
	var generation := _generation
	# El mismo reloj que `is_accepting_input()`: un temporizador se retrasa si el equipo va lento.
	while is_inside_tree() and generation == _generation and not is_accepting_input():
		await get_tree().process_frame
	if generation == _generation and not _is_solved and is_instance_valid(_view):
		_view.set_interactive(true)
		_refresh_actions()


func _on_interacted() -> void:
	_has_started = true
	if _feedback.state == TriviaFeedback.State.WRONG:
		_feedback.show_neutral(_view.get_intro_message())
	_refresh_actions()


func _on_help_pressed() -> void:
	if _view == null or _is_solved or not _is_help_available() or not is_accepting_input():
		return
	_has_started = true
	_used_help = true
	AudioManager.play_sfx(&"help_used")
	help_used.emit()
	_feedback.show_help(_view.get_help_message())
	_view.reveal_help()
	_refresh_actions()


func _on_primary_pressed() -> void:
	if _view == null or not is_accepting_input() or _has_completed:
		return
	if _is_solved:
		_finish()
	elif _view.needs_confirmation() and _view.is_ready_to_confirm():
		_view.confirm()


func _finish() -> void:
	_stop_auto_finish()
	if _has_completed:
		return
	_has_completed = true
	_refresh_actions()
	completed.emit(_used_help)


func _stop_auto_finish() -> void:
	if _finish_tween != null:
		_finish_tween.kill()
		_finish_tween = null


func _on_audio_pressed() -> void:
	if _view == null:
		return
	PromptNarrator.speak(_prompt_label.text, _prompt_clip_id())


func _prompt_clip_id() -> String:
	if _data == null or _data.resource_path.is_empty():
		return ""
	return _data.resource_path.get_file().get_basename()


func _mark_input_guard() -> void:
	_actions_changed_msec = Time.get_ticks_msec()


func _refresh_actions() -> void:
	var is_confirming := not _is_solved and _view.needs_confirmation()
	_primary_button.text = "Listo" if is_confirming else "Continuar"
	var can_press := _is_solved or (is_confirming and _view.is_ready_to_confirm())
	_primary_button.disabled = _has_completed or not can_press
	_set_help_enabled(not _is_solved and _is_help_available())


## La ayuda late desde que se habilita hasta que se usa.
func _set_help_enabled(is_enabled: bool) -> void:
	var was_enabled := not _help_button.disabled
	_help_button.disabled = not is_enabled
	if is_enabled and not was_enabled and not _used_help:
		AudioManager.play_sfx(&"help_ready")
		JuiceFx.pulse(_help_button)
	elif was_enabled and (not is_enabled or _used_help):
		JuiceFx.stop_pulse(_help_button)


func _celebrate() -> void:
	AudioManager.play_sfx(&"answer_correct")
	JuiceFx.burst_over(_feedback, JuiceFx.GOLD, 18)
	if not _view.finishes_by_itself():
		JuiceFx.bounce(_primary_button, 0.08)


func _is_help_available() -> bool:
	return _attempts.is_help_available() or _view.offers_help()
