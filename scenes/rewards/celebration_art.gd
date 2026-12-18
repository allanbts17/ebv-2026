@tool
class_name CelebrationArt
extends Control
## Imagen de celebración con un resplandor dorado detrás y destellos alrededor (recompensas.html,
## `.celebrate`). Los destellos se dibujan; no dependen de símbolos de la fuente.

const GLOW_INNER := Color("fff9de")
const GLOW_OUTER := Color("ffdc7b")
const SPARK_COLOR := Color("b87d2a")
## Destellos del prototipo: posición en fracciones del control y tamaño relativo.
const SPARKS: Array[Vector3] = [Vector3(0.14, 0.27, 0.13), Vector3(0.88, 0.45, 0.17), Vector3(0.23, 0.78, 0.1)]

@export var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()
## Fracción del alto que ocupa la imagen.
@export_range(0.2, 1.0) var image_scale: float = 0.84:
	set(value):
		image_scale = value
		queue_redraw()
@export var sparkles: bool = true:
	set(value):
		sparkles = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) * 0.5
	for step in 8:
		var t := float(step) / 7.0
		draw_circle(center, radius * (1.0 - t * 0.8), Color(GLOW_OUTER.lerp(GLOW_INNER, t), 0.12 + t * 0.1))
	if texture != null:
		var image_box := Vector2.ONE * minf(size.x, size.y) * image_scale
		var shown := ImageFitting.fit(texture.get_size(), Rect2(center - image_box / 2.0, image_box))
		draw_texture_rect(texture, Rect2(shown.position + Vector2(0, 7), shown.size), false, Color(0.5, 0.31, 0.11, 0.2))
		draw_texture_rect(texture, shown, false)
	if sparkles:
		for spark in SPARKS:
			_draw_spark(Vector2(spark.x * size.x, spark.y * size.y), spark.z * size.y)


func _draw_spark(at: Vector2, length: float) -> void:
	var waist := length * 0.22
	var points := PackedVector2Array([
		at + Vector2(0, -length), at + Vector2(waist, -waist), at + Vector2(length, 0), at + Vector2(waist, waist),
		at + Vector2(0, length), at + Vector2(-waist, waist), at + Vector2(-length, 0), at + Vector2(-waist, -waist),
	])
	draw_colored_polygon(points, SPARK_COLOR)
