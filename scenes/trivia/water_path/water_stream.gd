class_name WaterStream
extends Control
## Agua de «Flujo de agua»: nace en el manantial, avanza loseta por loseta y llega a la meta. Va sobre
## las losetas, que solo dibujan el canal seco. Es decorativa: el resultado lo decide WaterPathBoard.

## El agua llegó a la meta.
signal goal_reached

const SHADER: Shader = preload("res://scenes/trivia/water_path/water_flow.gdshader")
## Segundos que tarda en cruzar una loseta recta.
const FILL_SECONDS := 0.13
const DRY_SECONDS := 0.25
## Medio ancho del agua, en losetas.
const HALF_WIDTH := 0.14
## Losetas detrás del frente en que se ve la espuma; igual que `front_range` en el shader.
const FRONT_RANGE := 0.4
const STEPS := 14
const POOL_STEPS := 32
const SPRING_RADIUS := 32.0
const GOAL_RADIUS := 26.0
const DIRECTIONS: Dictionary[int, Vector2] = {
	WaterPathBoard.TOP: Vector2.UP,
	WaterPathBoard.RIGHT: Vector2.RIGHT,
	WaterPathBoard.BOTTOM: Vector2.DOWN,
	WaterPathBoard.LEFT: Vector2.LEFT,
}


## Agua dentro de una loseta.
class Reach:
	var cell: int
	var entry: int
	var openings: int
	var is_tee: bool
	## Distancia desde el manantial, en losetas, para que las ondas sigan de una loseta a otra.
	var start: float
	var length: float
	## Parte ya recorrida (0 a 1).
	var fill: float = 0.0
	## Segundos que faltan para entrar: la loseta termina antes de girar.
	var delay: float = 0.0
	var alpha: float = 1.0
	## Salidas por las que el agua sigue; en las demás se detiene.
	var open_exits: int = 0


var _board: WaterPathBoard
## Losetas con agua, en el orden en que les llega.
var _reaches: Dictionary[int, Reach] = {}
## Agua de las losetas que quedaron cortadas, mientras se seca.
var _drying: Array[Reach] = []
## Parte llena del tramo final, de la última loseta a la meta.
var _outlet: float = 0.0
var _origin := Vector2.ZERO
var _side: float = 0.0
var _spring := Vector2.ZERO
var _goal := Vector2.ZERO
var _bubbles := _make_drops(7, 0.7, 55.0)
var _spray := _make_drops(16, 0.35, 90.0)
## Suena mientras el agua avanza.
var _sound := AudioStreamPlayer.new()
var _splash := _make_drops(14, 0.55, 110.0)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var water := ShaderMaterial.new()
	water.shader = SHADER
	water.set_shader_parameter("front_range", FRONT_RANGE)
	material = water
	for drops: CPUParticles2D in [_bubbles, _spray, _splash]:
		add_child(drops)
	_bubbles.emitting = true
	_sound.bus = &"SFX"
	add_child(_sound)


func show_board(board: WaterPathBoard) -> void:
	_board = board
	_reaches.clear()
	_drying.clear()
	_outlet = 0.0
	_spray.emitting = false
	_splash.emitting = false
	refresh()


func place(origin: Vector2, side: float, spring: Vector2, goal: Vector2) -> void:
	_origin = origin
	_side = side
	_spring = spring
	_goal = goal
	_bubbles.position = spring
	_splash.position = goal
	queue_redraw()


## Sigue los giros del tablero. El agua de `turned_cell` se corta y vuelve a entrar al acabar el giro.
func refresh(turned_cell: int = -1) -> void:
	var flow := _board.get_flow()
	var previous := _reaches
	_reaches = {}
	for cell in flow:
		var kept: Reach = previous.get(cell)
		if cell == turned_cell or kept == null or kept.entry != flow[cell] or kept.openings != _board.get_openings(cell):
			_reaches[cell] = _make_reach(cell, flow[cell])
			if cell == turned_cell:
				_reaches[cell].delay = PathTile.TURN_SECONDS
		else:
			_reaches[cell] = kept
	for cell in previous:
		if cell != turned_cell and previous[cell].fill > 0.0 and _reaches.get(cell) != previous[cell]:
			_drying.append(previous[cell])
	for cell in _reaches:
		_reaches[cell].open_exits = _find_open_exits(cell)
	queue_redraw()


## El agua terminó de avanzar por todas las losetas conectadas.
func is_settled() -> bool:
	return _reaches.values().all(func(reach: Reach) -> bool: return reach.fill >= 1.0) \
			and (_outlet >= 1.0 or not _board.is_solved())


func has_reached(cell: int) -> bool:
	return _reaches.has(cell) and _reaches[cell].fill >= 1.0


