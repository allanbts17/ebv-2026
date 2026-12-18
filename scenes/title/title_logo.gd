class_name TitleLogo
extends Control
## Composición animada del logo de portada con la misma proporción que `logo-exploradores.webp`
## (1582 × 2048): título «El Cofre de los Tesoros» con el Arca detrás, los dos niños exploradores
## animados (cuerpo maestro fijo + parpadeo quirúrgico + shader a 60 FPS) y la cinta por delante.

const ExplorerNode = preload("res://scenes/title/explorer_sprite.gd")
const REFERENCE_SIZE := Vector2(1582.0, 2048.0)

const TITLE_FRACTION := Rect2(160.0 / 1582.0, 70.0 / 2048.0, 1280.0 / 1582.0, 665.0 / 2048.0)
const BOY_FRACTION := Rect2(152.0 / 1582.0, 650.0 / 2048.0, 652.0 / 1582.0, 1318.0 / 2048.0)
const GIRL_FRACTION := Rect2(816.0 / 1582.0, 678.0 / 2048.0, 572.0 / 1582.0, 1304.0 / 2048.0)
const RIBBON_FRACTION := Rect2(110.0 / 1582.0, 1340.0 / 2048.0, 1360.0 / 1582.0, 370.0 / 2048.0)

const BOY_SHADOW_CENTER := Vector2(470.0 / 1582.0, 1922.0 / 2048.0)
const BOY_SHADOW_RADIUS := Vector2(270.0 / 1582.0, 46.0 / 2048.0)
const GIRL_SHADOW_CENTER := Vector2(1098.0 / 1582.0, 1925.0 / 2048.0)
const GIRL_SHADOW_RADIUS := Vector2(275.0 / 1582.0, 46.0 / 2048.0)
const SHADOW_COLOR := Color(0.30, 0.24, 0.16, 0.16)

@onready var _title_art: TextureRect = %TitleArt
@onready var _boy: ExplorerNode = %BoyExplorer
@onready var _girl: ExplorerNode = %GirlExplorer
@onready var _ribbon_art: TextureRect = %RibbonArt


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_layout_layers)
	_layout_layers()


func get_shown_rect() -> Rect2:
	return ImageFitting.fit(REFERENCE_SIZE, Rect2(Vector2.ZERO, size))


func get_title_art() -> TextureRect:
	return _title_art


func get_boy() -> ExplorerNode:
	return _boy


func get_girl() -> ExplorerNode:
	return _girl


func get_ribbon_art() -> TextureRect:
	return _ribbon_art


func _layout_layers() -> void:
	if _title_art == null:
		return
	var shown := get_shown_rect()
	_apply_rect(_title_art, ImageFitting.to_shown(TITLE_FRACTION, shown))
	_apply_rect(_boy, ImageFitting.to_shown(BOY_FRACTION, shown))
	_apply_rect(_girl, ImageFitting.to_shown(GIRL_FRACTION, shown))
	_apply_rect(_ribbon_art, ImageFitting.to_shown(RIBBON_FRACTION, shown))
	queue_redraw()


func _apply_rect(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size


func _draw() -> void:
	var shown := get_shown_rect()
	if shown.size.x <= 0.0 or shown.size.y <= 0.0:
		return
	_draw_soft_shadow(
		ImageFitting.fraction_to_point(BOY_SHADOW_CENTER, shown),
		BOY_SHADOW_RADIUS * shown.size
	)
	_draw_soft_shadow(
		ImageFitting.fraction_to_point(GIRL_SHADOW_CENTER, shown),
		GIRL_SHADOW_RADIUS * shown.size
	)


func _draw_soft_shadow(center: Vector2, radii: Vector2) -> void:
	const RINGS := 5
	for i in range(RINGS, 0, -1):
		var t := float(i) / float(RINGS)
		var alpha := SHADOW_COLOR.a * (1.0 - t * 0.72) / float(RINGS) * 2.2
		var col := Color(SHADOW_COLOR.r, SHADOW_COLOR.g, SHADOW_COLOR.b, alpha)
		_draw_ellipse(center, radii * t, col)


func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	const SEGMENTS := 28
	var points := PackedVector2Array()
	points.resize(SEGMENTS)
	for i in SEGMENTS:
		var angle := TAU * float(i) / float(SEGMENTS)
		points[i] = center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y)
	draw_colored_polygon(points, color)
