class_name ArcadeExerciseData
extends TriviaExerciseData
## Datos comunes de «Atrapa en la canasta» y «Revienta burbujas»: objetos que encajan con la
## consigna mezclados con otros que no. Se resuelve al llegar a `target_count` aciertos.

const MAX_TARGET := 6
const MIN_SPEED := 60.0
const MAX_SPEED := 400.0

@export var good_items: PackedStringArray = PackedStringArray()
@export var bad_items: PackedStringArray = PackedStringArray()
## Opcionales: un dibujo por texto, en el mismo orden. Vacía = solo texto.
@export var good_images: Array[Texture2D] = []
@export var bad_images: Array[Texture2D] = []
@export_range(1, 6) var target_count: int = 5
## Velocidad en unidades por segundo del área de juego (720 de ancho).
@export var speed: float = 170.0


func is_valid() -> bool:
	return super() and target_count >= 1 and target_count <= MAX_TARGET \
			and speed >= MIN_SPEED and speed <= MAX_SPEED \
			and _is_group_valid(good_items, good_images) and _is_group_valid(bad_items, bad_images) \
			and not _groups_overlap()


func _is_group_valid(texts: PackedStringArray, images: Array[Texture2D]) -> bool:
	if texts.is_empty() or not has_nonblank_texts(texts):
		return false
	return images.is_empty() or (images.size() == texts.size() and not images.has(null))


func _groups_overlap() -> bool:
	for text in good_items:
		if bad_items.has(text):
			return true
	return false