func _make_reach(cell: int, entry: int) -> Reach:
	var reach := Reach.new()
	reach.cell = cell
	reach.entry = entry
	reach.openings = _board.get_openings(cell)
	reach.is_tee = _board.tiles[cell] == WaterPathBoard.Tile.TEE
	reach.length = PI / 4.0 if _board.tiles[cell] == WaterPathBoard.Tile.CURVE else 1.0
	var source: Reach = _reaches.get(_board.get_neighbor(cell, entry))
	reach.start = source.start + source.length if source != null else 0.0
	return reach


func _find_open_exits(cell: int) -> int:
	var exits := 0
	for side in WaterPathBoard.SIDES:
		if _reaches[cell].openings & side == 0:
			continue
		var neighbor := _board.get_neighbor(cell, side)
		var leads_to_goal := cell == _board.goal_cell and side == WaterPathBoard.BOTTOM
		if leads_to_goal or (_reaches.has(neighbor) and _reaches[neighbor].openings & WaterPathBoard.opposite(side) != 0):
			exits |= side
	return exits


# --- Avance --------------------------------------------------------------------

func _process(delta: float) -> void:
	if _board == null:
		return
	var head: Reach = null
	for cell in _reaches:
		var reach := _reaches[cell]
		if reach.fill >= 1.0:
			continue
		reach.delay -= delta
		var source: Reach = _reaches.get(_board.get_neighbor(cell, reach.entry))
		if reach.delay > 0.0 or (source != null and source.fill < 1.0):
			continue
		reach.fill = minf(reach.fill + delta / (FILL_SECONDS * reach.length), 1.0)
		head = reach
	if _outlet < 1.0 and _board.is_solved() and has_reached(_board.goal_cell):
		_outlet = minf(_outlet + delta / FILL_SECONDS, 1.0)
		queue_redraw()
		if _outlet >= 1.0:
			_splash.emitting = true
			goal_reached.emit()
	_spray.emitting = head != null
	_play_flow(head != null)
	if head != null:
		_spray.position = _head_point(head)
	if head != null or not _drying.is_empty():
		queue_redraw()
	for reach in _drying:
		reach.alpha -= delta / DRY_SECONDS
	_drying = _drying.filter(func(reach: Reach) -> bool: return reach.alpha > 0.0)


func _play_flow(is_flowing: bool) -> void:
	if _sound.stream == null:
		_sound.stream = AudioManager.get_loop(&"water_flow")
	if _sound.stream != null and _sound.playing != is_flowing:
		_sound.playing = is_flowing


## La pausa detiene el reto con `process_mode`.
func _notification(what: int) -> void:
	if what == NOTIFICATION_DISABLED:
		_sound.stream_paused = true
	elif what == NOTIFICATION_ENABLED:
		_sound.stream_paused = false


func _head_point(reach: Reach) -> Vector2:
	var exits := _exits_of(reach)
	if reach.is_tee and reach.fill < 0.5:
		return _edge_point(reach.cell, reach.entry).lerp(_center(reach.cell), reach.fill * 2.0)
	if reach.is_tee:
		return _center(reach.cell).lerp(_edge_point(reach.cell, exits[0]), reach.fill * 2.0 - 1.0)
	return _path_point(reach.cell, reach.entry, exits[0], reach.fill)


# --- Dibujo --------------------------------------------------------------------

func _draw() -> void:
	if _board == null or _side <= 0.0:
		return
	_draw_pool(_spring, SPRING_RADIUS)
	var inlet_end := _edge_point(_board.start_cell, WaterPathBoard.TOP)
	var inlet_length := _spring.distance_to(inlet_end) / _side
	_draw_strip(_line(_spring, inlet_end), -inlet_length, inlet_length, INF if not _reaches.is_empty() else 0.0, 1.0)
	for reach: Reach in _drying + _reaches.values():
		_draw_reach(reach)
	if _outlet <= 0.0:
		return
	var last := _reaches[_board.goal_cell]
	var outlet_start := _edge_point(_board.goal_cell, WaterPathBoard.BOTTOM)
	var outlet_length := outlet_start.distance_to(_goal) / _side
	_draw_pool(_goal, GOAL_RADIUS * _outlet)
	_draw_strip(_line(outlet_start, outlet_start.lerp(_goal, _outlet)), last.start + last.length,
			outlet_length * _outlet, INF, 1.0)


func _draw_reach(reach: Reach) -> void:
	if reach.fill <= 0.0:
		return
	if not reach.is_tee:
		var exit := _exits_of(reach)[0]
		var points := PackedVector2Array()
		for step in STEPS + 1:
			points.append(_path_point(reach.cell, reach.entry, exit, reach.fill * step / STEPS))
		_draw_strip(points, reach.start, reach.length * reach.fill, _front_gap(reach, exit), reach.alpha)
		return
	var center := _center(reach.cell)
	var first := minf(reach.fill * 2.0, 1.0)
	_draw_strip(_line(_edge_point(reach.cell, reach.entry), _edge_point(reach.cell, reach.entry).lerp(center, first)),
			reach.start, 0.5 * first, 0.0 if first < 1.0 else INF, reach.alpha, center)
	if first < 1.0:
		return
	var second := reach.fill * 2.0 - 1.0
	for exit in _exits_of(reach):
		_draw_strip(_line(center, center.lerp(_edge_point(reach.cell, exit), second)),
				reach.start + 0.5, 0.5 * second, _front_gap(reach, exit), reach.alpha, center)


