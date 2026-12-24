class_name ExpeditionData
extends Resource
## La expedición completa: los niveles en orden y el mapa general que los reúne. Completar un
## nivel desbloquea el siguiente (GDD, «Reglas comunes»).

@export var levels: Array[LevelData] = []

@export_group("Mapa general")
## Ilustración del mapa general. Se muestra completa, sin deformarla.
@export var map_background: Texture2D
## Altura del centro del botón de cada nivel, en fracciones del mapa visible (de 0 a 1), en el
## orden de `levels`. Los botones alternan de lado empezando por la derecha del camino.
@export var map_heights: PackedFloat32Array = PackedFloat32Array()

@export_group("Desenlace")
## La Carta Sellada que se abre con los sellos de todos los niveles.
@export var letter: SealedLetterData

@export_group("Diálogos")
## Escenas de Sofía y Mateo. Opcional: sin ellas el recorrido es el mismo.
@export var dialogues: DialogueCatalog


func get_level_count() -> int:
	return levels.size()


func get_level(level_index: int) -> LevelData:
	return levels[level_index]


func is_valid() -> bool:
	if levels.is_empty() or map_background == null or map_heights.size() != levels.size():
		return false
	if letter == null or not letter.is_valid(levels.size()):
		return false
	if dialogues != null and not dialogues.is_valid():
		return false
	var ids := {}
	for level in levels:
		if level == null or not level.is_valid() or not level.has_scenery() or not level.has_seal() or ids.has(level.id):
			return false
		ids[level.id] = true
	for height in map_heights:
		if height < 0.0 or height > 1.0:
			return false
	return true
