class_name MapAmbientLayer
extends Control
## Cielo de los mapas: nubes que derivan despacio, con su sombra sobre el terreno, y de vez en
## cuando un ave o una bandada pequeña que cruza en diagonal. Es solo decorativa: no recibe
## toques y la dibuja `_draw()`. `ImageBoard` la crea en los tableros con `map_frame`, del tamaño
## del tablero y debajo de medallones y etiquetas. Con «Menos movimiento» las nubes se quedan
## quietas y no salen aves. En pantalla ancha, `MapAmbientMirror` pinta este mismo cielo sobre el
## paisaje lateral.

const CLOUD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/mapa/ambiente/nube-1.webp"),
	preload("res://assets/mapa/ambiente/nube-2.webp"),
	preload("res://assets/mapa/ambiente/nube-3.webp"),
	preload("res://assets/mapa/ambiente/nube-4.webp"),
]
## Cuatro fotogramas cuadrados en fila; el ave mira hacia +X.
const BIRD_SHEET: Texture2D = preload("res://assets/mapa/ambiente/ave-vuelo.webp")
const BIRD_FRAMES := 4
const BIRD_FPS := 8.0
## Medidas y velocidades en unidades del mapa de 720 de ancho; se escalan con la ilustración.
const REFERENCE_WIDTH := 720.0
const CLOUD_COUNT := 5
const CLOUD_MAX := 10
const CLOUD_SCALE := Vector2(0.55, 1.0)
const CLOUD_SPEED := Vector2(5.0, 12.0)
const CLOUD_ALPHA := Vector2(0.35, 0.65)
const SHADOW_COLOR := Color(0.32, 0.2, 0.1)
const SHADOW_ALPHA := Vector2(0.08, 0.12)
const SHADOW_OFFSET := Vector2(26.0, 34.0)
const BIRD_SIZE := 52.0
const BIRD_SPEED := Vector2(80.0, 110.0)
const BIRD_SPACING := 34.0
const BIRD_HEADING_DEGREES := Vector2(12.0, 30.0)
const BIRD_SHADOW_OFFSET := Vector2(12.0, 18.0)
const BIRD_SHADOW_ALPHA := 0.1
const FIRST_FLOCK_DELAY := Vector2(2.0, 4.0)
const FLOCK_DELAY := Vector2(7.0, 16.0)


class Cloud:
	var texture: Texture2D
	## Centro en fracciones del cielo; en x puede salir de 0–1 mientras entra o sale.
	var fraction: Vector2
	var scale: float
	var speed: float
	var alpha: float
	var shadow_alpha: float


class Bird:
	var position: Vector2
	var velocity: Vector2
	var size: float
	## Desfase del aleteo, en fracciones del ciclo.
	var phase: float


## Con el paisaje lateral a todo el ancho, el cielo llega hasta los bordes de la ventana.
var reaches_window: bool = false:
	set(value):
		reaches_window = value
		queue_redraw()

var _map_rect := Rect2()
var _clouds: Array[Cloud] = []
var _birds: Array[Bird] = []
var _wind: float = 1.0
var _flock_timer: float = 0.0
var _time: float = 0.0
var _still: bool = false
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	name = "MapAmbient"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	_rng.randomize()
	_wind = 1.0 if _rng.randf() < 0.5 else -1.0
	_flock_timer = _rng.randf_range(FIRST_FLOCK_DELAY.x, FIRST_FLOCK_DELAY.y)


## Rectángulo visible de la ilustración, en coordenadas locales. Lo actualiza `ImageBoard`.
func set_map_rect(rect: Rect2) -> void:
	if rect != _map_rect:
		_map_rect = rect
		queue_redraw()


## Zona del cielo: la ilustración visible y, en pantalla ancha, hasta los bordes de la ventana.
func get_sky_rect() -> Rect2:
	var area := _map_rect if _map_rect.has_area() else Rect2(Vector2.ZERO, size)
	if reaches_window and is_inside_tree():
		var left := -get_global_rect().position.x
		var right := left + get_viewport_rect().size.x
		var start := minf(left, area.position.x)
		area = Rect2(start, area.position.y, maxf(right, area.end.x) - start, area.size.y)
	return area


func get_cloud_count() -> int:
	return _clouds.size()


func get_bird_count() -> int:
	return _birds.size()


## Centros de las nubes en coordenadas locales.
func get_cloud_centers() -> PackedVector2Array:
	var sky := get_sky_rect()
	var centers := PackedVector2Array()
	for cloud in _clouds:
		centers.append(sky.position + cloud.fraction * sky.size)
	return centers


