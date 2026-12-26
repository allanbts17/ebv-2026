class_name LanternSearchExerciseView
extends SceneSearchExerciseView
## «Busca en la oscuridad»: arrastrar mueve la luz; mantener un objetivo alumbrado un momento, o tocarlo
## cuando ya se ve, lo descubre. Un toque en la oscuridad solo lleva la lámpara hasta allí: cuenta
## como error únicamente tocar algo ya iluminado que no es un objetivo.

const DWELL_SECONDS := 0.6
const TAP_MAX_MOVE := 18.0
const FADE_SECONDS := 0.7
const CLUE_GLOW := 0.5

## Centro de la luz en fracciones de la imagen, para que siga a la ilustración si cambia de tamaño.
var _light := Vector2(0.5, 0.5)
var _is_pressing: bool = false
var _press_point := Vector2.ZERO
var _has_moved: bool = false
var _was_press_lit: bool = false
var _dwell: float = 0.0
var _dwell_target: int = SceneSearchProgress.NONE
var _fade: Tween

@onready var _darkness: ColorRect = %Darkness
@onready var _ring: LanternRing = %Ring


func show_exercise(data: TriviaExerciseData) -> void:
	_light = Vector2(0.5, 0.5)
	_is_pressing = false
	_dwell = 0.0
	_dwell_target = SceneSearchProgress.NONE
	if _fade != null:
		_fade.kill()
	_darkness.modulate.a = 1.0
	_set_opening(0.0)
	(_darkness.material as ShaderMaterial).set_shader_parameter("breath", 0.0 if JuiceFx.reduce_motion else 0.02)
	_ring.modulate.a = 1.0
	super(data)
	for target in _targets:
		# La luz recibe todos los toques, también los que caen sobre un objetivo.
		target.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_update_light()


func get_help_message() -> String:
	return "Lleva la luz hasta el óvalo azul para descubrir lo que hay."


func get_intro_message() -> String:
	return "Arrastra la luz por la escena. Mantenla sobre lo que buscas."


func is_lit(point: Vector2) -> bool:
	return point.distance_to(_light_point()) <= _light_radius() * 0.9


func _process(delta: float) -> void:
	if not _is_pressing or not _is_interactive:
		return
	var lit := _lit_target()
	if lit != _dwell_target:
		_dwell_target = lit
		_dwell = 0.0
	if lit == SceneSearchProgress.NONE:
		_ring.show_ring(_light_point() - _ring.position, _light_radius(), 0.0)
		return
	_dwell += delta
	_ring.show_ring(_light_point() - _ring.position, _light_radius(), clampf(_dwell / DWELL_SECONDS, 0.0, 1.0))
	if _dwell >= DWELL_SECONDS:
		_discover(lit)


func _on_image_gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			_start_press(button.position)
		elif _is_pressing:
			_end_press(button.position)
	elif event is InputEventMouseMotion and _is_pressing:
		var at := (event as InputEventMouseMotion).position
		_has_moved = _has_moved or at.distance_to(_press_point) > TAP_MAX_MOVE
		if _has_moved:
			_move_light(at)


func _start_press(at: Vector2) -> void:
	if not _is_interactive or not get_shown_image_rect().has_point(at):
		return
	_is_pressing = true
	_has_moved = false
	_press_point = at
	_was_press_lit = is_lit(at)
	_dwell = 0.0
	if _miss_fraction != null:
		clear_marks()
		interacted.emit()
	_move_light(at)


func _end_press(at: Vector2) -> void:
	_is_pressing = false
	_dwell = 0.0
	_update_light()
	if _has_moved or not _is_interactive:
		return
	var target := _target_at(at)
	if target != SceneSearchProgress.NONE:
		if (_was_press_lit or target == _hinted_target) and not _progress.is_found(target):
			_discover(target)
	elif _was_press_lit:
		_miss_fraction = ImageFitting.point_to_fraction(at, get_shown_image_rect())
		_finish_attempt(false)


func _discover(target_index: int) -> void:
	_dwell = 0.0
	_dwell_target = SceneSearchProgress.NONE
	JuiceFx.ripple(_target_layer, _target_area(target_index).get_center(), JuiceFx.GOLD, 80.0, 0.5)
	_on_target_pressed(_targets[target_index])
	_update_light()
	if _progress.is_complete():
		_is_pressing = false
		_fade = create_tween().set_parallel()
		_fade.tween_method(_set_opening, 0.0, 1.0, FADE_SECONDS)
		_fade.tween_property(_darkness, "modulate:a", 0.0, FADE_SECONDS)
		_fade.tween_property(_ring, "modulate:a", 0.0, FADE_SECONDS)


## La luz crece hasta alumbrar toda la escena.
func _set_opening(value: float) -> void:
	(_darkness.material as ShaderMaterial).set_shader_parameter("opening", value)


func _move_light(at: Vector2) -> void:
	_light = ImageFitting.point_to_fraction(at, get_shown_image_rect()).clamp(Vector2.ZERO, Vector2.ONE)
	_update_light()


func _light_point() -> Vector2:
	return ImageFitting.fraction_to_point(_light, get_shown_image_rect())


func _light_radius() -> float:
	return (_data as LanternSearchExerciseData).light_radius * get_shown_image_rect().size.x


func _target_area(target_index: int) -> Rect2:
	return ImageFitting.to_shown(_data.target_areas[target_index], get_shown_image_rect())


## Objetivo sin encontrar que está en el centro de la luz.
func _lit_target() -> int:
	var point := _light_point()
	var nearest := SceneSearchProgress.NONE
	var nearest_distance := INF
	for index in _targets.size():
		if _progress.is_found(index):
			continue
		var area := _target_area(index)
		var distance := point.distance_to(area.get_center())
		if (area.has_point(point) or distance <= _light_radius() * 0.5) and distance < nearest_distance:
			nearest = index
			nearest_distance = distance
	return nearest


func _target_at(point: Vector2) -> int:
	var areas: Array[Rect2] = []
	for index in _targets.size():
		areas.append(_target_area(index))
	for index in _targets.size():
		if ImageFitting.grow_to_min(areas[index], MIN_TOUCH_SIZE).has_point(point) \
				and ImageFitting.owns_search_point(point, areas[index], areas):
			return index
	return SceneSearchProgress.NONE


func _layout() -> void:
	super()
	if _data != null:
		_update_light()


func _update_light() -> void:
	var shown := get_shown_image_rect()
	_darkness.position = shown.position
	_darkness.size = shown.size
	_ring.position = shown.position
	_ring.size = shown.size
	_ring.show_ring(_light_point() - _ring.position, _light_radius(), 0.0)
	var night := _darkness.material as ShaderMaterial
	night.set_shader_parameter("rect_size", shown.size)
	night.set_shader_parameter("light_center", _light_point() - shown.position)
	night.set_shader_parameter("light_radius", _light_radius())
	night.set_shader_parameter("opacity", (_data as LanternSearchExerciseData).darkness_opacity)
	var next := _progress.first_unfound() if _progress != null else SceneSearchProgress.NONE
	var glows := with_clues and next != SceneSearchProgress.NONE
	night.set_shader_parameter("glow_strength", CLUE_GLOW if glows else 0.0)
	if glows:
		night.set_shader_parameter("glow_center", _target_area(next).get_center() - shown.position)
		night.set_shader_parameter("glow_radius", _light_radius() * 0.8)
