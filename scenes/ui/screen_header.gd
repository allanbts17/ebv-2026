class_name ScreenHeader
extends PanelContainer
## Cabecera común de las pantallas aprobadas: botón de ícono a cada lado, subtítulo, título y
## una línea de avance con texto y segmentos. Las líneas vacías se ocultan.

signal left_pressed
signal right_pressed
signal right_extra_pressed

## Un título largo baja hasta este tamaño antes de pasar a dos renglones.
const MIN_TITLE_SIZE := 34

var _fitted_title: String = ""

@onready var _left_button: Button = %LeftButton
@onready var _right_button: Button = %RightButton
@onready var _right_extra_button: Button = %RightExtraButton
@onready var _caption_label: Label = %CaptionLabel
@onready var _title_label: Label = %TitleLabel
@onready var _title_size: int = _title_label.get_theme_font_size(&"font_size")
@onready var _progress_row: Control = %ProgressRow
@onready var _progress_label: Label = %ProgressLabel
@onready var _steps: StepProgress = %Steps


func _ready() -> void:
	_left_button.pressed.connect(left_pressed.emit)
	_right_button.pressed.connect(right_pressed.emit)
	_right_extra_button.pressed.connect(right_extra_pressed.emit)
	for button: Button in [_left_button, _right_button]:
		JuiceFx.attach_button_feel(button)
	_title_label.resized.connect(_fit_title)


func set_texts(caption: String, title: String) -> void:
	_caption_label.text = caption
	_caption_label.visible = not caption.is_empty()
	_title_label.text = title
	_fit_title()


## El tamaño solo depende del ancho y del texto: así no se vuelve a calcular cuando cambia el alto.
func _fit_title() -> void:
	if not is_node_ready() or _title_label.size.x <= 0.0:
		return
	var key := "%s|%d" % [_title_label.text, roundi(_title_label.size.x)]
	if key == _fitted_title:
		return
	_fitted_title = key
	var font := _title_label.get_theme_font(&"font")
	var fitted := _title_size
	while fitted > MIN_TITLE_SIZE and font.get_string_size(_title_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > _title_label.size.x:
		fitted -= 1
	_title_label.add_theme_font_size_override(&"font_size", fitted)


## Con `total` en 0 solo se muestra el texto; con `text` vacío se oculta toda la línea.
func set_progress(text: String, filled: int = 0, total: int = 0) -> void:
	_progress_label.text = text
	_steps.total = total
	_steps.filled = filled
	_steps.visible = total > 0
	_progress_row.visible = not text.is_empty()


## Añade un control al final de la línea de avance (el reloj de arena).
func add_status(control: Control) -> void:
	_progress_row.add_child(control)


## `description` es el nombre accesible del botón (tooltip). Sin ícono, el botón se oculta.
func set_left_action(icon: Texture2D, description: String) -> void:
	_configure_action(_left_button, icon, description)


func set_right_action(icon: Texture2D, description: String) -> void:
	_configure_action(_right_button, icon, description)


## Botón adicional en la esquina superior derecha (p. ej. audio junto a reiniciar en los retos).
## Sin ícono no ocupa espacio.
func set_right_extra_action(icon: Texture2D, description: String) -> void:
	_right_extra_button.visible = icon != null
	_configure_action(_right_extra_button, icon, description)


func get_right_extra_button() -> Button:
	return _right_extra_button


func get_title() -> String:
	return _title_label.text


func get_caption() -> String:
	return _caption_label.text


func get_progress_text() -> String:
	return _progress_label.text


func get_steps() -> StepProgress:
	return _steps


static func _configure_action(button: Button, icon: Texture2D, description: String) -> void:
	button.icon = icon
	button.tooltip_text = description
	button.accessibility_name = description
	button.focus_mode = Control.FOCUS_ALL if icon != null else Control.FOCUS_NONE
	# Conserva el espacio para que el título siga centrado aunque falte un botón.
	button.modulate.a = 1.0 if icon != null else 0.0
	button.disabled = icon == null
	button.mouse_filter = Control.MOUSE_FILTER_STOP if icon != null else Control.MOUSE_FILTER_IGNORE

