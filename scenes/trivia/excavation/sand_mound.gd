class_name SandMound
extends Control
## Montículo de «Excavación de arena»: un dibujo cubierto por una rejilla de parches de arena que
## se desvanecen al frotarlos. Al quitar la mayoría, el resto cae solo y aparece el nombre.

signal excavated

enum State { BURIED, FOUND, WRONG, CORRECT }

const GRID := 7
## Parte de los parches que hay que apartar para dar el objeto por desenterrado.
const CLEARED_RATIO := 0.7
const FADE_SPEED := 5.0
const NAME_HEIGHT := 52.0
const SAND_COLORS: Array[Color] = [Color("dfb473"), Color("dcb06e"), Color("e2b879"), Color("daad6a")]
const SAND_EDGE := Color("b98645")
const GRAIN_DARK := Color("b07d3f")
const GRAIN_LIGHT := Color("f6dba6")
const GRAINS_PER_PATCH := 4
## Los parches sobresalen de su celda; con este margen el montón mide casi lo que la tarjeta.
const SAND_INSET := 13.0

var state: State = State.BURIED
var item_name: String = ""

var _image: Texture2D
## 1 = cubierto, 0 = limpio; entre medias se está desvaneciendo.
var _cover := PackedFloat32Array()
var _is_cleared: Array[bool] = []
## Orden de dibujo, desvío y granos de cada parche: irregulares para que parezca arena.
var _draw_order: Array[int] = []
var _jitter := PackedVector2Array()
var _grains := PackedVector2Array()
var _name_label := Label.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_label.add_theme_font_override("font", ArcadeItem.FONT)
	add_child(_name_label)
	resized.connect(_layout)


func setup(new_name: String, image: Texture2D) -> void:
	item_name = new_name
	_image = image
	_cover.resize(GRID * GRID)
	_cover.fill(1.0)
	_is_cleared.resize(GRID * GRID)
	_is_cleared.fill(false)
	_scatter()
	set_state(State.BURIED)
	_layout()


func set_state(new_state: State) -> void:
	state = new_state
	_name_label.visible = new_state != State.BURIED
	_name_label.text = "No es este" if new_state == State.WRONG else item_name
	var look := _look()
	_name_label.add_theme_color_override("font_color", look.text)
	queue_redraw()


func is_excavated() -> bool:
	return state != State.BURIED


## Aparta la arena alrededor de un punto local. Devuelve cuántos parches quitó.
func rub(point: Vector2, radius: float) -> int:
	if is_excavated():
		return 0
	var removed := 0
	for index in _is_cleared.size():
		if not _is_cleared[index] and _patch_center(index).distance_to(point) <= radius:
			_is_cleared[index] = true
			removed += 1
	if removed > 0:
		if _is_cleared.count(true) >= ceili(_is_cleared.size() * CLEARED_RATIO):
			_is_cleared.fill(true)
			set_state(State.FOUND)
			excavated.emit()
		queue_redraw()
	return removed


func _process(delta: float) -> void:
	var changed := false
	for index in _cover.size():
		if _is_cleared[index] and _cover[index] > 0.0:
			_cover[index] = maxf(_cover[index] - delta * FADE_SPEED, 0.0)
			changed = true
	if changed:
		queue_redraw()


## Siempre igual para el mismo objeto, así no cambia al redibujar.
func _scatter() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(item_name)
	_draw_order.assign(range(GRID * GRID))
	_jitter.clear()
	_grains.clear()
	for index in GRID * GRID:
		var other := random.randi_range(index, GRID * GRID - 1)
		var swapped := _draw_order[index]
		_draw_order[index] = _draw_order[other]
		_draw_order[other] = swapped
		_jitter.append(Vector2(random.randf_range(-0.16, 0.16), random.randf_range(-0.16, 0.16)))
		for grain in GRAINS_PER_PATCH:
			_grains.append(Vector2.from_angle(random.randf() * TAU) * random.randf_range(0.1, 0.75))


func _picture_rect() -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(size.x, size.y - NAME_HEIGHT)).grow(-10.0)


func _patch_center(index: int) -> Vector2:
	return Vector2.ONE * SAND_INSET + _sand_cell() * Vector2(index % GRID + 0.5, index / GRID + 0.5)


func _sand_cell() -> Vector2:
	return (size - Vector2.ONE * SAND_INSET * 2.0) / GRID


func _look() -> Dictionary:
	match state:
		State.WRONG:
			return UiPalette.CARDS.wrong
		State.CORRECT:
			return UiPalette.CARDS.correct
	return UiPalette.CARDS.normal


func _layout() -> void:
	_name_label.position = Vector2(8.0, size.y - NAME_HEIGHT)
	_name_label.size = Vector2(size.x - 16.0, NAME_HEIGHT - 6.0)
	_name_label.add_theme_font_size_override("font_size",
			ArcadeItem.fit_font_size(item_name, _name_label.size, 28))
	queue_redraw()


func _draw() -> void:
	var look := _look()
	draw_style_box(TriviaPalette.make_box(look.fill, look.edge), Rect2(Vector2.ZERO, size))
	var area := _picture_rect()
	if _image != null and area.size.x > 0.0:
		draw_texture_rect(_image, ImageFitting.fit(_image.get_size(), area), false)
	_draw_sand()


## Los parches se solapan para que no asome nada entre ellos. Primero va una sombra de todos y
## encima el relleno: el conjunto se lee como un solo montón con borde.
func _draw_sand() -> void:
	var cell := _sand_cell()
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
				continue
			draw_circle(center, patch_radius, Color(SAND_COLORS[index % SAND_COLORS.size()], cover))
	for index in _draw_order:
		if _cover[index] <= 0.0:
			continue
		var center := _patch_center(index) + _jitter[index] * cell
		for grain in GRAINS_PER_PATCH:
			var color := GRAIN_DARK if grain % 2 == 0 else GRAIN_LIGHT
			draw_circle(center + _grains[index * GRAINS_PER_PATCH + grain] * radius, 2.4, Color(color, _cover[index] * 0.8))
