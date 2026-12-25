class_name CatchExerciseView
extends ArcadeExerciseView
## «Atrapa en la canasta»: la canasta sigue la posición horizontal del dedo y atrapa lo que entra
## por su boca. El dedo puede deslizarse por cualquier parte del área, sin tapar la canasta.

const BASKET_SIZE := Vector2(210, 158)
const BASKET_BOTTOM_GAP := 8.0
## Boca de la canasta, en fracciones de su dibujo.
const MOUTH := Rect2(0.10, 0.46, 0.80, 0.16)
const FOLLOW_SPEED := 14.0
## Aciertos seguidos que ganan un destello extra.
const STREAK_SPARKLE := 3

var _target_x: float = 0.0

@onready var _basket: TextureRect = %Basket


func _ready() -> void:
	super()
	_basket.size = BASKET_SIZE
	_field.resized.connect(_place_basket)


func show_exercise(data: TriviaExerciseData) -> void:
	super(data)
	_target_x = _field.size.x / 2.0
	_basket.rotation = 0.0
	_basket.modulate = Color.WHITE
	_place_basket()


func get_intro_message() -> String:
	return "Desliza el dedo para mover la canasta. Atrapa solo lo que encaja."


func get_help_message() -> String:
	return "Lo que brilla en dorado encaja. Atrápalo con la canasta."


func get_mouth_rect() -> Rect2:
	return ImageFitting.to_shown(MOUTH, Rect2(_basket.position, _basket.size))


func advance(delta: float) -> void:
	if _is_running:
		var center := _basket.position.x + _basket.size.x / 2.0
		center = lerpf(center, _target_x, 1.0 - exp(-FOLLOW_SPEED * delta))
		_basket.position.x = center - _basket.size.x / 2.0
	super(delta)


func _counter_text() -> String:
	return "Atrapados: %d de %d"


func _get_start_y(item: ArcadeItem) -> float:
	return -item.size.y


func _on_pointer(at: Vector2, _is_press: bool) -> void:
	var half := _basket.size.x / 2.0
	_target_x = clampf(at.x, half, maxf(_field.size.x - half, half))


func _move_item(item: ArcadeItem, distance: float, _delta: float) -> void:
	item.position.y += distance
	# Solo cuenta el pie del objeto: rozar la canasta de lado no lo atrapa.
	var foot := Rect2(item.position + Vector2(item.size.x * 0.25, item.size.y - 24.0), Vector2(item.size.x * 0.5, 24.0))
	if foot.intersects(get_mouth_rect()):
		_catch(item)
	elif item.position.y > _field.size.y:
		_remove_item(item)


func _catch(item: ArcadeItem) -> void:
	if item.is_good:
		_score_good(item)
		JuiceFx.squash(_basket, 0.14)
		return
	_score_bad(item, "¡Ese no!")
	_remove_item(item)
	TouchFx.shake(_basket)
	_basket.modulate = Color("ff9d80")
	_basket.create_tween().tween_property(_basket, "modulate", Color.WHITE, 0.6)


func _play_good(at: Vector2) -> void:
	super(at)
	AudioManager.play_sfx(&"basket_catch")
	if _streak >= STREAK_SPARKLE:
		JuiceFx.ripple(_field, at, JuiceFx.GOLD, 110.0)
		JuiceFx.burst(_field, at, JuiceFx.GOLD, 14)


func _place_basket() -> void:
	var half := _basket.size.x / 2.0
	_target_x = clampf(_target_x, half, maxf(_field.size.x - half, half))
	_basket.position = Vector2(_target_x - half, _field.size.y - _basket.size.y - BASKET_BOTTOM_GAP)
