class_name PathEnds
extends Control
## Manantial sobre la loseta de entrada y meta junto a la de salida: un dibujo o, si no lo hay, un
## árbol seco. Cobra vida cuando llega el agua.

const TRUNK := Color("7d5630")
const SOIL := Color("c99a5b")
const GOAL_SIZE := 88.0
## La meta se ve apagada hasta que llega el agua.
const GOAL_DIM := Color(0.72, 0.66, 0.58)

var spring := Vector2.ZERO
var goal := Vector2.ZERO
## Lado de la salida en que va el dibujo: 1 derecha, -1 izquierda.
var goal_side: float = 1.0
var goal_image: Texture2D
## Parte de la meta que ya cobró vida (0 a 1).
var bloom: float = 0.0:
	set(value):
		bloom = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var pool := spring + Vector2(0, -6)
	draw_circle(pool + Vector2(0, 4), 42.0, Color("99744c"), true, -1.0, true)
	draw_circle(pool, 42.0, Color("c5a578"), true, -1.0, true)
	draw_arc(pool, 39.0, PI, TAU, 24, Color("ead2a1"), 4.0, true)
	draw_circle(pool, 32.0, PathTile.WATER, true, -1.0, true)
	draw_arc(pool + Vector2(-5, -2), 20.0, PI * 1.12, PI * 1.65, 16, PathTile.WATER_LIGHT, 4.0, true)
	draw_line(spring, spring + Vector2(0, 44), PathTile.WATER, 30.0, true)
	draw_line(spring + Vector2(-4, 6), spring + Vector2(-4, 44), PathTile.WATER_LIGHT, 3.0, true)
	draw_line(goal + Vector2(0, -44), goal + Vector2(0, -6), PathTile.DRY.lerp(PathTile.WATER, bloom), 26.0)
	draw_circle(goal + Vector2(0, 2), 24.0, SOIL.lerp(PathTile.WATER, bloom))
	var base := goal + Vector2(74.0 * goal_side, 34.0)
	if goal_image != null:
		var side := GOAL_SIZE * (1.0 + 0.1 * bloom)
		draw_texture_rect(goal_image, Rect2(base - Vector2(side / 2.0, side), Vector2.ONE * side), false, GOAL_DIM.lerp(Color.WHITE, bloom))
		return
	draw_line(base, base + Vector2(0, -44), TRUNK, 13.0)
	draw_line(base + Vector2(0, -28), base + Vector2(-24, -56), TRUNK, 7.0)
	draw_line(base + Vector2(0, -34), base + Vector2(24, -62), TRUNK, 7.0)
	if bloom <= 0.0:
		return
	for leaf: Vector2 in [Vector2(-26, -58), Vector2(0, -70), Vector2(26, -60), Vector2(-10, -48), Vector2(14, -46)]:
		draw_circle(base + leaf, 20.0 * bloom, Color("4f9a45"))
	for flower: Vector2 in [Vector2(-24, -62), Vector2(4, -76), Vector2(26, -56), Vector2(-4, -50)]:
		draw_circle(base + flower, 6.0 * bloom, Color("ffd3df"))

