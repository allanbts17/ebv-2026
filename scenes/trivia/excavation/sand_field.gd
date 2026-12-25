class_name SandField
extends Control
## La arena de «Excavación de arena»: una sola capa de parches que cubre todo el terreno y se
## desvanece al frotarla. No sabe qué hay debajo.

const CELL_SIDE := 48.0
const FADE_SPEED := 5.0
const SAND_COLORS: Array[Color] = [Color("dfb473"), Color("dcb06e"), Color("e2b879"), Color("daad6a")]
const SAND_EDGE := Color("b98645")
const GRAIN_DARK := Color("b07d3f")
const GRAIN_LIGHT := Color("f6dba6")
const GRAINS_PER_PATCH := 3
## Los parches sobresalen de su celda; con este margen la arena no se sale del terreno.
const INSET := 38.0

var _grid := Vector2i.ZERO
## 1 = cubierto, 0 = limpio; entre medias se está desvaneciendo.
var _cover := PackedFloat32Array()
var _is_cleared: Array[bool] = []
## Orden de dibujo, desvío y granos de cada parche: irregulares para que parezca arena.
var _draw_order: Array[int] = []
var _jitter := PackedVector2Array()
var _grains := PackedVector2Array()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## Cubre todo de nuevo. La cantidad de parches sale del tamaño actual; si luego cambia el tamaño, se
## estiran y lo ya apartado se conserva.
func cover_all() -> void:
	_grid = Vector2i((size / CELL_SIDE).round()).max(Vector2i.ONE * 4)
	var count := _grid.x * _grid.y
	_cover.resize(count)
	_cover.fill(1.0)
	_is_cleared.resize(count)
	_is_cleared.fill(false)
	_scatter(count)
	queue_redraw()


func is_covered() -> bool:
	return _grid != Vector2i.ZERO


## Aparta la arena alrededor de un punto. Devuelve cuántos parches quitó.
func rub(point: Vector2, radius: float) -> int:
	var removed := 0
	for index in _is_cleared.size():
		if not _is_cleared[index] and _patch_center(index).distance_to(point) <= radius:
			_is_cleared[index] = true
			removed += 1
	if removed > 0:
		queue_redraw()
	return removed


## Quita de golpe la arena que queda sobre una zona.
func clear_area(area: Rect2) -> void:
	for index in _patches_in(area):
		_is_cleared[index] = true
	queue_redraw()


## Parte ya limpia de una zona, de 0 a 1.
func get_cleared_ratio(area: Rect2) -> float:
	var patches := _patches_in(area)
	if patches.is_empty():
		return 0.0
	return float(patches.filter(func(index: int) -> bool: return _is_cleared[index]).size()) / patches.size()


func _process(delta: float) -> void:
	var changed := false
	for index in _cover.size():
		if _is_cleared[index] and _cover[index] > 0.0:
			_cover[index] = maxf(_cover[index] - delta * FADE_SPEED, 0.0)
			changed = true
	if changed:
		queue_redraw()


func _patches_in(area: Rect2) -> Array[int]:
	var patches: Array[int] = []
	for index in _is_cleared.size():
		if area.has_point(_patch_center(index)):
			patches.append(index)
	return patches


func _scatter(count: int) -> void:
	_draw_order.assign(range(count))
	_draw_order.shuffle()
	_jitter.clear()
	_grains.clear()
	for index in count:
		_jitter.append(Vector2(randf_range(-0.16, 0.16), randf_range(-0.16, 0.16)))
		for grain in GRAINS_PER_PATCH:
			_grains.append(Vector2.from_angle(randf() * TAU) * randf_range(0.1, 0.75))


func _cell() -> Vector2:
	return (size - Vector2.ONE * INSET * 2.0) / Vector2(_grid)


func _patch_center(index: int) -> Vector2:
	return Vector2.ONE * INSET + _cell() * Vector2(index % _grid.x + 0.5, index / _grid.x + 0.5)


## Los parches se solapan para que no asome nada entre ellos. Primero va una sombra de todos y
## encima el relleno: el conjunto se lee como un solo terreno con borde.
func _draw() -> void:
	if not is_covered():
		return
	var cell := _cell()
	var radius := maxf(cell.x, cell.y) * 0.86
	for is_edge: bool in [true, false]:
		for index in _draw_order:
			var cover := _cover[index]
			if cover <= 0.0:
				continue
			var center := _patch_center(index) + _jitter[index] * cell
			var patch_radius := radius * (0.6 + 0.4 * cover)
			if is_edge:
				draw_circle(center + Vector2(0, 3), patch_radius + 3.0, Color(SAND_EDGE, cover))
			else:
				draw_circle(center, patch_radius, Color(SAND_COLORS[index % SAND_COLORS.size()], cover))
	for index in _draw_order:
		if _cover[index] <= 0.0:
			continue
		var center := _patch_center(index) + _jitter[index] * cell
		for grain in GRAINS_PER_PATCH:
			var color := GRAIN_DARK if grain % 2 == 0 else GRAIN_LIGHT
			draw_circle(center + _grains[index * GRAINS_PER_PATCH + grain] * radius, 2.4, Color(color, _cover[index] * 0.8))
