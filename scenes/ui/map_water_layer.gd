class_name MapWaterLayer
extends ColorRect
## Agua animada de los mapas con río o laguna (`map_water.gdshader`). `ImageBoard` la crea en los
## tableros con `map_frame`, la ajusta al rectángulo visible de la ilustración y la deja debajo
## del cielo, de los guías y de los medallones. Solo se ve si el mapa tiene máscara de agua
## (`WATER_MASKS`). Lleva también el ritmo del agua del paisaje lateral (`add_landscape`), para que
## la corriente cruce la unión. Con «Menos movimiento» el agua se queda quieta.

const SHADER = preload("res://scenes/ui/map_water.gdshader")
## Máscara de cada mapa, alineada píxel a píxel: R, ríos y lagunas; G, cascadas y espuma.
const WATER_MASKS: Dictionary[String, String] = {
	"mapa-valle-aguas.webp": "res://assets/mapa/ambiente/mascara-agua-valle.webp",
	"mapa-oasis-escondido.webp": "res://assets/mapa/ambiente/mascara-agua-oasis.webp",
}
## Lo mismo para cada panorama (`tools/generar_panoramas.py`).
const PANORAMA_MASKS: Dictionary[String, String] = {
	"mapa-valle-aguas.webp": "res://assets/mapa/panoramas/mascara-agua-valle.webp",
	"mapa-oasis-escondido.webp": "res://assets/mapa/panoramas/mascara-agua-oasis.webp",
}

var _material: ShaderMaterial
## Paisajes laterales que siguen el mismo ritmo.
var _landscapes: Array[ShaderMaterial] = []
var _mask: Texture2D
var _phase: float = 0.0


func _init() -> void:
	name = "MapWater"
	color = Color.WHITE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	material = _material
	visible = false


## Máscara de agua de una ilustración; nula si no tiene agua animada.
static func mask_for(map: Texture2D) -> Texture2D:
	if map == null:
		return null
	return _load_mask(WATER_MASKS, map)


## Máscara de agua del panorama de un mapa; nula si no tiene agua animada.
static func panorama_mask_for(panorama: Texture2D) -> Texture2D:
	if panorama == null:
		return null
	return _load_mask(PANORAMA_MASKS, panorama)


## Las máscaras se cargan con su mapa, no al arrancar el juego.
static func _load_mask(masks: Dictionary[String, String], map: Texture2D) -> Texture2D:
	var path: String = masks.get(map.resource_path.get_file(), "")
	return null if path.is_empty() else load(path) as Texture2D


## Mueve también el agua de un paisaje lateral (`map_extension.gdshader`).
func add_landscape(landscape: ShaderMaterial) -> void:
	if landscape not in _landscapes:
		_landscapes.append(landscape)
	landscape.set_shader_parameter("phase", _phase)


## Usa la máscara de `map`; sin máscara, la capa se oculta.
func set_map(map: Texture2D) -> void:
	_mask = mask_for(map)
	visible = _mask != null
	set_process(visible)
	if _mask == null:
		return
	_material.set_shader_parameter("map_texture", map)
	_material.set_shader_parameter("water_mask", _mask)
	_material.set_shader_parameter("map_pixels", map.get_size())
	_material.set_shader_parameter("phase", _phase)


## Fracciones del ancho entre las que el mapa aparece sobre su panorama (`ImageBoard.get_seam_fade`).
func set_edge_fade(fade: Vector2) -> void:
	_material.set_shader_parameter("edge_fade", fade)


func get_mask() -> Texture2D:
	return _mask


## Segundos de animación del agua.
func get_phase() -> float:
	return _phase


## Quieta con «Menos movimiento».
func is_still() -> bool:
	return JuiceFx.reduce_motion


func _process(delta: float) -> void:
	if JuiceFx.reduce_motion:
		return
	_phase += delta
	_material.set_shader_parameter("phase", _phase)
	for landscape in _landscapes:
		landscape.set_shader_parameter("phase", _phase)
