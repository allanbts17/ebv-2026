class_name MapAmbientLayer
extends Control
## Cielo de los mapas: nubes que derivan despacio, con su sombra sobre el terreno, y de vez en
## cuando un ave o una bandada pequeña que cruza en diagonal. En el desierto (`DESERT_MAPS`) no
## hay nubes: ráfagas de viento cálido y motas de arena que cruzan en diagonal, y aves más
## espaciadas. Es solo decorativa: no recibe toques y la dibuja `_draw()`. `ImageBoard` la crea en
## los tableros con `map_frame`, del tamaño del tablero, encima del agua y debajo de Sofía, Mateo,
## medallones y etiquetas. Con «Menos movimiento» las nubes se quedan quietas y no salen aves,
## viento ni arena. En pantalla ancha, `ImageBoard` la extiende sobre todo el paisaje, así
## que nubes, aves y viento cruzan del mapa al paisaje lateral sin uniones,
## y se desvanecen con él si termina antes que la ventana.

enum Weather { CLOUDS, DESERT_WIND }

## Mapas sin nubes, con viento y arena.
const DESERT_MAPS: PackedStringArray = ["mapa-santuario.webp"]

const FADE_SHADER = preload("res://scenes/ui/map_sky_fade.gdshader")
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
## En el desierto las aves pasan con menos frecuencia.
const DESERT_FLOCK_DELAY := Vector2(14.0, 28.0)
## Viento del desierto: el ángulo hacia abajo de las ráfagas y la arena.
const WIND_DROP_DEGREES := 9.0
const GUST_COLOR := Color("fffaee")
const GUST_ALPHA := Vector2(0.5, 0.7)
const GUST_LENGTH := Vector2(130.0, 230.0)
const GUST_SPEED := Vector2(110.0, 170.0)
const GUST_LIFE := Vector2(2.4, 3.8)
const GUST_WIDTH := Vector2(3.0, 4.4)
## Grosor mínimo en pantalla, para que se lean aunque el mapa se vea pequeño.
const GUST_MIN_WIDTH := 1.6
## Halo suave alrededor de cada ráfaga: ancho relativo y opacidad relativa.
const GUST_HALO := Vector2(2.6, 0.3)
## Sombra de cada ráfaga: desplazamiento hacia abajo (en grosores) y opacidad relativa.
const GUST_SHADOW := Vector2(1.1, 0.55)
const GUST_WAVE := Vector2(5.0, 11.0)
const GUST_POINTS := 24
const GUST_DELAY := Vector2(0.7, 1.8)
## Ráfagas a la vez, por cada mapa de ancho.
const GUST_MAX := 4
## Sobre la arena clara se leen mejor los granos claros; unos pocos más oscuros dan profundidad.
const SAND_COLORS: Array[Color] = [Color("fff1d2"), Color("fbe3b0"), Color("b97a3c"), Color("9c6230")]
const SAND_ALPHA := Vector2(0.5, 0.85)
## Radio en unidades del mapa de referencia; nunca menos de `SAND_MIN_RADIUS` píxeles.
const SAND_SIZE := Vector2(2.0, 3.6)
const SAND_MIN_RADIUS := 1.1
const SAND_SPEED := Vector2(45.0, 95.0)
const SAND_SPREAD_DEGREES := 10.0
## Motas por cada mapa de ancho.
const SAND_COUNT := 34
const SAND_MAX := 80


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


## Estela fina y ondulada de viento que avanza, aparece y se desvanece.
class Gust:
	## Punta de la estela, en coordenadas locales.
	var head: Vector2
	var velocity: Vector2
	var length: float
	var wave: float
	var waves: float
	var width: float
	var alpha: float
	var age: float
	var life: float
	var phase: float


## Grano de arena arrastrado por el viento.
class Mote:
	## Posición en fracciones del cielo; da la vuelta al salir.
	var fraction: Vector2
	## Velocidad en unidades del mapa de referencia por segundo.
	var velocity: Vector2
	var size: float
	var color: Color
	var phase: float


## Con paisaje lateral, el cielo ocupa toda la capa, que `ImageBoard` extiende sobre él.
var covers_landscape: bool = false:
	set(value):
		covers_landscape = value
		queue_redraw()

## Nubes o viento del desierto; lo elige `ImageBoard` según la ilustración (`weather_for`).
var weather: Weather = Weather.CLOUDS:
	set(value):
		if value == weather:
			return
		weather = value
		_clouds.clear()
		_gusts.clear()
		_motes.clear()
		queue_redraw()

var _map_rect := Rect2()
var _clouds: Array[Cloud] = []
var _birds: Array[Bird] = []
var _gusts: Array[Gust] = []
var _motes: Array[Mote] = []
var _gust_timer: float = 0.0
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


## Clima de una ilustración: viento y arena en el desierto, nubes en los demás.
static func weather_for(map: Texture2D) -> Weather:
	if map != null and map.resource_path.get_file() in DESERT_MAPS:
		return Weather.DESERT_WIND
	return Weather.CLOUDS


