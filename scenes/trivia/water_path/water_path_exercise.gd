class_name WaterPathExerciseView
extends ClueExerciseView
## «Flujo de agua»: girar losetas hasta que el agua llegue a la meta. No hay errores: el agua
## muestra al instante hasta dónde llega. Tras varios giros sin resolverlo se ofrece ayuda.

const TURNS_BEFORE_HELP := 14
const TOP_SPACE := 74.0
const BOTTOM_SPACE := 86.0
const MAX_TILE := 150.0
## Del centro del pozo a la base de la meta.
const GOAL_OFFSET := Vector2(80, 34)

var _data: WaterPathExerciseData
var _board: WaterPathBoard
var _tiles: Array[PathTile] = []
## Vueltas acumuladas de cada loseta, para que la animación siempre gire hacia delante.
var _total_turns: Array[int] = []
var _turn_count: int = 0
var _hinted_cell: int = -1
var _bloom_tween: Tween

@onready var _stage: Control = %Stage
@onready var _ends: PathEnds = %Ends
@onready var _tile_layer: Control = %Tiles
@onready var _stream: WaterStream = %Stream
@onready var _goal: PathGoal = %Goal


func _ready() -> void:
	_stage.resized.connect(_layout)
	_stream.goal_reached.connect(_on_goal_reached)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as WaterPathExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	for tile in _tiles:
		_tile_layer.remove_child(tile)
		tile.queue_free()
	_tiles.clear()
	_total_turns.clear()
	_board = WaterPathBoard.new(_data)
	for cell in _board.tiles.size():
		var tile := PathTile.new(_board.tiles[cell], _board.rotations[cell])
		tile.accessibility_name = "Loseta %d" % (cell + 1)
		tile.pressed.connect(_on_tile_pressed.bind(cell))
		_tile_layer.add_child(tile)
		_tiles.append(tile)
		_total_turns.append(_board.rotations[cell])
	_turn_count = 0
	_hinted_cell = -1
	if _bloom_tween != null:
		_bloom_tween.kill()
	_goal.bloom = 0.0
	_goal.image = _data.goal_image
	_restart_clue_wait()
	_stream.show_board(_board)
	_layout()


func clear_marks() -> void:
	pass


func reveal_help() -> void:
	_mark_cell(_board.next_wrong_cell())


func offers_help() -> bool:
	return _turn_count >= TURNS_BEFORE_HELP


func get_help_message() -> String:
	return "Gira la loseta con contorno azul hasta que el agua siga su camino."


func get_intro_message() -> String:
	return "Toca una loseta para girarla y guía el agua hasta %s." % _data.goal_name


func get_board() -> WaterPathBoard:
	return _board


func _show_clue() -> void:
	_mark_cell(_board.next_wrong_cell())


func _on_tile_pressed(cell: int) -> void:
	if not _is_interactive or not _board.rotate_tile(cell):
		return
	_turn_count += 1
	_total_turns[cell] += 1
	_tiles[cell].turn(_total_turns[cell])
	_stream.refresh(cell)
	if _board.is_solved():
		_mark_cell(-1)
		answered.emit(true)
		return
	if _hinted_cell != -1 and _board.next_wrong_cell() != _hinted_cell:
		_mark_cell(-1)
		_restart_clue_wait()
	interacted.emit()


func _on_goal_reached() -> void:
	AudioManager.play_sfx(&"plant_bloom")
	JuiceFx.ripple(_goal, _ends.goal, Color("d8f3fc"), 70.0, 0.5)
	JuiceFx.burst(_goal, _goal.base - Vector2(0.0, PathGoal.IMAGE_SIZE / 2.0), JuiceFx.GOLD, 24)
	_bloom_tween = create_tween()
	_bloom_tween.tween_property(_goal, "bloom", 1.0, PathGoal.BLOOM_SECONDS)


func _mark_cell(marked: int) -> void:
	_hinted_cell = marked
	for cell in _tiles.size():
		HintOutline.mark(_tiles[cell], cell == marked)
	if marked != -1:
		_tiles[marked].move_to_front()


func _layout() -> void:
	if _tiles.is_empty():
		return
	var side := minf(minf(_stage.size.x / _board.columns, (_stage.size.y - TOP_SPACE - BOTTOM_SPACE) / _board.rows), MAX_TILE)
	var grid := Vector2(side * _board.columns, side * _board.rows)
	var spare := _stage.size.y - TOP_SPACE - BOTTOM_SPACE - grid.y
	var origin := Vector2((_stage.size.x - grid.x) / 2.0, TOP_SPACE + spare / 2.0)
	for cell in _tiles.size():
		_tiles[cell].size = Vector2.ONE * side
		_tiles[cell].position = origin + Vector2(cell % _board.columns, cell / _board.columns) * side
	_ends.spring = origin + Vector2((_data.start_column + 0.5) * side, -34.0)
	_ends.goal = origin + Vector2((_data.goal_column + 0.5) * side, grid.y + 40.0)
	_ends.tile_side = side
	_ends.queue_redraw()
	# En la última columna la meta va a la izquierda para no salirse del área.
	var goal_side := -1.0 if _data.goal_column == _data.columns - 1 else 1.0
	_goal.base = _ends.goal + GOAL_OFFSET * Vector2(goal_side, 1.0)
	_stream.place(origin, side, _ends.spring + Vector2(0, -6), _ends.goal)
