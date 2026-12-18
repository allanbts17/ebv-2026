@tool
class_name RoundedImage
extends Control
## Una parte de una imagen que llena el control sin deformarse (como `object-fit: cover`), con
## esquinas redondeadas, borde y un velo opcional que oscurece hacia abajo. La imagen se dibuja
## como un polígono con coordenadas de textura, así las esquinas quedan recortadas de verdad.

const CORNER_STEPS := 6

@export var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()
## Parte de la imagen que se muestra, en fracciones (de 0 a 1).
@export var region := Rect2(0, 0, 1, 1):
	set(value):
		region = value
		queue_redraw()
## Qué parte de la región queda a la vista cuando hay que recortarla (0,5 = el centro).
@export var focus := Vector2(0.5, 0.5):
	set(value):
		focus = value
		queue_redraw()
@export var corner_radius: float = 16.0:
	set(value):
		corner_radius = value
		queue_redraw()
@export var border_width: float = 3.0:
	set(value):
		border_width = value
		queue_redraw()
@export var border_color := Color("b79560"):
	set(value):
		border_color = value
		queue_redraw()
## Color de fondo, visible sin imagen o a través de una imagen tenue.
@export var fill_color := Color("f3d8a7"):
	set(value):
		fill_color = value
		queue_redraw()
## Color con que se dibuja la imagen; con alfa bajo la deja tenue.
@export var image_tint := Color.WHITE:
	set(value):
		image_tint = value
		queue_redraw()
## Velo de abajo: transparente arriba y de este color al pie.
@export var bottom_shade := Color(0, 0, 0, 0):
	set(value):
		bottom_shade = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


## Rectángulo de la textura, en píxeles, que se ve en el control.
func get_source_rect() -> Rect2:
	if texture == null or size.x <= 0.0 or size.y <= 0.0:
		return Rect2()
	var texture_size := texture.get_size()
	var source := Rect2(region.position * texture_size, region.size * texture_size)
	var target_ratio := size.x / size.y
	var shown := source.size
	if source.size.x / source.size.y > target_ratio:
		shown.x = source.size.y * target_ratio
	else:
		shown.y = source.size.x / target_ratio
	return Rect2(source.position + (source.size - shown) * focus, shown)


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var outline := _rounded_outline(Rect2(Vector2.ZERO, size), minf(corner_radius, minf(size.x, size.y) / 2.0))
	draw_colored_polygon(outline, fill_color)
	if texture != null:
		var source := get_source_rect()
		var texture_size := texture.get_size()
		var uvs := PackedVector2Array()
		for point in outline:
			uvs.append((source.position + point / size * source.size) / texture_size)
		draw_polygon(outline, PackedColorArray([image_tint]), uvs, texture)
	if bottom_shade.a > 0.0:
		var colors := PackedColorArray()
		for point in outline:
			colors.append(Color(bottom_shade, bottom_shade.a * point.y / size.y))
		draw_polygon(outline, colors)
	if border_width > 0.0:
		var inset := border_width / 2.0
		var ring := _rounded_outline(Rect2(Vector2.ONE * inset, size - Vector2.ONE * border_width),
				maxf(corner_radius - inset, 0.0))
		ring.append(ring[0])
		draw_polyline(ring, border_color, border_width, true)


static func _rounded_outline(rect: Rect2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var corners := [
		[Vector2(rect.end.x - radius, rect.position.y + radius), -PI / 2.0],
		[Vector2(rect.end.x - radius, rect.end.y - radius), 0.0],
		[Vector2(rect.position.x + radius, rect.end.y - radius), PI / 2.0],
		[Vector2(rect.position.x + radius, rect.position.y + radius), PI],
	]
	for corner: Array in corners:
		for step in CORNER_STEPS + 1:
			var angle: float = corner[1] + PI / 2.0 * step / CORNER_STEPS
			points.append((corner[0] as Vector2) + Vector2(cos(angle), sin(angle)) * radius)
	return points
