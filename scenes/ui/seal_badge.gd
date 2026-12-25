@tool
class_name SealBadge
extends Control
## Sello de Valor dibujado: lacre con el símbolo de la zona. También dibuja los estados en que aún
## no se tiene y los espacios de la Carta Sellada. La forma distingue cada estado sin color.

enum Look {
	## Sello ganado: lacre rojo con el símbolo.
	EARNED,
	## Sello por ganar: disco neutro con el símbolo tenue.
	LOCKED,
	## Espacio de la carta con el contorno discreto del símbolo.
	GUIDE,
	## Espacio de la carta sin pista: solo «?».
	BLANK,
}

const SYMBOL_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const WAX := Color("b3452b")
const WAX_EDGE := Color("80301d")
const FACE := Color("fff4d8")
const FACE_EDGE := Color("d39a43")
const WAX_HIGHLIGHT := Color("da7b4c")
const FACE_HIGHLIGHT := Color("fffaf0")
const LOCKED_FILL := Color("e7d5b5")
const LOCKED_EDGE := Color("b79560")
const SPACE_FILL := Color("fff4db")
const SPACE_EDGE := Color("a07a43")
const FAINT := Color(1, 1, 1, 0.42)
const SCALLOPS := 14
const OUTLINE_POINTS := 112

@export var look: Look = Look.EARNED:
	set(value):
		look = value
		queue_redraw()
@export var symbol: Texture2D:
	set(value):
		symbol = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## El sello de una zona, ganada o por ganar.
func show_seal(level: LevelData, is_earned: bool = true) -> void:
	symbol = level.seal_icon
	look = Look.EARNED if is_earned else Look.LOCKED


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		pivot_offset = size / 2.0
		queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 - 2.0
	if radius <= 0.0:
		return
	match look:
		Look.EARNED:
			_draw_wax(center + Vector2(0, radius * 0.05), radius, WAX_EDGE)
			_draw_wax(center, radius * 0.96, WAX)
			draw_arc(center, radius * 0.85, PI * 1.10, PI * 1.85, 24, WAX_HIGHLIGHT, maxf(1.5, radius * 0.065), true)
			draw_circle(center, radius * 0.7, FACE, true, -1.0, true)
			draw_arc(center, radius * 0.63, PI * 1.1, PI * 1.9, 24, FACE_HIGHLIGHT, maxf(1.0, radius * 0.05), true)
			draw_arc(center, radius * 0.7, 0.0, TAU, 48, FACE_EDGE, maxf(2.0, radius * 0.06), true)
			_draw_symbol(center, radius * 0.96, Color.WHITE)
		Look.LOCKED:
			draw_circle(center, radius * 0.94, LOCKED_EDGE, true, -1.0, true)
			draw_circle(center, radius * 0.88, LOCKED_FILL, true, -1.0, true)
			draw_arc(center, radius * 0.80, 0.0, TAU, 48, LOCKED_EDGE, maxf(1.0, radius * 0.03), true)
			_draw_symbol(center, radius, FAINT)
		Look.GUIDE:
			_draw_space(center, radius)
			_draw_symbol(center, radius, FAINT)
		Look.BLANK:
			_draw_space(center, radius)
			var font_size := int(radius * 0.95)
			var text_size := SYMBOL_FONT.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			var baseline := center.y + (SYMBOL_FONT.get_ascent(font_size) - SYMBOL_FONT.get_descent(font_size)) / 2.0
			draw_string(SYMBOL_FONT, Vector2(center.x - text_size.x / 2.0, baseline), "?",
					HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, SPACE_EDGE)


## Los polígonos no se suavizan: el contorno se repasa con una línea que sí.
func _draw_wax(center: Vector2, radius: float, color: Color) -> void:
	var outline := _wax_outline(center, radius)
	draw_colored_polygon(outline, color)
	outline.append(outline[0])
	draw_polyline(outline, color, 1.5, true)


func _draw_space(center: Vector2, radius: float) -> void:
	draw_circle(center, radius * 0.94, SPACE_FILL, true, -1.0, true)
	for dash in SCALLOPS:
		var angle := TAU * dash / SCALLOPS
		draw_arc(center, radius * 0.94, angle, angle + TAU / SCALLOPS * 0.6, 6, SPACE_EDGE, 3.0, true)


func _draw_symbol(center: Vector2, side: float, tint: Color) -> void:
	if symbol != null:
		draw_texture_rect(symbol, Rect2(center - Vector2.ONE * side / 2.0, Vector2.ONE * side), false, tint)


static func _wax_outline(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in OUTLINE_POINTS:
		var angle := TAU * index / OUTLINE_POINTS
		points.append(center + Vector2.from_angle(angle) * radius * (0.94 + 0.035 * cos(angle * SCALLOPS) + 0.012 * sin(angle * 5.0 + 0.7)))
	return points

