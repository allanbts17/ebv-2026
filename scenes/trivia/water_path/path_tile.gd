class_name PathTile
extends Button
## Loseta de «Flujo de agua». Un toque la gira un cuarto de vuelta; el canal se dibuja seco o con
## agua sobre la piedra, que no gira.

const TURN_SECONDS := 0.16
const STONE := Color("ebd09b")
const STONE_LIGHT := Color("f9e6bc")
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
	var inset := maxf(5.0, size.x * 0.09)
	draw_line(Vector2(inset, 6), Vector2(size.x - inset, 6), STONE_LIGHT, 3.0, true)
	draw_line(Vector2(inset, size.y - 6), Vector2(size.x - inset, size.y - 6), STONE_EDGE.darkened(0.08), 2.0, true)
	var center := size / 2.0
	if tile == WaterPathBoard.Tile.ROCK:
		var s := size.x
		var rock := PackedVector2Array([center + Vector2(-0.30, 0.15) * s, center + Vector2(-0.22, -0.12) * s, center + Vector2(-0.02, -0.25) * s, center + Vector2(0.25, -0.17) * s, center + Vector2(0.32, 0.13) * s, center + Vector2(0.15, 0.25) * s, center + Vector2(-0.20, 0.24) * s])
		draw_colored_polygon(rock, ROCK)
		draw_colored_polygon(PackedVector2Array([rock[1], rock[2], rock[3], center + Vector2(0.08, -0.02) * s]), ROCK.lightened(0.30))
		draw_colored_polygon(PackedVector2Array([rock[3], rock[4], rock[5], center + Vector2(0.08, -0.02) * s]), ROCK.darkened(0.16))
		rock.append(rock[0])
		draw_polyline(rock, ROCK.darkened(0.35), 2.0, true)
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

