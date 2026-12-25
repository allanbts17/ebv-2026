class_name MapAmbientMirror
extends Control
## Pinta, recortado a su rectángulo, el cielo de un `MapAmbientLayer`. `PaperBackdrop` pone uno a
## cada lado de la columna para que nubes y aves sigan sobre el paisaje lateral en pantalla ancha.
## Cada lado entra `OVERLAP` en la columna, donde queda debajo del mapa: así un ave que cruza el
## borde no se corta. Las nubes, translúcidas, se recortan justo en el borde (`cloud_area`).

const OVERLAP := 80.0

var source: MapAmbientLayer:
	set(value):
		source = value
		queue_redraw()
## Parte propia del lado, sin el solape, en coordenadas locales.
var cloud_area := Rect2()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	clip_contents = true


## Ocupa `own` (coordenadas del padre) y se extiende `OVERLAP` hacia la columna.
func cover(own: Rect2, column_on_right: bool) -> void:
	position = own.position - (Vector2.ZERO if column_on_right else Vector2(OVERLAP, 0.0))
	size = own.size + Vector2(OVERLAP, 0.0)
	cloud_area = Rect2(own.position - position, own.size)
	visible = source != null and own.size.x >= 1.0
	_snap_seam(column_on_right)
	queue_redraw()


## El recorte del tablero empieza y termina en píxeles enteros de la pantalla; el borde de las
## nubes de este lado se lleva hasta ahí para no dejar una línea sin nube.
func _snap_seam(column_on_right: bool) -> void:
	if not is_inside_tree():
		return
	var to_screen := get_global_transform_with_canvas()
	var seam_x := cloud_area.end.x if column_on_right else cloud_area.position.x
	var screen_x := (to_screen * Vector2(seam_x, 0.0)).x
	var snapped_x := (to_screen.affine_inverse() * Vector2(ceilf(screen_x) if column_on_right else floorf(screen_x), 0.0)).x
	if column_on_right:
		cloud_area.size.x = snapped_x - cloud_area.position.x
	else:
		cloud_area.size.x = cloud_area.end.x - snapped_x
		cloud_area.position.x = snapped_x


func _process(_delta: float) -> void:
	if visible and is_instance_valid(source):
		queue_redraw()


func _draw() -> void:
	if is_instance_valid(source) and source.is_visible_in_tree():
		source.draw_scene(self, source.get_global_rect().position - get_global_rect().position, cloud_area)
