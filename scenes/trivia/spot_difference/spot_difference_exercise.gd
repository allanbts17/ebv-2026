class_name SpotDifferenceExerciseView
extends SceneSearchExerciseView
## «Encuentra las diferencias» (GDD §12): la ilustración original y la modificada, una sobre otra
## en ventana vertical o lado a lado en ventana ancha. Las reglas son las de «Encuentra en la
## escena» sobre la modificada; la original es solo de consulta, y tocarla no cuenta como error.

@onready var _pair: BoxContainer = %Pair
## Rótulo e ilustración de cada versión.
@onready var _boxes: Array[BoxContainer] = [%OriginalBox, %ModifiedBox]
@onready var _original_image: TextureRect = %OriginalImage


func _ready() -> void:
	super()
	get_viewport().size_changed.connect(_arrange_pair)
	_arrange_pair()


func show_exercise(data: TriviaExerciseData) -> void:
	super(data)
	_original_image.texture = (data as SpotDifferenceExerciseData).original_image


func get_help_message() -> String:
	return "La zona con contorno azul es una diferencia. Tócala para marcarla."


func get_intro_message() -> String:
	return "Toca lo que cambió en «Busca aquí»."


func is_side_by_side() -> bool:
	return not _pair.vertical


func _progress_text() -> String:
	return "%d de %d diferencias" % [_progress.found_count(), _progress.total()]


## Con cinco diferencias cercanas, las etiquetas taparían lo que falta por comparar.
func _shows_found_names() -> bool:
	return false


## Una sobre otra sobra ancho y falta alto: el rótulo pasa a un lado de la ilustración.
func _arrange_pair() -> void:
	if not is_inside_tree():
		return
	var window_size := get_viewport_rect().size
	_pair.vertical = window_size.y >= window_size.x
	for box in _boxes:
		box.vertical = not _pair.vertical
