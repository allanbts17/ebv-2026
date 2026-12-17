class_name ImageBoard
extends Container
## Muestra una ilustración completa sin deformarla, centrada en el espacio disponible, y ubica
## a sus hijos sobre la parte visible. Cada hijo se ancla a un punto de la ilustración medido en
## fracciones (de 0 a 1): el `pivot` del hijo (también en fracciones de su propio tamaño) queda
## sobre ese punto. Así los medallones siguen en su sitio al cambiar el tamaño de la ventana.

const META_ANCHOR := &"board_anchor"
const META_PIVOT := &"board_pivot"
const META_WIDTH := &"board_width"

@export var texture: Texture2D:
	set(value):
		texture = value
		queue_sort()
		queue_redraw()


## Coloca `child` con su `pivot` sobre `anchor`. Con `width_fraction` mayor que 0, el hijo toma
## ese ancho en fracciones de la ilustración visible; si no, su tamaño mínimo.
func place(child: Control, anchor: Vector2, pivot := Vector2(0.5, 0.5), width_fraction: float = 0.0) -> void:
	child.set_meta(META_ANCHOR, anchor)
	child.set_meta(META_PIVOT, pivot)
	child.set_meta(META_WIDTH, width_fraction)
	if child.get_parent() != self:
		add_child(child)
	queue_sort()


## Rectángulo de la ilustración visible, en coordenadas locales.
func get_shown_rect() -> Rect2:
	if texture == null:
		return Rect2(Vector2.ZERO, size)
	return ImageFitting.fit(texture.get_size(), Rect2(Vector2.ZERO, size))


## Punto de la ilustración visible en coordenadas globales.
func fraction_to_global(fraction: Vector2) -> Vector2:
	return get_global_transform() * ImageFitting.fraction_to_point(fraction, get_shown_rect())


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		_layout_children()
	elif what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if texture != null:
		draw_texture_rect(texture, get_shown_rect(), false)


func _layout_children() -> void:
	var shown := get_shown_rect()
	for node in get_children():
		var child := node as Control
		if child == null or not child.visible or not child.has_meta(META_ANCHOR):
			continue
		var child_size := child.get_combined_minimum_size()
		var width_fraction: float = child.get_meta(META_WIDTH, 0.0)
		if width_fraction > 0.0:
			child_size.x = maxf(child_size.x, shown.size.x * width_fraction)
		var anchor_point := ImageFitting.fraction_to_point(child.get_meta(META_ANCHOR), shown)
		var pivot: Vector2 = child.get_meta(META_PIVOT, Vector2(0.5, 0.5))
		fit_child_in_rect(child, Rect2(anchor_point - child_size * pivot, child_size))
