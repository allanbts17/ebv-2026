class_name HintOutline
extends Control
## Contorno azul punteado sobre un halo dorado que late: señala el siguiente paso en las pruebas
## dinámicas. Se añade como hijo del control señalado y lo cubre; no recibe toques.

const WIDTH := 6.0
const RADIUS := 22.0
const GROW := 5.0

var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Muestra u oculta el contorno de `target`; lo crea la primera vez.
static func mark(target: Control, is_marked: bool) -> void:
	var outline := find_in(target)
	if outline == null:
		if not is_marked:
			return
		outline = HintOutline.new()
		target.add_child(outline)
	outline.visible = is_marked


static func is_marked(target: Control) -> bool:
	var outline := find_in(target)
	return outline != null and outline.visible


static func find_in(target: Control) -> HintOutline:
	for child in target.get_children():
		if child is HintOutline:
			return child
	return null


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	modulate.a = 0.78 + 0.22 * sin(_time * 5.0)


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size).grow(GROW)
	var halo := StyleBoxFlat.new()
	halo.draw_center = false
	halo.border_color = Color("f5b83d")
	halo.set_border_width_all(int(WIDTH) + 6)
	halo.set_corner_radius_all(int(RADIUS + GROW))
	draw_style_box(halo, rect)
	DashedOutline.draw(self, rect.grow(-3.0), UiPalette.FOCUS, WIDTH, RADIUS + GROW)
