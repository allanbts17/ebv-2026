class_name TriviaRound
extends VBoxContainer
## Presenta un ejercicio y aplica las reglas comunes del GDD: un acierto muestra la explicación
## y «Continuar»; un error muestra la pista y permite reintentar; tras dos fallos se ofrece
## «Ver ayuda». «Reiniciar» vuelve a empezar la ronda.

signal completed(used_help: bool)

var _data: TriviaExerciseData
var _view: TriviaExerciseView
var _attempts := AttemptTracker.new()
var _used_help: bool = false
var _is_solved: bool = false
var _has_completed: bool = false

@onready var _format_label: Label = %FormatLabel
@onready var _prompt_label: Label = %PromptLabel
@onready var _restart_button: Button = %RestartButton
@onready var _exercise_holder: Container = %ExerciseHolder
@onready var _feedback: TriviaFeedback = %Feedback


func _ready() -> void:
	_restart_button.pressed.connect(restart)
	_feedback.retry_requested.connect(_on_retry_requested)
	_feedback.help_requested.connect(_on_help_requested)
	_feedback.continue_requested.connect(_on_continue_requested)


func start(data: TriviaExerciseData) -> void:
	_data = data
	_format_label.text = data.get_format_name()
	_prompt_label.text = data.prompt
	_replace_view(TriviaViewFactory.create_view(data))
	restart()


func restart() -> void:
	_attempts.reset()
	_used_help = false
	_is_solved = false
	_has_completed = false
	_feedback.hide_feedback()
	_view.show_exercise(_data)
	_view.set_interactive(true)


func _replace_view(new_view: TriviaExerciseView) -> void:
	if _view != null:
		_view.queue_free()
	_view = new_view
	_exercise_holder.add_child(_view)
	_view.answered.connect(_on_answered)


func _on_answered(is_correct: bool) -> void:
	if _is_solved:
		return
	_view.set_interactive(false)
	if is_correct:
		_is_solved = true
		_feedback.show_success(_data.explanation)
	else:
		_attempts.register_failure()
		_feedback.show_error(_data.hint, _attempts.is_help_available(), _view.get_error_detail())


func _on_retry_requested() -> void:
	_feedback.hide_feedback()
	_view.clear_marks()
	_view.set_interactive(true)


func _on_help_requested() -> void:
	_used_help = true
	_feedback.show_help(_view.get_help_message())
	_view.reveal_help()


func _on_continue_requested() -> void:
	if not _is_solved or _has_completed:
		return
	_has_completed = true
	completed.emit(_used_help)
