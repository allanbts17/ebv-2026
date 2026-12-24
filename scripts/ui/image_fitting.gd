class_name ImageFitting
extends RefCounted
## Cálculos para mostrar una imagen sin deformarla y ubicar zonas sobre la parte visible.
## Las zonas se miden en fracciones de la imagen (de 0 a 1) y se convierten a píxeles del área.


## Rectángulo visible de una imagen que conserva su proporción, centrada dentro de `area`.
static func fit(image_size: Vector2, area: Rect2) -> Rect2:
	if image_size.x <= 0.0 or image_size.y <= 0.0:
		return Rect2(area.get_center(), Vector2.ZERO)
	var scale := minf(area.size.x / image_size.x, area.size.y / image_size.y)
	var shown_size := image_size * scale
	return Rect2(area.position + (area.size - shown_size) / 2.0, shown_size)


## Convierte una zona en fracciones de la imagen a píxeles dentro del rectángulo visible.
static func to_shown(fraction: Rect2, shown: Rect2) -> Rect2:
	return Rect2(shown.position + fraction.position * shown.size, fraction.size * shown.size)


static func point_to_fraction(point: Vector2, shown: Rect2) -> Vector2:
	return (point - shown.position) / shown.size


static func fraction_to_point(fraction: Vector2, shown: Rect2) -> Vector2:
	return shown.position + fraction * shown.size


## Agranda `rect` alrededor de su centro hasta `min_size`, para que una zona pequeña sea cómoda
## de tocar.
static func grow_to_min(rect: Rect2, min_size: Vector2) -> Rect2:
	var size := rect.size.max(min_size)
	return Rect2(rect.get_center() - size / 2.0, size)


## Reparte los toques entre zonas agrandadas que se solapan: un punto de la zona real de una vecina
## es suyo, salvo que también esté dentro de `own`, la zona real propia.
static func owns_point(point: Vector2, own: Rect2, neighbors: Array[Rect2]) -> bool:
	if own.has_point(point):
		return true
	for neighbor in neighbors:
		if neighbor.has_point(point):
			return false
	return true


## En búsquedas, si dos zonas reales se superponen, gana la más pequeña: el fuego dentro de la nube
## responde en todas sus llamas. Entre zonas de igual tamaño gana el centro más cercano.
static func owns_search_point(point: Vector2, own: Rect2, neighbors: Array[Rect2]) -> bool:
	if not own.has_point(point):
		for neighbor in neighbors:
			if neighbor.has_point(point):
				return false
		return true
	var own_distance := point.distance_squared_to(own.get_center())
	for neighbor in neighbors:
		if neighbor == own or not neighbor.has_point(point):
			continue
		if neighbor.get_area() != own.get_area():
			if neighbor.get_area() < own.get_area():
				return false
			continue
		var distance := point.distance_squared_to(neighbor.get_center())
		if distance < own_distance:
			return false
		# Desempate estable por centro, independiente del orden de los nodos.
		if distance == own_distance:
			var center := neighbor.get_center()
			var own_center := own.get_center()
			if center.x < own_center.x or (center.x == own_center.x and center.y < own_center.y):
				return false
	return true