## Rectángulo visible de la ilustración, en coordenadas locales. Lo actualiza `ImageBoard`.
func set_map_rect(rect: Rect2) -> void:
	if rect != _map_rect:
		_map_rect = rect
		queue_redraw()


## Zona del cielo: la ilustración visible y, si lo hay, su paisaje lateral.
func get_sky_rect() -> Rect2:
	var area := _map_rect if _map_rect.has_area() else Rect2(Vector2.ZERO, size)
	if covers_landscape:
		area = Rect2(0.0, area.position.y, size.x, area.size.y)
	return area


## Desvanece el cielo en sus extremos, `feather` unidades hacia dentro; 0, sin desvanecido.
func set_side_feather(feather: float) -> void:
	if feather <= 0.0:
		material = null
		return
	if material == null:
		material = ShaderMaterial.new()
		(material as ShaderMaterial).shader = FADE_SHADER
	var window_width := get_viewport_rect().size.x
	var area := get_global_rect()
	(material as ShaderMaterial).set_shader_parameter("ends", Vector2(area.position.x, area.end.x) / window_width)
	(material as ShaderMaterial).set_shader_parameter("feather", feather / window_width)


func get_side_feather() -> float:
	if material == null:
		return 0.0
	return float((material as ShaderMaterial).get_shader_parameter("feather")) * get_viewport_rect().size.x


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


func get_gust_count() -> int:
	return _gusts.size()


func get_mote_count() -> int:
	return _motes.size()


## Posiciones de las motas de arena en coordenadas locales.
func get_mote_positions() -> PackedVector2Array:
	var sky := get_sky_rect()
	var positions := PackedVector2Array()
	for mote in _motes:
		positions.append(sky.position + mote.fraction * sky.size)
	return positions


## Quieta con «Menos movimiento».
func is_still() -> bool:
	return _still


func _process(delta: float) -> void:
	_ensure_clouds(get_sky_rect())
	if JuiceFx.reduce_motion != _still:
		_still = JuiceFx.reduce_motion
		if _still:
			_birds.clear()
			_gusts.clear()
			_motes.clear()
		queue_redraw()
	if not _still:
		advance(delta)


## Avanza el cielo `delta` segundos: deriva de nubes o viento y arena, vuelo de aves y aparición
## de bandadas.
func advance(delta: float) -> void:
	var sky := get_sky_rect()
	if not sky.has_area():
		return
	_ensure_clouds(sky)
	_time += delta
	var unit := _unit()
	if weather == Weather.DESERT_WIND:
		_advance_wind(sky, unit, delta)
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
		var delay := DESERT_FLOCK_DELAY if weather == Weather.DESERT_WIND else FLOCK_DELAY
		_flock_timer = _rng.randf_range(delay.x, delay.y)
	queue_redraw()


## Dirección del viento del desierto: de lado, según `_wind`, y un poco hacia abajo.
func _wind_direction() -> Vector2:
	var direction := Vector2.from_angle(deg_to_rad(WIND_DROP_DEGREES))
	direction.x *= _wind
	return direction


func _advance_wind(sky: Rect2, unit: float, delta: float) -> void:
	_ensure_motes(sky)
	for mote in _motes:
		mote.fraction += mote.velocity * unit * delta / sky.size
		mote.fraction = Vector2(fposmod(mote.fraction.x, 1.0), fposmod(mote.fraction.y, 1.0))
	for gust in _gusts:
		gust.age += delta
		gust.head += gust.velocity * delta
	_gusts = _gusts.filter(func(gust: Gust) -> bool: return gust.age < gust.life)
	_gust_timer -= delta
	if _gust_timer <= 0.0:
		var limit := clampi(roundi(GUST_MAX * sky.size.x / maxf(_map_width(sky), 1.0)), GUST_MAX, GUST_MAX * 3)
		if _gusts.size() < limit:
			launch_gust()
		_gust_timer = _rng.randf_range(GUST_DELAY.x, GUST_DELAY.y)


## Una ráfaga que nace en un punto al azar del cielo y se desvanece mientras avanza.
func launch_gust() -> void:
	var sky := get_sky_rect()
	if not sky.has_area() or _still or weather != Weather.DESERT_WIND:
		return
	var unit := _unit()
	var direction := _wind_direction().rotated(deg_to_rad(_rng.randf_range(-4.0, 4.0)))
	var gust := Gust.new()
	gust.length = _rng.randf_range(GUST_LENGTH.x, GUST_LENGTH.y) * unit
	gust.velocity = direction * _rng.randf_range(GUST_SPEED.x, GUST_SPEED.y) * unit
	gust.life = _rng.randf_range(GUST_LIFE.x, GUST_LIFE.y)
	# Empieza un poco antes de donde se verá mejor, para cruzar el centro de su recorrido.
	var travel := gust.velocity * gust.life
	gust.head = sky.position + Vector2(_rng.randf(), _rng.randf_range(0.06, 0.94)) * sky.size - travel * 0.5
	gust.wave = _rng.randf_range(GUST_WAVE.x, GUST_WAVE.y) * unit
	gust.waves = _rng.randf_range(0.8, 1.6)
	gust.width = maxf(_rng.randf_range(GUST_WIDTH.x, GUST_WIDTH.y) * unit, GUST_MIN_WIDTH)
	gust.alpha = _rng.randf_range(GUST_ALPHA.x, GUST_ALPHA.y)
	gust.phase = _rng.randf() * TAU
	_gusts.append(gust)
	queue_redraw()


