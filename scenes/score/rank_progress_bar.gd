class_name RankProgressBar
extends Control
## Barra de avance entre el rango actual y el siguiente en «Mis puntos».
## Reproduce el dorado en dos planos de la identidad visual dentro de un carril hundido.

const BAR_HEIGHT := 32.0
const FILL_INSET := 3.0
const STAR_SIZE := 32.0
const STAR_GAP := 8.0
const TRACK_SHADOW := Color("cfe8f6")
const TRACK_FILL := Color("f7fcff")
const HIGHLIGHT_COLOR := Color("fff8db", 0.8)
const STAR_EARNED: Texture2D = preload("res://assets/ui/dynamics/star-earned.svg")
const STAR_EMPTY: Texture2D = preload("res://assets/ui/dynamics/star-empty.svg")

var ratio: float = 0.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		queue_redraw()


func _init(initial_ratio: float = 0.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ratio = initial_ratio


func _get_minimum_size() -> Vector2:
	return Vector2(120.0, maxf(BAR_HEIGHT, STAR_SIZE) + 2.0)


func _draw() -> void:
	var track_width := maxf(BAR_HEIGHT, size.x - STAR_SIZE - STAR_GAP)
	var track_y := (size.y - BAR_HEIGHT) / 2.0
	var track_rect := Rect2(0.0, track_y, track_width, BAR_HEIGHT)
	var radius := int(BAR_HEIGHT / 2.0)

	# Borde inferior luminoso para integrar el carril en la tarjeta azul.
	var rim := StyleBoxFlat.new()
	rim.bg_color = Color(1.0, 1.0, 1.0, 0.55)
	rim.set_corner_radius_all(radius)
	draw_style_box(rim, Rect2(track_rect.position + Vector2(0.0, 2.0), track_rect.size))

	# Carril hundido: sombra superior interior y fondo claro.
	var track_base := StyleBoxFlat.new()
	track_base.bg_color = TRACK_SHADOW
	track_base.set_corner_radius_all(radius)
	draw_style_box(track_base, track_rect)

	var inner_track := Rect2(
		track_rect.position + Vector2(3.0, 4.0),
		Vector2(track_rect.size.x - 6.0, track_rect.size.y - 6.0)
	)
	var track_surface := StyleBoxFlat.new()
	track_surface.bg_color = TRACK_FILL
	track_surface.set_corner_radius_all(int(inner_track.size.y / 2.0))
	draw_style_box(track_surface, inner_track)

	# Marcas discretas de cuartos dentro del carril vacío.
	var tick_color := Color(UiPalette.CARDS.selected.edge, 0.22)
	for step: float in [0.25, 0.5, 0.75]:
		var tx: float = track_rect.position.x + FILL_INSET + (track_rect.size.x - FILL_INSET * 2.0) * step
		draw_line(
			Vector2(tx, track_rect.position.y + 7.0),
			Vector2(tx, track_rect.end.y - 7.0),
			tick_color,
			2.0,
			true
		)

	# Relleno dorado en dos planos (paleta de los botones dorados) con brillo superior.
	if ratio > 0.0:
		var inner_h := BAR_HEIGHT - FILL_INSET * 2.0
		var max_w := track_rect.size.x - FILL_INSET * 2.0
		var fill_w := clampf(max_w * ratio, inner_h, max_w)
		var fill_rect := Rect2(track_rect.position + Vector2(FILL_INSET, FILL_INSET), Vector2(fill_w, inner_h))
		var fill_radius := int(inner_h / 2.0)

		var fill_bottom := StyleBoxFlat.new()
		fill_bottom.bg_color = UiPalette.BUTTONS.gold.bottom
		fill_bottom.set_corner_radius_all(fill_radius)
		draw_style_box(fill_bottom, fill_rect)

		var fill_top := StyleBoxFlat.new()
		fill_top.bg_color = UiPalette.BUTTONS.gold.top
		fill_top.corner_radius_top_left = fill_radius
		fill_top.corner_radius_top_right = fill_radius
		draw_style_box(fill_top, Rect2(fill_rect.position, Vector2(fill_w, inner_h / 2.0)))

		var sheen_margin := fill_radius * 0.75
		var sheen_y := fill_rect.position.y + 5.0
		if fill_w > sheen_margin * 2.0 + 4.0:
			draw_line(
				Vector2(fill_rect.position.x + sheen_margin, sheen_y),
				Vector2(fill_rect.end.x - sheen_margin, sheen_y),
				HIGHLIGHT_COLOR,
				2.5,
				true
			)

		var fill_edge := StyleBoxFlat.new()
		fill_edge.draw_center = false
		fill_edge.border_color = UiPalette.BUTTONS.gold.edge
		fill_edge.set_border_width_all(2)
		fill_edge.set_corner_radius_all(fill_radius)
		draw_style_box(fill_edge, fill_rect)

	# Contorno azul del carril por encima.
	var track_edge := StyleBoxFlat.new()
	track_edge.draw_center = false
	track_edge.border_color = UiPalette.CARDS.selected.edge
	track_edge.set_border_width_all(2)
	track_edge.set_corner_radius_all(radius)
	draw_style_box(track_edge, track_rect)

	# Estrella de meta al final de la barra (dorada al completar el rango).
	var star_texture := STAR_EARNED if ratio >= 1.0 else STAR_EMPTY
	var star_pos := Vector2(track_rect.end.x + STAR_GAP, (size.y - STAR_SIZE) / 2.0)
	draw_texture_rect(star_texture, Rect2(star_pos, Vector2.ONE * STAR_SIZE), false)
