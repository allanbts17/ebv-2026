class_name JuiceFx
extends RefCounted
## Efectos de toque, entrada y celebración que comparten las pantallas y los retos. Son decorativos:
## no reciben toques ni deciden nada, van ligados al nodo que animan y terminan con él. Con
## `reduce_motion` no hay partículas ni rebotes y las entradas son un fundido breve.
##
## Cada control guarda sus animaciones en curso: una nueva reemplaza a la anterior en lugar de
## pelear con ella, y la rotación de reposo se conserva aunque se sacuda dos veces seguidas.

enum Shape { CIRCLE, STAR, CONFETTI, RING }

const SHEEN_SHADER: Shader = preload("res://scripts/ui/sheen.gdshader")
const GOLD := Color("f5b83d")
const CONFETTI_COLORS: Array[Color] = [
	Color("ffd988"), Color("36a5ce"), Color("65b957"), Color("ef7957"), Color("fffdf4"),
]
const TEXTURE_SIZE := 32
const PRESS_SCALE := 0.94
## Lo que se encoge un botón por lado, como máximo: en uno ancho, un 6 % dejaría fuera el dedo que
## toca el borde y se perdería el toque.
const MAX_PRESS_INSET := 5.0
const RELEASE_SCALE := 1.03
const LOCKED_SHIFT := 6.0
const LOCKED_TINT := Color("ffdcd0")
const REDUCED_FADE_SECONDS := 0.1
const EFFECT_Z := 5
const TICK_MSEC := 70

const META_SCALE := &"juice_scale"
const META_ROTATION := &"juice_rotation"
const META_REST_ROTATION := &"juice_rest_rotation"
const META_FADE := &"juice_fade"
const META_FLIGHT := &"juice_flight"
const META_LOCKED := &"juice_locked"
const META_REST_MODULATE := &"juice_rest_modulate"
const META_CENTERED := &"juice_centered"
const META_PRESSED := &"juice_pressed"

## Ajuste «Menos movimiento» (`GameSettings.apply`).
static var reduce_motion: bool = false

static var _textures: Dictionary[Shape, ImageTexture] = {}


# --- Toque ----------------------------------------------------------------------

## Hundimiento elástico y sonido de toque de un botón. Con `locked_feedback`, tocarlo mientras
## está deshabilitado reproduce el sonido de bloqueo y un vaivén suave en lugar de no responder.
static func attach_button_feel(button: BaseButton, locked_feedback: bool = true) -> void:
	button.button_down.connect(_press.bind(button))
	button.button_up.connect(_release.bind(button))
	if locked_feedback:
		button.gui_input.connect(_on_gui_input.bind(button))


static func _on_gui_input(event: InputEvent, button: BaseButton) -> void:
	if not button.disabled or not button.is_inside_tree():
		return
	var press := event as InputEventMouseButton
	if press == null or not press.pressed or press.button_index != MOUSE_BUTTON_LEFT or press.is_echo():
		return
	if TapShield.is_any_blocking(button.get_tree()):
		return
	locked_tap(button)


## Aviso de control bloqueado o deshabilitado: sonido `ui_locked`, vaivén horizontal breve y un
## rubor coral suave que vuelve al color original. Con «Menos movimiento» solo suena y tiñe breve.
static func locked_tap(control: Control) -> void:
	AudioManager.play_sfx(&"ui_locked")
	if not control.is_inside_tree():
		return
	var rest_modulate: Color = control.modulate
	if _is_running(control, META_LOCKED):
		rest_modulate = control.get_meta(META_REST_MODULATE)
	_stop(control, META_LOCKED)
	control.set_meta(META_REST_MODULATE, rest_modulate)
	var tween := control.create_tween()
	control.set_meta(META_LOCKED, tween)
	var tinted := rest_modulate * LOCKED_TINT
	if reduce_motion:
		tween.tween_property(control, ^"modulate", tinted, 0.08)
		tween.tween_property(control, ^"modulate", rest_modulate, REDUCED_FADE_SECONDS)
		return
	control.offset_transform_visual_only = true
	control.offset_transform_enabled = true
	tween.tween_property(control, ^"offset_transform_position:x", LOCKED_SHIFT, 0.045)
	tween.parallel().tween_property(control, ^"modulate", tinted, 0.045)
	for factor: float in [-1.0, 0.6, -0.35, 0.0]:
		tween.tween_property(control, ^"offset_transform_position:x", LOCKED_SHIFT * factor, 0.045)
	tween.parallel().tween_property(control, ^"modulate", rest_modulate, 0.06)
	tween.tween_callback(func() -> void:
		control.offset_transform_position = Vector2.ZERO
		control.offset_transform_enabled = false
		control.modulate = rest_modulate)


