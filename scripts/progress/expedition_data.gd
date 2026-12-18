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

@export_group("Búsqueda final")
## El mapa en fragmentos, el lugar del cofre y su mensaje.
@export var treasure: TreasureData


func get_level_count() -> int:
	return levels.size()


func get_level(level_index: int) -> LevelData:
	return levels[level_index]


## Tramo del mapa general que entrega como pista el nivel, en fracciones del mapa: una franja
## horizontal por nivel, del campamento (abajo, nivel 1) a la última zona (arriba).
func get_clue_region(level_index: int) -> Rect2:
	var band := 1.0 / get_level_count()
	return Rect2(0.0, (get_level_count() - 1 - level_index) * band, 1.0, band)


func is_valid() -> bool:
	if levels.is_empty() or map_background == null or map_heights.size() != levels.size():
		return false
	if treasure == null or not treasure.is_valid(levels.size()):
		return false
	var ids := {}
	for level in levels:
		if level == null or not level.is_valid() or not level.has_scenery() or not level.has_clue() or ids.has(level.id):
			return false
		ids[level.id] = true
	for height in map_heights:
		if height < 0.0 or height > 1.0:
			return false
	return true