func get_seconds_to_next_flock() -> float:
	return _flock_timer


## Quieta con «Menos movimiento».
func is_still() -> bool:
	return _still


func _process(delta: float) -> void:
	_ensure_clouds(get_sky_rect())
	if JuiceFx.reduce_motion != _still:
		_still = JuiceFx.reduce_motion
		if _still:
			_birds.clear()
		queue_redraw()
	if not _still:
		advance(delta)


## Avanza el cielo `delta` segundos: deriva de nubes, vuelo de aves y aparición de bandadas.
func advance(delta: float) -> void:
	var sky := get_sky_rect()
	if not sky.has_area():
		return
	_ensure_clouds(sky)
	_time += delta
	var unit := _unit()
	for cloud in _clouds:
		cloud.fraction.x += _wind * cloud.speed * unit * delta / sky.size.x
		var half := _cloud_size(cloud, unit).x * 0.5 / sky.size.x
		var gone := cloud.fraction.x - half > 1.0 if _wind > 0.0 else cloud.fraction.x + half < 0.0
		if gone:
			_shape_cloud(cloud)
			half = _cloud_size(cloud, unit).x * 0.5 / sky.size.x
			cloud.fraction.x = -half if _wind > 0.0 else 1.0 + half
	var bounds := sky.grow((BIRD_SIZE + BIRD_SPACING * 3.0) * unit)
	for bird in _birds:
		bird.position += bird.velocity * delta
	_birds = _birds.filter(func(bird: Bird) -> bool: return bounds.has_point(bird.position))
	_flock_timer -= delta
	if _flock_timer <= 0.0:
		launch_flock()
		_flock_timer = _rng.randf_range(FLOCK_DELAY.x, FLOCK_DELAY.y)
	queue_redraw()


## Una, dos o tres aves que entran por un lado y cruzan en diagonal, en formación escalonada.
func launch_flock(count: int = 0) -> void:
	var sky := get_sky_rect()
	if not sky.has_area() or _still:
		return
	if count <= 0:
		var roll := _rng.randf()
		count = 1 if roll < 0.35 else (2 if roll < 0.7 else 3)
	var unit := _unit()
	var from_left := _rng.randf() < 0.5
	var height := _rng.randf_range(0.2, 0.8)
	# Desde abajo suben y desde arriba bajan, para cruzar el mapa sin salirse pronto.
	var heading := deg_to_rad(_rng.randf_range(BIRD_HEADING_DEGREES.x, BIRD_HEADING_DEGREES.y))
	var direction := Vector2.from_angle(-heading if height > 0.5 else heading)
	if not from_left:
		direction.x = -direction.x
	var bird_size := BIRD_SIZE * unit * _rng.randf_range(0.85, 1.1)
	var start := Vector2(sky.position.x - bird_size if from_left else sky.end.x + bird_size,
			sky.position.y + height * sky.size.y)
	var speed := _rng.randf_range(BIRD_SPEED.x, BIRD_SPEED.y) * unit
	var side := Vector2(-direction.y, direction.x)
	var spacing := BIRD_SPACING * unit
	var phase := _rng.randf()
	for index in count:
		var rank := floorf((index + 1) / 2.0)
		var wing := 1.0 if index % 2 == 1 else -1.0
		var bird := Bird.new()
		bird.position = start - direction * spacing * rank + side * wing * spacing * rank * 0.9
		bird.velocity = direction * speed
		bird.size = bird_size
		bird.phase = fposmod(phase + index * 0.3 + _rng.randf_range(-0.08, 0.08), 1.0)
		_birds.append(bird)
	queue_redraw()


func _draw() -> void:
	draw_scene(self, Vector2.ZERO)


## Pinta el cielo en `canvas` (durante su `_draw`), desplazado `offset` desde este control. Con
## `cloud_clip`, nubes y sombras se recortan a ese rectángulo de `canvas` por geometría: así el
## borde coincide al píxel con el recorte del tablero y lo translúcido no se pinta dos veces.
func draw_scene(canvas: CanvasItem, offset: Vector2, cloud_clip := Rect2()) -> void:
	var sky := get_sky_rect()
	if not sky.has_area():
		return
	var unit := _unit()
	for cloud in _clouds:
		var rect := _cloud_rect(cloud, sky, unit)
		rect.position += offset + SHADOW_OFFSET * unit * cloud.scale
		_draw_cloud(canvas, cloud.texture, rect, Color(SHADOW_COLOR, cloud.shadow_alpha), cloud_clip)
	for bird in _birds:
		_draw_bird(canvas, bird, offset + BIRD_SHADOW_OFFSET * unit, Color(SHADOW_COLOR, BIRD_SHADOW_ALPHA), 0.8)
	for bird in _birds:
		_draw_bird(canvas, bird, offset, Color.WHITE, 1.0)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	for cloud in _clouds:
		var rect := _cloud_rect(cloud, sky, unit)
		rect.position += offset
		_draw_cloud(canvas, cloud.texture, rect, Color(1, 1, 1, cloud.alpha), cloud_clip)