static func _press(button: BaseButton) -> void:
	AudioManager.play_sfx(&"ui_tap")
	if reduce_motion or not button.is_inside_tree():
		return
	var tween := _start(button, META_SCALE)
	button.set_meta(META_PRESSED, true)
	var width := maxf(button.size.x, 1.0)
	var pressed_scale := maxf(PRESS_SCALE, 1.0 - MAX_PRESS_INSET * 2.0 / width)
	tween.tween_property(button, ^"scale", Vector2.ONE * pressed_scale, 0.07)


## Si al pulsar empezó otro efecto (el rebote de un acierto), se deja terminar.
static func _release(button: BaseButton) -> void:
	if not button.has_meta(META_PRESSED) or not button.is_inside_tree():
		return
	var tween := _start(button, META_SCALE)
	tween.tween_property(button, ^"scale", Vector2.ONE * RELEASE_SCALE, 0.07)
	tween.tween_property(button, ^"scale", Vector2.ONE, 0.12)


static func bounce(control: Control, strength: float = 0.14) -> void:
	if reduce_motion or not control.is_inside_tree():
		return
	var tween := _start(control, META_SCALE)
	control.scale = Vector2.ONE * (1.0 + strength)
	tween.tween_property(control, ^"scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Sacude con la rotación, para no pelear con quien mueve la posición, y vuelve al giro que tenía.
static func shake(control: Control, amplitude: float = 0.07) -> void:
	if reduce_motion or not control.is_inside_tree():
		return
	var rest: float = control.rotation
	if _is_running(control, META_ROTATION):
		rest = control.get_meta(META_REST_ROTATION)
	var tween := _start(control, META_ROTATION)
	control.set_meta(META_REST_ROTATION, rest)
	for factor: float in [1.0, -1.0, 0.64, -0.43, 0.0]:
		tween.tween_property(control, ^"rotation", rest + amplitude * factor, 0.06)


## Latido en bucle para señalar una acción. Se detiene con `stop_pulse()` o con otro efecto.
static func pulse(control: Control, strength: float = 0.04, period: float = 1.4) -> void:
	if reduce_motion or not control.is_inside_tree():
		return
	var tween := _start(control, META_SCALE).set_loops()
	tween.tween_property(control, ^"scale", Vector2.ONE * (1.0 + strength), period / 2.0).set_trans(Tween.TRANS_SINE)
	tween.tween_property(control, ^"scale", Vector2.ONE, period / 2.0).set_trans(Tween.TRANS_SINE)


static func stop_pulse(control: Control) -> void:
	_stop(control, META_SCALE)
	control.scale = Vector2.ONE


# --- Entradas -------------------------------------------------------------------

static func fade_in(control: Control, delay: float = 0.0, duration: float = 0.2) -> void:
	if not control.is_inside_tree():
		return
	var tween := _start(control, META_FADE)
	control.modulate.a = 0.0
	tween.tween_property(control, ^"modulate:a", 1.0, REDUCED_FADE_SECONDS if reduce_motion else duration) \
			.set_delay(0.0 if reduce_motion else delay)


## Aparece creciendo. No mueve la posición, que dentro de un contenedor la decide él.
static func pop_in(control: Control, delay: float = 0.0, duration: float = 0.28, from_scale: float = 0.82,
		with_fade: bool = true) -> void:
	if not control.is_inside_tree():
		return
	if with_fade:
		fade_in(control, delay, duration * 0.6)
	if reduce_motion:
		return
	var tween := _start(control, META_SCALE)
	control.scale = Vector2.ONE * from_scale
	tween.tween_property(control, ^"scale", Vector2.ONE, duration).set_delay(delay) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Sin `with_fade` no toca la opacidad: para los controles que la usan como estado.
static func stagger_in(controls: Array, step: float = 0.05, delay: float = 0.0, with_fade: bool = true) -> void:
	for index in controls.size():
		pop_in(controls[index] as Control, delay + step * index, 0.28, 0.82, with_fade)


## Llega volando en arco desde un punto de la pantalla. El control ya está en su sitio y se puede
## tocar: solo se desplaza su dibujo.
static func fly_from(control: Control, from_global: Vector2, duration: float = 0.24, arc: float = 28.0) -> void:
	if reduce_motion or not control.is_inside_tree():
		return
	_stop(control, META_FLIGHT)
	var offset := from_global - control.get_global_rect().get_center()
	control.offset_transform_visual_only = true
	control.offset_transform_enabled = true
	control.z_index = EFFECT_Z
	var move := func(part: float) -> void:
		control.offset_transform_position = offset * (1.0 - part) + Vector2.UP * arc * sin(part * PI)
	move.call(0.0)
	var tween := control.create_tween()
	control.set_meta(META_FLIGHT, tween)
	tween.tween_method(move, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		control.offset_transform_enabled = false
		control.z_index = 0
		squash(control))


## Se aplasta y recupera su forma, como al recibir algo.
static func squash(control: Control, strength: float = 0.1) -> void:
	if reduce_motion or not control.is_inside_tree():
		return
	var tween := _start(control, META_SCALE)
	control.scale = Vector2(1.0 + strength, 1.0 - strength)
	tween.tween_property(control, ^"scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Ola de rebotes con destellos, en orden.
static func wave(controls: Array, step: float = 0.08, strength: float = 0.1) -> void:
	if reduce_motion or controls.is_empty():
		return
	var tween := (controls[0] as Control).create_tween()
	for control: Control in controls:
		tween.tween_callback(bounce.bind(control, strength))
		tween.tween_callback(burst_over.bind(control, GOLD, 8))
		tween.tween_interval(step)


## Cuenta de `from` a `to` en el texto de la etiqueta. `format` lleva un «%d».
static func count_up(label: Label, from: int, to: int, format: String, duration: float = 0.65, delay: float = 0.0) -> void:
	if reduce_motion or from == to or not label.is_inside_tree():
		label.text = format % to
		return
	label.text = format % from
	var last_tick := [0]
	var show_value := func(value: float) -> void:
		var text := format % roundi(value)
		if text == label.text:
			return
		label.text = text
		if Time.get_ticks_msec() - last_tick[0] >= TICK_MSEC:
			last_tick[0] = Time.get_ticks_msec()
			AudioManager.play_sfx(&"score_tick")
	var tween := label.create_tween()
	tween.tween_method(show_value, float(from), float(to), duration).set_delay(delay).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


# --- Partículas y brillos -------------------------------------------------------

## Ráfaga en un punto de `layer`, en sus coordenadas.
static func burst(layer: Control, at: Vector2, color: Color = GOLD, amount: int = 14, shape: Shape = Shape.STAR,
		spread_over := Vector2.ZERO) -> void:
	if reduce_motion or not layer.is_inside_tree():
		return
	var particles := _make_particles(shape, amount)
	particles.position = at
	if spread_over != Vector2.ZERO:
		particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		particles.emission_rect_extents = spread_over / 2.0
	particles.lifetime = 0.6
	particles.explosiveness = 1.0
	particles.direction = Vector2.UP
	particles.spread = 180.0
	particles.gravity = Vector2(0.0, 420.0)
	particles.initial_velocity_min = 90.0
	particles.initial_velocity_max = 260.0
	particles.angular_velocity_min = -220.0
	particles.angular_velocity_max = 220.0
	particles.scale_amount_min = 0.3
	particles.scale_amount_max = 0.75
	particles.color = color
	layer.add_child(particles)
	particles.emitting = true


## Ráfaga repartida por todo el control, para no amontonarse sobre su texto.
static func burst_over(control: Control, color: Color = GOLD, amount: int = 14, shape: Shape = Shape.STAR) -> void:
	burst(control, control.size / 2.0, color, amount, shape, control.size)


## Lluvia de confeti desde el borde superior de `layer`, a todo el ancho de la ventana. `amount` es
## la cantidad para el ancho de `layer`; en ventanas anchas aumenta en proporción, hasta el triple.
static func confetti_rain(layer: Control, amount: int = 42) -> void:
	if reduce_motion or not layer.is_inside_tree():
		return
	var width := maxf(layer.size.x, layer.get_viewport_rect().size.x)
	var density := clampf(width / maxf(layer.size.x, 1.0), 1.0, 3.0)
	var particles := _make_particles(Shape.CONFETTI, roundi(amount * density))
	particles.position = Vector2(layer.size.x / 2.0, -20.0)
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(width / 2.0, 10.0)
	particles.lifetime = 2.6
	particles.explosiveness = 0.55
	particles.direction = Vector2.DOWN
	particles.spread = 25.0
	particles.gravity = Vector2(0.0, 190.0)
	particles.initial_velocity_min = 90.0
	particles.initial_velocity_max = 240.0
	particles.angle_max = 360.0
	particles.angular_velocity_min = -260.0
	particles.angular_velocity_max = 260.0
	particles.scale_amount_min = 0.5
	particles.scale_amount_max = 0.95
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var offsets := PackedFloat32Array()
	for index in CONFETTI_COLORS.size():
		offsets.append(float(index) / CONFETTI_COLORS.size())
	colors.offsets = offsets
	colors.colors = PackedColorArray(CONFETTI_COLORS)
	particles.color_initial_ramp = colors
	layer.add_child(particles)
	particles.emitting = true


## Onda que se abre y se desvanece.
static func ripple(layer: Control, at: Vector2, color: Color = GOLD, radius: float = 56.0, duration: float = 0.4) -> void:
	if reduce_motion or not layer.is_inside_tree():
		return
	var ring := Sprite2D.new()
	ring.texture = get_texture(Shape.RING)
	ring.position = at
	ring.modulate = color
	ring.z_index = EFFECT_Z
	ring.scale = Vector2.ONE * 0.2
	layer.add_child(ring)
	var tween := ring.create_tween()
	tween.tween_property(ring, ^"scale", Vector2.ONE * radius * 2.0 / TEXTURE_SIZE, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(ring, ^"modulate:a", 0.0, duration)
	tween.tween_callback(ring.queue_free)


## Línea fugaz que une dos controles. Va en `layer`, sobre ambos.
static func link(layer: Control, first: Control, second: Control) -> void:
	if reduce_motion or not layer.is_inside_tree():
		return
	var to_layer := layer.get_global_transform().affine_inverse()
	var line := Line2D.new()
	line.points = PackedVector2Array([to_layer * first.get_global_rect().get_center(), to_layer * second.get_global_rect().get_center()])
	line.width = 10.0
	line.default_color = GOLD
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.z_index = EFFECT_Z
	layer.add_child(line)
	var tween := line.create_tween().set_parallel()
	tween.tween_property(line, ^"modulate:a", 0.0, 0.45)
	tween.tween_property(line, ^"width", 1.0, 0.45)
	tween.chain().tween_callback(line.queue_free)


## Una sola franja de luz sobre una ilustración terminada. `area` va en coordenadas de `layer`.
static func sweep(layer: Control, area: Rect2) -> void:
	if reduce_motion or not layer.is_inside_tree():
		return
	var sheen := _make_sheen(0.0)
	layer.add_child(sheen)
	sheen.position = area.position
	sheen.size = area.size
	var tween := sheen.create_tween()
	tween.tween_method(_set_sheen_progress.bind(sheen), 0.0, 1.0, 0.9)
	tween.tween_callback(sheen.queue_free)


## Destello diagonal que cruza el botón cada cierto tiempo. Va en una capa encima: el fondo de los
## botones es una textura de nueve partes y un shader sobre él saldría deformado.
static func add_sheen(button: BaseButton, face_bottom: float = 10.0, interval: float = 3.5) -> void:
	if reduce_motion or not button.is_inside_tree():
		return
	var sheen := _make_sheen(28.0)
	button.add_child(sheen)
	sheen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheen.offset_bottom = -face_bottom
	sheen.hide()
	var tween := sheen.create_tween().set_loops()
	tween.tween_interval(interval)
	tween.tween_callback(func() -> void: sheen.visible = not button.disabled)
	tween.tween_method(_set_sheen_progress.bind(sheen), 0.0, 1.0, 0.8)
	tween.tween_callback(sheen.hide)


static func _make_sheen(corner_radius: float) -> ColorRect:
	var sheen := ColorRect.new()
	sheen.name = "Sheen"
	sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = SHEEN_SHADER
	material.set_shader_parameter(&"corner_radius", corner_radius)
	sheen.material = material
	sheen.resized.connect(func() -> void: material.set_shader_parameter(&"rect_size", sheen.size))
	return sheen


static func _set_sheen_progress(value: float, sheen: ColorRect) -> void:
	(sheen.material as ShaderMaterial).set_shader_parameter(&"progress", value)


static func get_texture(shape: Shape) -> ImageTexture:
	if not _textures.has(shape):
		_textures[shape] = _draw_texture(shape)
	return _textures[shape]


static func _make_particles(shape: Shape, amount: int) -> CPUParticles2D:
	var particles := CPUParticles2D.new()
	particles.texture = get_texture(shape)
	particles.amount = amount
	particles.one_shot = true
	particles.emitting = false
	particles.z_index = EFFECT_Z
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.65, 1.0])
	fade.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	particles.color_ramp = fade
	particles.finished.connect(particles.queue_free)
	return particles


## Las siluetas se dibujan una sola vez, en blanco, y se tiñen al usarlas.
static func _draw_texture(shape: Shape) -> ImageTexture:
	var image := Image.create_empty(TEXTURE_SIZE, TEXTURE_SIZE, false, Image.FORMAT_RGBA8)
	var half := TEXTURE_SIZE / 2.0
	for y in TEXTURE_SIZE:
		for x in TEXTURE_SIZE:
			var at := Vector2(x + 0.5 - half, y + 0.5 - half)
			# Distancia hacia dentro del borde, en píxeles: suaviza el contorno.
			var inside := 0.0
			match shape:
				Shape.CIRCLE:
					inside = half - 1.0 - at.length()
				Shape.RING:
					inside = 1.6 - absf(at.length() - half + 3.0)
				Shape.CONFETTI:
					inside = minf(half * 0.85 - absf(at.x), half * 0.45 - absf(at.y))
				Shape.STAR:
					inside = (sqrt(half) - sqrt(absf(at.x)) - sqrt(absf(at.y))) * 3.0
			image.set_pixel(x, y, Color(1, 1, 1, clampf(inside + 0.5, 0.0, 1.0)))
	return ImageTexture.create_from_image(image)


# --- Animaciones en curso -------------------------------------------------------

static func _start(control: Control, key: StringName) -> Tween:
	_stop(control, key)
	if key != META_FADE:
		_keep_centered(control)
	if key == META_SCALE:
		control.remove_meta(META_PRESSED)
	var tween := control.create_tween()
	control.set_meta(key, tween)
	return tween


static func _stop(control: Control, key: StringName) -> void:
	if _is_running(control, key):
		(control.get_meta(key) as Tween).kill()


static func _is_running(control: Control, key: StringName) -> bool:
	return control.has_meta(key) and (control.get_meta(key) as Tween).is_valid()


## El giro y la escala parten del centro, también si el control cambia de tamaño a mitad del efecto.
static func _keep_centered(control: Control) -> void:
	control.pivot_offset = control.size / 2.0
	if control.has_meta(META_CENTERED):
		return
	control.set_meta(META_CENTERED, true)
	control.resized.connect(func() -> void: control.pivot_offset = control.size / 2.0)
