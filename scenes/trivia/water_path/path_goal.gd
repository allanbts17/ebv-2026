class_name PathGoal
extends Control
## Meta de «Flujo de agua»: un dibujo o, si no lo hay, un árbol seco que echa hojas y flores cuando
## llega el agua. Va por delante de las losetas y del agua, porque la copa sobresale al florecer.

const TRUNK: Texture2D = preload("res://assets/trivias/metas/arbol_tronco.svg")
const LEAVES: Array[Texture2D] = [
	preload("res://assets/trivias/metas/arbol_hojas_1.svg"),
	preload("res://assets/trivias/metas/arbol_hojas_2.svg"),
	preload("res://assets/trivias/metas/arbol_hojas_3.svg"),
]
const FLOWER: Texture2D = preload("res://assets/trivias/metas/arbol_flor.svg")
const BLOOM_SECONDS := 1.2
const IMAGE_SIZE := 88.0
## Tamaño del árbol y punto del suelo dentro de su dibujo.
const TREE_SIZE := Vector2(120, 130)
const TREE_BASE := Vector2(60, 125)
## La meta se ve apagada hasta que llega el agua.
const DIM := Color(0.72, 0.66, 0.58)
const BACK_SHADE := Color(0.76, 0.84, 0.78)
## Parte del avance que tarda en brotar cada copa y cada flor.
const LEAF_SPAN := 0.4
const FLOWER_SPAN := 0.25
## Copas, de atrás hacia delante: x, y y lado en el dibujo del árbol, y momento en que brotan.
const CROWNS: Array[Vector4] = [
	Vector4(44, 38, 54, 0.12), Vector4(80, 40, 54, 0.16), Vector4(62, 28, 54, 0.24),
	Vector4(27, 60, 50, 0.0), Vector4(95, 61, 50, 0.04), Vector4(46, 58, 50, 0.2),
	Vector4(76, 60, 52, 0.26), Vector4(61, 45, 52, 0.32),
]
## Las primeras copas quedan detrás de las ramas.
const BACK_CROWNS := 3
## Flores: x, y, lado y momento en que se abren.
const FLOWERS: Array[Vector4] = [
	Vector4(22, 56, 13, 0.5), Vector4(98, 55, 13, 0.54), Vector4(42, 33, 12, 0.58),
	Vector4(63, 21, 13, 0.62), Vector4(83, 36, 13, 0.6), Vector4(50, 56, 14, 0.66),
	Vector4(74, 62, 14, 0.7), Vector4(62, 42, 13, 0.75), Vector4(33, 68, 11, 0.68),
	Vector4(91, 69, 11, 0.72),
]

## Punto del suelo en que se apoya.
var base := Vector2.ZERO:
	set(value):
		base = value
		queue_redraw()
var image: Texture2D:
	set(value):
		image = value
		queue_redraw()
## Parte de la meta que ya cobró vida (0 a 1), a ritmo constante: cada pieza suaviza su aparición.
var bloom: float = 0.0:
	set(value):
		bloom = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _draw() -> void:
	if image != null:
		var side := IMAGE_SIZE * (1.0 + 0.1 * _grow(0.0, 0.6))
		draw_texture_rect(image, Rect2(base - Vector2(side / 2.0, side), Vector2.ONE * side), false, DIM.lerp(Color.WHITE, minf(bloom / 0.6, 1.0)))
		return
	for index in BACK_CROWNS:
		_draw_crown(index, BACK_SHADE)
	draw_texture_rect(TRUNK, Rect2(base - TREE_BASE, TREE_SIZE), false, DIM.lerp(Color.WHITE, minf(bloom / 0.4, 1.0)))
	for index in range(BACK_CROWNS, CROWNS.size()):
		_draw_crown(index, Color.WHITE)
	for flower in FLOWERS:
		_draw_piece(FLOWER, flower, _grow(flower.w, FLOWER_SPAN), Color.WHITE)


func _draw_crown(index: int, shade: Color) -> void:
	var crown := CROWNS[index]
	_draw_piece(LEAVES[index % LEAVES.size()], crown, _grow(crown.w, LEAF_SPAN), shade)


## Dibuja una pieza que crece desde su centro, donde está la rama.
func _draw_piece(texture: Texture2D, place: Vector4, growth: float, shade: Color) -> void:
	if growth <= 0.0:
		return
	var side := place.z * growth
	var center := base - TREE_BASE + Vector2(place.x, place.y)
	draw_texture_rect(texture, Rect2(center - Vector2.ONE * side / 2.0, Vector2.ONE * side), false, shade)


## Tamaño de una pieza que empieza a brotar en `start`: se pasa un poco y se asienta en 1.
func _grow(start: float, span: float) -> float:
	var part := clampf((bloom - start) / span, 0.0, 1.0)
	return Tween.interpolate_value(0.0, 1.0, part, 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