func _draw_cloud(canvas: CanvasItem, texture: Texture2D, rect: Rect2, tint: Color, clip: Rect2) -> void:
	if not clip.has_area():
		canvas.draw_texture_rect(texture, rect, false, tint)
		return
	var part := rect.intersection(clip)
	if not part.has_area():
		return
	var scale_to_texture := texture.get_size() / rect.size
	var source := Rect2((part.position - rect.position) * scale_to_texture, part.size * scale_to_texture)
	canvas.draw_texture_rect_region(texture, part, source, tint)


func _draw_bird(canvas: CanvasItem, bird: Bird, offset: Vector2, tint: Color, scale_factor: float) -> void:
	var frame_width := BIRD_SHEET.get_width() / float(BIRD_FRAMES)
	var frame := posmod(floori(_time * BIRD_FPS + bird.phase * BIRD_FRAMES), BIRD_FRAMES)
	canvas.draw_set_transform(bird.position + offset, bird.velocity.angle(), Vector2.ONE * scale_factor)
	var half := bird.size * 0.5
	canvas.draw_texture_rect_region(BIRD_SHEET, Rect2(-half, -half, bird.size, bird.size),
			Rect2(frame * frame_width, 0.0, frame_width, BIRD_SHEET.get_height()), tint)


## Escala de la ilustración respecto del mapa de referencia.
func _unit() -> float:
	var width := _map_rect.size.x if _map_rect.has_area() else size.x
	return clampf(width / REFERENCE_WIDTH, 0.4, 2.0)


func _cloud_size(cloud: Cloud, unit: float) -> Vector2:
	return cloud.texture.get_size() * cloud.scale * unit


func _cloud_rect(cloud: Cloud, sky: Rect2, unit: float) -> Rect2:
	var cloud_size := _cloud_size(cloud, unit)
	return Rect2(sky.position + cloud.fraction * sky.size - cloud_size * 0.5, cloud_size)


## Unas cinco nubes sobre el mapa; más si el cielo se extiende a los lados.
func _ensure_clouds(sky: Rect2) -> void:
	if not sky.has_area():
		return
	var map_width := _map_rect.size.x if _map_rect.has_area() else sky.size.x
	var target := clampi(roundi(CLOUD_COUNT * sky.size.x / maxf(map_width, 1.0)), CLOUD_COUNT, CLOUD_MAX)
	if _clouds.is_empty():
		# Repartidas a lo ancho, cada una en su franja de altura, sin formar una escalera.
		var bands: Array[int] = []
		for index in target:
			bands.append(index)
		for index in range(target - 1, 0, -1):
			var other := _rng.randi_range(0, index)
			var swap := bands[index]
			bands[index] = bands[other]
			bands[other] = swap
		for index in target:
			var cloud := Cloud.new()
			_shape_cloud(cloud)
			cloud.fraction = Vector2((index + _rng.randf_range(0.2, 0.8)) / target,
					(bands[index] + _rng.randf_range(0.15, 0.85)) / target)
			_clouds.append(cloud)
		queue_redraw()
		return
	while _clouds.size() < target:
		var cloud := Cloud.new()
		_shape_cloud(cloud)
		cloud.fraction.x = _rng.randf()
		_clouds.append(cloud)
	while _clouds.size() > target:
		_clouds.pop_back()


## Nueva forma, tamaño, velocidad, opacidad y altura para una nube que entra.
func _shape_cloud(cloud: Cloud) -> void:
	cloud.texture = CLOUD_TEXTURES[_rng.randi_range(0, CLOUD_TEXTURES.size() - 1)]
	cloud.scale = _rng.randf_range(CLOUD_SCALE.x, CLOUD_SCALE.y)
	cloud.speed = _rng.randf_range(CLOUD_SPEED.x, CLOUD_SPEED.y)
	cloud.alpha = _rng.randf_range(CLOUD_ALPHA.x, CLOUD_ALPHA.y)
	cloud.shadow_alpha = _rng.randf_range(SHADOW_ALPHA.x, SHADOW_ALPHA.y)
	cloud.fraction.y = _rng.randf_range(0.04, 0.96)
