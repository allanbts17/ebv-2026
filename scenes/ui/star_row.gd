class_name StarRow
extends Control
## Estrellas de puntuación: ilustraciones vectoriales con silueta igual y estados contrastados.

const TOTAL := 3
const EARNED: Texture2D = preload("res://assets/ui/dynamics/star-earned.svg")
const EMPTY: Texture2D = preload("res://assets/ui/dynamics/star-empty.svg")
const GAP_RATIO := 0.12
const REVEAL_SECONDS := 0.26

var star_size: float = 40.0:
	set(value):
		star_size = value
		update_minimum_size()
		queue_redraw()
var filled: int = 0:
	set(value):
		filled = clampi(value, 0, TOTAL)
		_shown = filled
		queue_redraw()


## Estrellas ganadas ya a la vista; solo difiere de `filled` durante `play_reveal()`.
var _shown: int = 0
var _growing_scale: float = 1.0
var _reveal: Tween


func _init(count: int = 0, size_of_star: float = 40.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	filled = count
	star_size = size_of_star


func _get_minimum_size() -> Vector2:
	return Vector2(star_size * (TOTAL + GAP_RATIO * (TOTAL - 1)), star_size)


## Descubre una por una las estrellas ganadas, con destellos.
func play_reveal(delay: float = 0.25) -> void:
	if JuiceFx.reduce_motion or not is_inside_tree():
		return
	if _reveal != null:
		_reveal.kill()
	_shown = 0
	queue_redraw()
	_reveal = create_tween()
	_reveal.tween_interval(delay)
	for index in filled:
		_reveal.tween_callback(_show_star.bind(index))
		_reveal.tween_method(_set_growing_scale, 1.8, 1.0, REVEAL_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _show_star(index: int) -> void:
	_shown = index + 1
	AudioManager.play_sfx(StringName("star_%d" % _shown), 0.0)
	JuiceFx.burst(self, _star_rect(index).get_center(), JuiceFx.GOLD, 10)


func _set_growing_scale(value: float) -> void:
	_growing_scale = value
	queue_redraw()


func _star_rect(index: int) -> Rect2:
	var origin := (size - _get_minimum_size()) / 2.0
	return Rect2(origin + Vector2(star_size * index * (1.0 + GAP_RATIO), 0.0), Vector2.ONE * star_size)


func _draw() -> void:
	for index in TOTAL:
		var rect := _star_rect(index)
		if index == _shown - 1 and _growing_scale != 1.0:
			draw_texture_rect(EMPTY, rect, false)
			rect = rect.grow(star_size * (_growing_scale - 1.0) / 2.0)
		draw_texture_rect(EARNED if index < _shown else EMPTY, rect, false)