## Distancia del final dibujado al frente: 0 si el agua acaba ahí, infinita si sigue de largo.
func _front_gap(reach: Reach, exit: int) -> float:
	return INF if reach.fill >= 1.0 and reach.open_exits & exit != 0 else 0.0


## Franja de agua a lo largo de `points`. Cerca de `junction` no hay orilla, para que los brazos de una
## loseta en T se unan sin rayas.
func _draw_strip(points: PackedVector2Array, start: float, length: float, front_gap: float, alpha: float,
		junction := Vector2.INF) -> void:
	if length <= 0.001:
		return
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var last := points.size() - 1
	for index in points.size():
		var along := points[mini(index + 1, last)] - points[maxi(index - 1, 0)]
		var half := along.normalized().orthogonal() * HALF_WIDTH * _side
		var distance := length * index / last
		var front := clampf((length - distance + front_gap) / FRONT_RANGE, 0.0, 1.0)
		var shore := 1.0
		if junction != Vector2.INF:
			shore = smoothstep(HALF_WIDTH * 0.8, HALF_WIDTH * 1.4, points[index].distance_to(junction) / _side)
		for bank: float in [-1.0, 1.0]:
			vertices.append(points[index] + half * bank)
			uvs.append(Vector2(start + distance, bank))
			colors.append(Color(shore, front, 0.0, alpha))
		if index < last:
			var corner := index * 2
			indices.append_array([corner, corner + 1, corner + 2, corner + 1, corner + 3, corner + 2])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, vertices, colors, uvs)


func _draw_pool(center: Vector2, radius: float) -> void:
	var vertices := PackedVector2Array([center])
	var uvs := PackedVector2Array([Vector2.ZERO])
	var indices := PackedInt32Array()
	for step in POOL_STEPS:
		# Un poco más que el círculo: el borde lo recorta el shader.
		var corner := Vector2.from_angle(TAU * step / POOL_STEPS) * 1.02
		vertices.append(center + corner * radius)
		uvs.append(corner)
		indices.append_array([0, step + 1, (step + 1) % POOL_STEPS + 1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, vertices,
			PackedColorArray([Color(0.0, 1.0, 1.0, 1.0)]), uvs)


func _exits_of(reach: Reach) -> Array[int]:
	return WaterPathBoard.SIDES.filter(func(side: int) -> bool: return side != reach.entry and reach.openings & side != 0)


func _center(cell: int) -> Vector2:
	return _origin + Vector2(cell % _board.columns + 0.5, cell / _board.columns + 0.5) * _side


func _edge_point(cell: int, side: int) -> Vector2:
	return _center(cell) + DIRECTIONS[side] * _side / 2.0


## Punto del canal entre dos lados: recto si son opuestos o un cuarto de círculo si son vecinos.
func _path_point(cell: int, from: int, to: int, part: float) -> Vector2:
	if to == WaterPathBoard.opposite(from):
		return _edge_point(cell, from).lerp(_edge_point(cell, to), part)
	var reach := _side / 2.0
	var corner := _center(cell) + (DIRECTIONS[from] + DIRECTIONS[to]) * reach
	var angle := part * PI / 2.0
	return corner - (DIRECTIONS[to] * cos(angle) + DIRECTIONS[from] * sin(angle)) * reach


func _line(from: Vector2, to: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for step in STEPS + 1:
		points.append(from.lerp(to, float(step) / STEPS))
	return points


## Gotas que saltan hacia arriba y caen.
static func _make_drops(amount: int, lifetime: float, speed: float) -> CPUParticles2D:
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	fade.set_offset(0, 0.6)
	var dot := GradientTexture2D.new()
	dot.gradient = fade
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 16
	dot.height = 16
	var drops := CPUParticles2D.new()
	drops.emitting = false
	drops.local_coords = false
	drops.texture = dot
	drops.amount = amount
	drops.lifetime = lifetime
	drops.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	drops.emission_sphere_radius = 9.0
	drops.direction = Vector2.UP
	drops.spread = 60.0
	drops.gravity = Vector2(0.0, 320.0)
	drops.initial_velocity_min = speed * 0.4
	drops.initial_velocity_max = speed
	drops.scale_amount_min = 0.25
	drops.scale_amount_max = 0.6
	drops.color = Color("d8f3fc")
	return drops
