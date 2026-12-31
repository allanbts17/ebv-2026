class_name FlowTestBase
extends Node
## Base de las pruebas que se ejecutan como escena: envía clics de ratón al viewport, guarda
## capturas en user://test_screenshots y termina con el número de fallas como código de salida.
## Cada prueba prepara su escena en `_setup()` y recorre sus comprobaciones en `_run()`.

const SCREENSHOT_DIR := "user://test_screenshots"
const PORTRAIT_SIZE := Vector2i(540, 960)
const WIDE_SIZE := Vector2i(1280, 720)

var _failures: Array[String] = []
var _run_finished: bool = false
var _error_counter := ScriptErrorCounter.new()


## Cuenta los errores de script. Un error dentro de una función con `await` no detiene el
## recorrido, así que sin este contador una prueba podría terminar «pasando».
class ScriptErrorCounter extends Logger:
	var count: int = 0

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_SCRIPT:
			count += 1


func _ready() -> void:
	# El runner pide una ruta de datos aislada; si el SO ignora las variables de
	# entorno, aborta antes de que _setup() pueda escribir archivos.
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--qa-user-root="):
			var expected := argument.trim_prefix("--qa-user-root=").replace("\\", "/").trim_suffix("/")
			var actual := OS.get_user_data_dir().replace("\\", "/").trim_suffix("/")
			if OS.get_name() == "Windows":
				expected = expected.to_lower()
				actual = actual.to_lower()
			if actual != expected and not actual.begins_with(expected + "/"):
				push_error("QA: user:// no está aislado en %s (ruta real: %s)" % [expected, actual])
				get_tree().quit(1)
				return
	OS.add_logger(_error_counter)
	DirAccess.make_dir_recursive_absolute(SCREENSHOT_DIR)
	get_window().size = PORTRAIT_SIZE
	await _setup()
	await _run()
	_report()


## Instancia la escena que se prueba.
func _setup() -> void:
	pass


func _run() -> void:
	push_error("La prueba debe implementar _run().")


# --- Entrada -------------------------------------------------------------------

func _click(target: Control) -> void:
	await _click_at(target.get_global_rect().get_center())


## Clic en un punto de la pantalla, para tocar zonas que no son un control propio. Antes de
## pulsar y de soltar mueve el puntero hasta ahí, en el mismo fotograma: un botón solo emite
## `pressed` al soltar si el puntero está encima, y un movimiento real del ratón sobre la ventana
## de la prueba no debe perder el clic.
func _click_at(position: Vector2) -> void:
	_push_mouse_motion_at(position)
	await get_tree().process_frame
	for is_pressed: bool in [true, false]:
		_push_mouse_motion_at(position)
		_push_mouse_button_at(position, is_pressed)
		await get_tree().process_frame
	await _frames()


## Dos pulsaciones completas dentro del mismo fotograma.
func _double_click(target: Control) -> void:
	_push_mouse_motion_at(target.get_global_rect().get_center())
	for is_pressed: bool in [true, false, true, false]:
		_push_mouse_button(target, is_pressed)


func _push_mouse_motion_at(position: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	get_viewport().push_input(event, true)


func _push_mouse_button(target: Control, is_pressed: bool) -> void:
	_push_mouse_button_at(target.get_global_rect().get_center(), is_pressed)


func _push_mouse_button_at(position: Vector2, is_pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = is_pressed
	event.position = position
	event.global_position = position
	get_viewport().push_input(event, true)


## Movimiento con el botón pulsado.
func _push_drag(position: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(event, true)


## Espera a que el juego acepte toques. Cada prueba sabe qué lo bloquea.
func _wait_ready() -> void:
	await _frames()


func _frames(count: int = 3) -> void:
	for i in count:
		await get_tree().process_frame


## Espera al menos ese tiempo real. Un temporizador avanza por fotogramas y, si uno se atasca
## (varias ventanas a la vez), vence antes; el juego mide los dobles toques con el reloj.
func _wait(seconds: float) -> void:
	var end_msec := Time.get_ticks_msec() + ceili(seconds * 1000.0)
	await get_tree().create_timer(seconds).timeout
	while Time.get_ticks_msec() < end_msec:
		await get_tree().process_frame


func _resize_window(new_size: Vector2i) -> void:
	get_window().size = new_size
	await _frames(4)


# --- Resultados ----------------------------------------------------------------

func _screenshot(file_name: String) -> void:
	if DisplayServer.get_name() == "headless" or "--no-screenshots" in OS.get_cmdline_user_args():
		await _frames(2)
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/%s.png" % [SCREENSHOT_DIR, file_name])


func _check(condition: bool, description: String) -> void:
	print(("  ok   " if condition else "  FALLA ") + description)
	if not condition:
		_failures.append(description)


## Un fallo ya registrado (`id` de `docs/SEGUIMIENTO_QA.md` en `qa/audit`) que aún no se corrige: se
## anota sin hacer fallar la prueba. Cuando se corrige, la prueba falla hasta cambiar esta llamada por
## `_check()`, para que desde entonces lo vigile.
func _check_known(id: String, condition: bool, description: String) -> void:
	if condition:
		_check(false, "%s ya no falla: usa _check() en «%s»" % [id, description])
	else:
		print("  CONOCIDO %s · %s" % [id, description])


func _report() -> void:
	_check(_run_finished, "el recorrido llega al final")
	_check(_error_counter.count == 0, "sin errores de script (errores: %d)" % _error_counter.count)
	print("Capturas: %s" % ProjectSettings.globalize_path(SCREENSHOT_DIR))
	print("Resultado: %s" % ("TODO PASA" if _failures.is_empty() else "%d fallas" % _failures.size()))
	get_tree().quit(_failures.size())
