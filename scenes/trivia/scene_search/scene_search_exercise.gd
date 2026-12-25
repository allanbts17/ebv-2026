class_name SceneSearchExerciseView
extends TriviaExerciseView
## «Encuentra en la escena» (GDD §1): el niño toca objetivos dentro de una ilustración. Cada
## objetivo encontrado queda rodeado por un óvalo y el contador avanza; tocarlo de nuevo conserva el progreso.
## Tocar otra parte de la imagen es un error: se marca el lugar y se muestra la pista; la marca
## se quita al siguiente toque y lo encontrado se conserva. Se resuelve al encontrar todos.
## «Encuentra las diferencias» la extiende (SpotDifferenceExerciseView).

const TARGET_SCENE: PackedScene = preload("res://scenes/trivia/scene_search/scene_target.tscn")
## Lado mínimo de una zona táctil, aunque el objetivo se vea pequeño.
const MIN_TOUCH_SIZE := Vector2(96.0, 96.0)
const MISS_MARK_SIZE := Vector2(56.0, 56.0)

var _data: SceneSearchExerciseData
var _progress: SceneSearchProgress
var _targets: Array[SceneTarget] = []
var _miss_mark: SceneTarget
## Lugar del último toque equivocado, en fracciones de la imagen; null si no hay.
var _miss_fraction: Variant = null
var _hinted_target: int = SceneSearchProgress.NONE
var _is_interactive: bool = false

@onready var _progress_label: Label = %ProgressLabel
@onready var _found_slots: FoundSlots = %FoundSlots
@onready var _stage: Control = %Stage
@onready var _scene_image: TextureRect = %SceneImage
@onready var _target_layer: Control = %Targets


func _ready() -> void:
	_stage.resized.connect(_layout)
	_scene_image.gui_input.connect(_on_image_gui_input)
	_miss_mark = _create_marker(SceneSearchProgress.NONE, "")
	_miss_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_miss_mark.set_state(SceneTarget.State.MISSED)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as SceneSearchExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	_remove_targets()
	_progress = SceneSearchProgress.new(_data.get_target_count())
	_miss_fraction = null
	_hinted_target = SceneSearchProgress.NONE
	_scene_image.texture = _data.scene_image
	for target_index in _data.get_target_count():
		var target := _create_marker(target_index, _data.target_names[target_index])
		target.pressed.connect(_on_target_pressed.bind(target))
		_targets.append(target)
	_refresh()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_refresh()


## Quita la marca del toque equivocado. Los objetivos encontrados se conservan.
func clear_marks() -> void:
	_miss_fraction = null
	_refresh()


## Resuelve el siguiente paso: marca el próximo objetivo para que el niño lo toque.
func reveal_help() -> void:
	clear_marks()
	_hinted_target = _progress.first_unfound()
	set_interactive(true)


func get_help_message() -> String:
	return "El óvalo azul rodea un objetivo. Tócalo para encontrarlo."


func get_intro_message() -> String:
	return "Toca cada objetivo en la ilustración."


## Rectángulo de la ilustración tal como se ve, en coordenadas del escenario.
func get_shown_image_rect() -> Rect2:
	if _scene_image.texture == null:
		return Rect2()
	return ImageFitting.fit(_scene_image.texture.get_size(), Rect2(Vector2.ZERO, _stage.size))


# --- Interacción ---------------------------------------------------------------

func _on_target_pressed(target: SceneTarget) -> void:
	if not _is_interactive or _progress.is_found(target.target_index):
		return
	_miss_fraction = null
	_progress.mark_found(target.target_index)
	_play_found(target)
	if target.target_index == _hinted_target:
		_hinted_target = SceneSearchProgress.NONE
	if _progress.is_complete():
		_finish_attempt(true)
	else:
		_refresh()
		interacted.emit()


## Los toques que llegan a la imagen no cayeron en ningún objetivo.
func _on_image_gui_input(event: InputEvent) -> void:
	var press := event as InputEventMouseButton
	if press == null or not press.pressed or press.button_index != MOUSE_BUTTON_LEFT:
		return
	var shown := get_shown_image_rect()
	if not _is_interactive or not shown.has_point(press.position):
		return
	_miss_fraction = ImageFitting.point_to_fraction(press.position, shown)
	JuiceFx.ripple(_target_layer, press.position, Color(1, 1, 1, 0.45), 48.0)
	_finish_attempt(false)


func _play_found(target: SceneTarget) -> void:
	AudioManager.play_sfx(&"discovery_found")
	JuiceFx.burst(_target_layer, target.position + target.get_oval_rect().get_center())


func _finish_attempt(is_correct: bool) -> void:
	_is_interactive = false
	_refresh()
	answered.emit(is_correct)


# --- Construcción y representación ---------------------------------------------

func _create_marker(target_index: int, target_name: String) -> SceneTarget:
	var marker := TARGET_SCENE.instantiate() as SceneTarget
	_target_layer.add_child(marker)
	marker.setup(target_index, target_name)
	return marker


func _remove_targets() -> void:
	for target in _targets:
		_target_layer.remove_child(target)
		target.queue_free()
	_targets.clear()


func _refresh() -> void:
	_progress_label.text = _progress_text()
	_found_slots.total = _progress.total()
	_found_slots.found = _progress.found_count()
	for target in _targets:
		target.set_state(_target_state(target.target_index))
		target.disabled = not _is_interactive or _progress.is_found(target.target_index)
	_miss_mark.visible = _miss_fraction != null
	_layout()


## Texto del contador. «Encuentra las diferencias» lo reemplaza.
func _progress_text() -> String:
	return "%d de %d encontrados" % [_progress.found_count(), _progress.total()]


func _target_state(target_index: int) -> SceneTarget.State:
	if _progress.is_found(target_index):
		return SceneTarget.State.FOUND
	if target_index == _hinted_target:
		return SceneTarget.State.HINTED
	return SceneTarget.State.HIDDEN


## Ubica las zonas sobre la parte visible de la imagen; se repite cuando cambia el tamaño.
func _layout() -> void:
	if _data == null:
		return
	var shown := get_shown_image_rect()
	var areas: Array[Rect2] = []
	for area in _data.target_areas:
		areas.append(ImageFitting.to_shown(area, shown))
	for target in _targets:
		var area := areas[target.target_index]
		_place(target, ImageFitting.grow_to_min(area, MIN_TOUCH_SIZE))
		target.set_touch_areas(area, areas)
	if _miss_fraction != null:
		var center := ImageFitting.fraction_to_point(_miss_fraction, shown)
		var miss_area := Rect2(center - MISS_MARK_SIZE / 2.0, MISS_MARK_SIZE)
		_place(_miss_mark, miss_area)
		_miss_mark.set_touch_areas(miss_area, [])
	_target_layer.move_child(_miss_mark, -1)


func _place(marker: Control, rect: Rect2) -> void:
	marker.position = rect.position
	marker.size = rect.size