## Arena repartida por todo el cielo; más motas si el cielo se extiende a los lados.
func _ensure_motes(sky: Rect2) -> void:
	var target := clampi(roundi(SAND_COUNT * sky.size.x / maxf(_map_width(sky), 1.0)), SAND_COUNT, SAND_MAX)
	while _motes.size() < target:
		var mote := Mote.new()
		mote.fraction = Vector2(_rng.randf(), _rng.randf())
		var spread := deg_to_rad(_rng.randf_range(-SAND_SPREAD_DEGREES, SAND_SPREAD_DEGREES))
		mote.velocity = _wind_direction().rotated(spread) * _rng.randf_range(SAND_SPEED.x, SAND_SPEED.y)
		mote.size = _rng.randf_range(SAND_SIZE.x, SAND_SIZE.y)
		mote.color = Color(SAND_COLORS[_rng.randi_range(0, SAND_COLORS.size() - 1)],
				_rng.randf_range(SAND_ALPHA.x, SAND_ALPHA.y))
		mote.phase = _rng.randf() * TAU
		_motes.append(mote)
	while _motes.size() > target:
		_motes.pop_back()


func _map_width(sky: Rect2) -> float:
	return _map_rect.size.x if _map_rect.has_area() else sky.size.x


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
	var sky := get_sky_rect()
	if not sky.has_area():
		return
	var unit := _unit()
	for cloud in _clouds:
		var rect := _cloud_rect(cloud, sky, unit)
		rect.position += SHADOW_OFFSET * unit * cloud.scale
		draw_texture_rect(cloud.texture, rect, false, Color(SHADOW_COLOR, cloud.shadow_alpha))
	for mote in _motes:
		var center := sky.position + mote.fraction * sky.size
		var flicker := 0.75 + 0.25 * sin(_time * 2.3 + mote.phase)
		draw_circle(center, maxf(mote.size * unit, SAND_MIN_RADIUS),
				Color(mote.color, mote.color.a * flicker), true, -1.0, true)
	for gust in _gusts:
		_draw_gust(gust)
	for bird in _birds:
		_draw_bird(bird, BIRD_SHADOW_OFFSET * unit, Color(SHADOW_COLOR, BIRD_SHADOW_ALPHA), 0.8)
	for bird in _birds:
		_draw_bird(bird, Vector2.ZERO, Color.WHITE, 1.0)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	for cloud in _clouds:
		draw_texture_rect(cloud.texture, _cloud_rect(cloud, sky, unit), false, Color(1, 1, 1, cloud.alpha))


## Estela ondulada: más fina y transparente en sus puntas, y aparece y se apaga con su vida.
func _draw_gust(gust: Gust) -> void:
	var life := sin(PI * clampf(gust.age / gust.life, 0.0, 1.0))
	if life <= 0.01:
		return
	var direction := gust.velocity.normalized()
	var side := Vector2(-direction.y, direction.x)
	var sway := gust.age * 1.8
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	for index in GUST_POINTS:
		var along := float(index) / (GUST_POINTS - 1)
		var point := gust.head - direction * gust.length * along \
				+ side * gust.wave * sin(gust.phase + sway + along * gust.waves * TAU)
		var fade := sin(PI * along) * (1.0 - along * 0.35)
		points.append(point)
		colors.append(Color(GUST_COLOR, gust.alpha * life * fade))
	_flush_gust(points, colors, gust.width)


## Sobre la arena clara, la estela se lee gracias a su sombra cálida, justo debajo.
func _flush_gust(points: PackedVector2Array, colors: PackedColorArray, width: float) -> void:
	if points.size() < 2:
		return
	var shadow := PackedVector2Array()
	var shade := PackedColorArray()
	var halo := PackedColorArray()
	for index in points.size():
		shadow.append(points[index] + Vector2(0.0, width * GUST_SHADOW.x))
		shade.append(Color(SHADOW_COLOR, colors[index].a * GUST_SHADOW.y))
		halo.append(Color(colors[index], colors[index].a * GUST_HALO.y))
	draw_polyline_colors(shadow, shade, width, true)
	draw_polyline_colors(points, halo, width * GUST_HALO.x, true)
	draw_polyline_colors(points, colors, width, true)


func _draw_bird(bird: Bird, offset: Vector2, tint: Color, scale_factor: float) -> void:
	var frame_width := BIRD_SHEET.get_width() / float(BIRD_FRAMES)
	var frame := posmod(floori(_time * BIRD_FPS + bird.phase * BIRD_FRAMES), BIRD_FRAMES)
	draw_set_transform(bird.position + offset, bird.velocity.angle(), Vector2.ONE * scale_factor)
	var half := bird.size * 0.5
	draw_texture_rect_region(BIRD_SHEET, Rect2(-half, -half, bird.size, bird.size),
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
	if not sky.has_area() or weather != Weather.CLOUDS:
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
