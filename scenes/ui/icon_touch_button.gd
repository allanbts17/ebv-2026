class_name IconTouchButton
extends Button
## Botón de ícono que se toca en al menos 96 × 96 unidades (DESIGN.md §6) aunque se vea más pequeño,
## para que la cabecera y la consigna conserven espacio para el texto.

const MIN_TOUCH := 96.0


func _has_point(point: Vector2) -> bool:
	return get_touch_rect().has_point(point)


## Zona que responde al toque, en coordenadas del botón.
func get_touch_rect() -> Rect2:
	var extra := (Vector2.ONE * MIN_TOUCH - size).max(Vector2.ZERO) / 2.0
	return Rect2(-extra, size + extra * 2.0)
