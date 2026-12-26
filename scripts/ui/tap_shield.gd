class_name TapShield
extends Control
## Capa transparente que absorbe los toques un instante después de cambiar de pantalla o de
## reto: el segundo toque de un doble toque no debe caer sobre lo que acaba de aparecer.
## Debe ser el último hijo de su padre para quedar encima.

const DEFAULT_SECONDS := 0.4
const GROUP := &"tap_shield"

## Invalida las esperas anteriores si se vuelve a activar.
var _generation: int = 0


func _ready() -> void:
	add_to_group(GROUP)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func block_for(seconds: float = DEFAULT_SECONDS) -> void:
	_generation += 1
	var generation := _generation
	mouse_filter = Control.MOUSE_FILTER_STOP
	await get_tree().create_timer(seconds).timeout
	if generation == _generation:
		mouse_filter = Control.MOUSE_FILTER_IGNORE


## Alguna capa está absorbiendo los toques. Para quien los mira en `_input()`, antes que ella.
static func is_any_blocking(tree: SceneTree) -> bool:
	return tree.get_nodes_in_group(GROUP).any(func(shield: TapShield) -> bool: return shield.is_blocking())


func is_blocking() -> bool:
	return mouse_filter == Control.MOUSE_FILTER_STOP
