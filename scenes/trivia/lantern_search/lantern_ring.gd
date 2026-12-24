class_name LanternRing
extends Control
## Aro de la lámpara, recortado al borde de la ilustración, y arco que se llena mientras se mantiene un objetivo iluminado.

var center := Vector2.ZERO
var radius: float = 0.0
var fill: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func show_ring(new_center: Vector2, new_radius: float, new_fill: float) -> void:
	center = new_center
	radius = new_radius
	fill = new_fill
	queue_redraw()


func _draw() -> void:
	if radius <= 0.0:
		return
	draw_arc(center, radius * 0.93, 0.0, TAU, 56, Color(1.0, 0.85, 0.45, 0.55), 4.0, true)
	if fill > 0.0:
		draw_arc(center, radius * 0.93, -PI / 2.0, -PI / 2.0 + TAU * fill, 56, TouchFx.GOLD, 12.0, true)
