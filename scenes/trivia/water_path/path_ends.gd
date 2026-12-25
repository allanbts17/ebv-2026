class_name PathEnds
extends Control
## Manantial sobre la loseta de entrada y pozo bajo la de salida, sin agua: la dibuja WaterStream. La
## meta que está junto al pozo es PathGoal.

const SOIL := Color("c99a5b")

var spring := Vector2.ZERO
var goal := Vector2.ZERO
## Lado de las losetas, para que los canales tengan el mismo ancho.
var tile_side: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var pool := spring + Vector2(0, -6)
	draw_circle(pool + Vector2(0, 4), 42.0, Color("99744c"), true, -1.0, true)
	draw_circle(pool, 42.0, Color("c5a578"), true, -1.0, true)
	draw_arc(pool, 39.0, PI, TAU, 24, Color("ead2a1"), 4.0, true)
	draw_line(pool, spring + Vector2(0, 34), PathTile.BANK, tile_side * 0.4)
	draw_line(goal + Vector2(0, -40), goal, PathTile.BANK, tile_side * 0.4)
	draw_circle(goal, WaterStream.GOAL_RADIUS + 5.0, PathTile.BANK, true, -1.0, true)
	draw_circle(goal, WaterStream.GOAL_RADIUS, SOIL, true, -1.0, true)
	draw_line(goal + Vector2(0, -40), goal, PathTile.DRY, tile_side * 0.28)
