class_name SceneSearchExerciseData
extends TriviaExerciseData
## «Encuentra en la escena» (GDD §1): el niño toca objetivos dentro de una ilustración.
## Cada objetivo es una zona rectangular medida en fracciones de la imagen (de 0 a 1, desde la
## esquina superior izquierda), así que no depende del tamaño con que se muestre.

const MIN_TARGETS := 1
const MAX_TARGETS := 6
const UNIT_RECT := Rect2(0.0, 0.0, 1.0, 1.0)

@export var scene_image: Texture2D
## Nombre de cada objetivo; aparece al encontrarlo.
@export var target_names: PackedStringArray = PackedStringArray()
## Zona de cada objetivo, en el mismo orden que `target_names`.
@export var target_areas: Array[Rect2] = []


func get_format_name() -> String:
	return "Encuentra en la escena"


func get_target_count() -> int:
	return target_names.size()


func is_valid() -> bool:
	var has_valid_count := get_target_count() >= MIN_TARGETS and get_target_count() <= MAX_TARGETS
	return super() and scene_image != null and has_valid_count \
			and target_areas.size() == get_target_count() and has_nonblank_texts(target_names) and _are_areas_inside_image()


func _are_areas_inside_image() -> bool:
	for index in target_areas.size():
		var area := target_areas[index]
		if not area.position.is_finite() or not area.size.is_finite():
			return false
		if area.size.x <= 0.0 or area.size.y <= 0.0 or not UNIT_RECT.encloses(area):
			return false
		for previous in index:
			# El solape intencional (nube/fuego) es válido y gana la zona más pequeña,
			# pero dos zonas con el mismo centro no se distinguen.
			if area.get_center().is_equal_approx(target_areas[previous].get_center()):
				return false
	return true
