class_name PathTile
extends Button
## Loseta de «Flujo de agua». Un toque la gira un cuarto de vuelta; el canal se dibuja seco o con
## agua sobre la piedra, que no gira.

const TURN_SECONDS := 0.16
const STONE := Color("ecd2a0")
const STONE_EDGE := Color("b98f55")
const BANK := Color("9b6f3d")
const DRY := Color("cba873")
const WATER := Color("2f9fd0")
const WATER_LIGHT := Color("a9e2f5")
const ROCK := Color("a3937c")

var tile: int
var is_wet: bool = false:
	set(value):
		is_wet = value
		queue_redraw()

var _angle: float = 0.0:
	set(value):
		_angle = value
		queue_redraw()
var _tween: Tween


func _init(tile_kind: int, turns: int) -> void:
	tile = tile_kind
	_angle = turns * PI / 2.0
	focus_mode = Control.FOCUS_NONE
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, StyleBoxEmpty.new())


## Gira un cuarto más. Varios toques seguidos se suman sin saltos.
func turn(total_turns: int) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "_angle", total_turns * PI / 2.0, TURN_SECONDS).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var box := TriviaPalette.make_box(STONE, STONE_EDGE)
	box.set_corner_radius_all(14)
	draw_style_box(box, Rect2(Vector2.ZERO, size).grow(-2.0))
	var center := size / 2.0
	if tile == WaterPathBoard.Tile.ROCK:
		draw_circle(center + Vector2(-10, 8), size.x * 0.24, ROCK.darkened(0.12))
		draw_circle(center + Vector2(12, 2), size.x * 0.22, ROCK)
		draw_circle(center + Vector2(6, -6), size.x * 0.09, ROCK.lightened(0.25))
		return
	draw_set_transform(center, _angle)
	_draw_channel(BANK, size.x * 0.4)
	_draw_channel(WATER if is_wet else DRY, size.x * 0.28)
	if is_wet:
		_draw_channel(WATER_LIGHT, size.x * 0.06)
	draw_set_transform(Vector2.ZERO)


func _draw_channel(color: Color, width: float) -> void:
	var reach := size.x / 2.0 - 2.0
	if tile == WaterPathBoard.Tile.CURVE:
		# Cuarto de círculo entre el lado de arriba y el derecho.
		draw_arc(Vector2(reach, -reach), reach, PI / 2.0, PI, 20, color, width, true)
		return
	draw_line(Vector2(0, -reach), Vector2(0, reach), color, width)
	if tile == WaterPathBoard.Tile.TEE:
		draw_line(Vector2.ZERO, Vector2(reach, 0), color, width)
