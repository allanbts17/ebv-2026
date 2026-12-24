@tool
class_name ArcadeField
extends Control
## Fondo del área de juego de las pruebas de acción: cielo sobre dunas o agua. Los objetos se
## añaden como hijos y no se ven fuera de él.

enum Scenery { DUNES, WATER }

@export var scenery: Scenery = Scenery.DUNES:
	set(value):
		scenery = value
		queue_redraw()


func _init() -> void:
	clip_contents = true


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if scenery == Scenery.WATER:
		_draw_gradient(Color("bfe9f5"), Color("5bb4d4"))
		_draw_wave(0.86, 0.02, 1.0, Color("e3c68e"))
		return
	_draw_gradient(Color("cdebf3"), Color("fdeecb"))
	draw_circle(Vector2(size.x * 0.82, size.y * 0.16), 44.0, Color("ffe08a"))
	_draw_wave(0.68, 0.05, 0.4, Color("f0d29a"))
	_draw_wave(0.8, 0.035, 2.4, Color("e2b978"))


func _draw_gradient(top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
			PackedColorArray([top, top, bottom, bottom]))


func _draw_wave(height: float, swing: float, phase: float, color: Color) -> void:
	var points := PackedVector2Array()
	for step in 25:
		var x := step / 24.0
		points.append(Vector2(x * size.x, size.y * (height + swing * sin(x * 5.5 + phase))))
	points.append(size)
	points.append(Vector2(0, size.y))
	draw_colored_polygon(points, color)
