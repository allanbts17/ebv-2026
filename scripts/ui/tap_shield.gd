class_name TapShield
extends Control
## Capa transparente que absorbe los toques un instante después de cambiar de pantalla o de
## ejercicio: el segundo toque de un doble toque no debe caer sobre lo que acaba de aparecer.
## Debe ser el último hijo de su padre para quedar encima.

const DEFAULT_SECONDS := 0.4

## Invalida las esperas anteriores si se vuelve a activar.
var _generation: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func block_for(seconds: float = DEFAULT_SECONDS) -> void:
	_generation += 1
	var generation := _generation
	mouse_filter = Control.MOUSE_FILTER_STOP
	await get_tree().create_timer(seconds).timeout
	if generation == _generation:
		mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_blocking() -> bool:
	return mouse_filter == Control.MOUSE_FILTER_STOP
