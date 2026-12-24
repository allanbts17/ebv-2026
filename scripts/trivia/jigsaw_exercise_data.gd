class_name JigsawExerciseData
extends TriviaExerciseData
## «Rompecabezas»: una ilustración dividida en `columns` × `rows` piezas. El recorte lo hace la
## vista, así que sirve cualquier imagen.

const MIN_SIDE := 2
const MAX_SIDE := 3

@export var puzzle_image: Texture2D
@export_range(2, 3) var columns: int = 2
@export_range(2, 3) var rows: int = 2


func get_format_name() -> String:
	return "Rompecabezas"


func get_piece_count() -> int:
	return columns * rows


func is_valid() -> bool:
	return super() and puzzle_image != null and columns >= MIN_SIDE and columns <= MAX_SIDE \
			and rows >= MIN_SIDE and rows <= MAX_SIDE
