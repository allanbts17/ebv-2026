class_name PathEnds
extends Control
## Manantial sobre la loseta de entrada y árbol bajo la de salida: seco hasta que llega el agua.

const TRUNK := Color("7d5630")
const SOIL := Color("c99a5b")

var spring := Vector2.ZERO
var tree := Vector2.ZERO
## Parte del árbol que ya reverdeció (0 a 1).
var bloom: float = 0.0:
	set(value):
		bloom = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_circle(spring + Vector2(0, -6), 42.0, Color("a3937c"))
	draw_circle(spring + Vector2(0, -6), 32.0, PathTile.WATER)
	draw_circle(spring + Vector2(-9, -15), 8.0, PathTile.WATER_LIGHT)
	draw_line(spring, spring + Vector2(0, 44), PathTile.WATER, 30.0)
	draw_line(tree + Vector2(0, -44), tree + Vector2(0, -6), PathTile.DRY.lerp(PathTile.WATER, bloom), 26.0)
	draw_circle(tree + Vector2(0, 2), 24.0, SOIL.lerp(PathTile.WATER, bloom))
	var base := tree + Vector2(74, 34)
	draw_line(base, base + Vector2(0, -44), TRUNK, 13.0)
	draw_line(base + Vector2(0, -28), base + Vector2(-24, -56), TRUNK, 7.0)
	draw_line(base + Vector2(0, -34), base + Vector2(24, -62), TRUNK, 7.0)
	if bloom <= 0.0:
		return
	for leaf: Vector2 in [Vector2(-26, -58), Vector2(0, -70), Vector2(26, -60), Vector2(-10, -48), Vector2(14, -46)]:
		draw_circle(base + leaf, 20.0 * bloom, Color("4f9a45"))
	for flower: Vector2 in [Vector2(-24, -62), Vector2(4, -76), Vector2(26, -56), Vector2(-4, -50)]:
		draw_circle(base + flower, 6.0 * bloom, Color("ffd3df"))
