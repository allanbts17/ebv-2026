class_name TitleLogo
extends Control
## Portada: la marca adaptada, los mismos rigs del diálogo y un lema de interfaz. Al tocar a Sofía o a
## Mateo, ríe con un rebote y destellos, y avisa para abrir «Diálogos».

signal explorer_greeted

const ExplorerNode = preload("res://scenes/title/explorer_rig.gd")
const REFERENCE_SIZE := Vector2(640.0, 860.0)

const TITLE_FRACTION := Rect2(12.0 / 640.0, 8.0 / 860.0, 616.0 / 640.0, 365.0 / 860.0)
const BOY_FRACTION := Rect2(72.0 / 640.0, 365.0 / 860.0, 220.0 / 640.0, 418.0 / 860.0)
const GIRL_FRACTION := Rect2(344.0 / 640.0, 365.0 / 860.0, 220.0 / 640.0, 418.0 / 860.0)
const RIBBON_FRACTION := Rect2(18.0 / 640.0, 762.0 / 860.0, 604.0 / 640.0, 96.0 / 860.0)

const BOY_SHADOW_CENTER := Vector2(182.0 / 640.0, 780.0 / 860.0)
const BOY_SHADOW_RADIUS := Vector2(104.0 / 640.0, 13.0 / 860.0)
const GIRL_SHADOW_CENTER := Vector2(454.0 / 640.0, 780.0 / 860.0)
const GIRL_SHADOW_RADIUS := Vector2(100.0 / 640.0, 13.0 / 860.0)
const SHADOW_COLOR := Color(0.30, 0.24, 0.16, 0.16)

## Lo que dura la reacción antes de avisar; con «Menos movimiento» se avisa enseguida.
const GREETING_SECONDS := 0.35

var _is_greeting := false

@onready var _title_art: TextureRect = %TitleArt
@onready var _boy: ExplorerNode = %BoyExplorer
@onready var _girl: ExplorerNode = %GirlExplorer
@onready var _ribbon_art: PanelContainer = %RibbonArt
@onready var _boy_button: Button = %MateoButton
@onready var _girl_button: Button = %SofiaButton


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boy_button.pressed.connect(_greet.bind(_boy))
	_girl_button.pressed.connect(_greet.bind(_girl))
	for button: Button in [_boy_button, _girl_button]:
		button.button_down.connect(AudioManager.play_sfx.bind(&"ui_tap"))
	resized.connect(_layout_layers)
	_layout_layers()


func get_shown_rect() -> Rect2:
	var shown := ImageFitting.fit(REFERENCE_SIZE, Rect2(Vector2.ZERO, size))
	var extra := minf(maxf(0.0, size.y - shown.size.y), 210.0)
	shown.position.y -= extra * 0.5
	shown.size.y += extra
	return shown


func get_title_art() -> TextureRect:
	return _title_art


func get_boy() -> ExplorerNode:
	return _boy


func get_girl() -> ExplorerNode:
	return _girl


func get_boy_button() -> Button:
	return _boy_button


func get_girl_button() -> Button:
	return _girl_button


func set_explorers_touchable(is_touchable: bool) -> void:
	_boy_button.visible = is_touchable
	_girl_button.visible = is_touchable


func _greet(explorer: ExplorerNode) -> void:
	if _is_greeting:
		return
	_is_greeting = true
	explorer.set_expression(&"risa")
	AudioManager.play_sfx(&"discovery_found")
	if JuiceFx.reduce_motion:
		explorer_greeted.emit()
		return
	JuiceFx.bounce(explorer, 0.08)
	JuiceFx.ripple(explorer, explorer.size / 2.0, JuiceFx.GOLD, 120.0)
	JuiceFx.burst_over(explorer, JuiceFx.GOLD, 16)
	# Ligado a la portada: si se abre otra pantalla antes, no avisa.
	var tween := create_tween()
	tween.tween_interval(GREETING_SECONDS)
	tween.tween_callback(explorer_greeted.emit)


func get_ribbon_art() -> PanelContainer:
	return _ribbon_art


func _layout_layers() -> void:
	if _title_art == null:
		return
	var shown := get_shown_rect()
	_apply_rect(_title_art, ImageFitting.to_shown(TITLE_FRACTION, shown))
	_apply_rect(_boy, ImageFitting.fit(_boy.base_texture.get_size(), ImageFitting.to_shown(BOY_FRACTION, shown)))
	_apply_rect(_girl, ImageFitting.fit(_girl.base_texture.get_size(), ImageFitting.to_shown(GIRL_FRACTION, shown)))
	_apply_rect(_boy_button, Rect2(_boy.position, _boy.size))
	_apply_rect(_girl_button, Rect2(_girl.position, _girl.size))
	var tag := _ribbon_art.get_node("Tagline") as Label
	tag.add_theme_font_size_override(&"font_size", maxi(18, roundi(34.0 * shown.size.x / REFERENCE_SIZE.x)))
	_apply_rect(_ribbon_art, ImageFitting.to_shown(RIBBON_FRACTION, shown))
	_ribbon_art.queue_redraw()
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
