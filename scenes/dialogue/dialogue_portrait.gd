class_name DialoguePortrait
extends Control
## El dibujo de un personaje dentro del espacio que le da la ventana de diálogo, sin deformarlo. Una
## figura de cuerpo entero se ve desde la cabeza hasta donde quepa; un retrato más ancho se muestra
## entero, apoyado abajo.

const FULL_BODY_MAX_ASPECT := 0.62
## Alto de una figura de cuerpo entero respecto al ancho del espacio.
const FULL_BODY_HEIGHT := 2.0
const LISTENER_COLOR := Color(0.62, 0.58, 0.55)
const LISTENER_SCALE := 0.93
const CHANGE_SECONDS := 0.18

var _character: DialogueCharacter
var _expression: StringName
var _art: Control
var _art_size := Vector2.ONE
var _is_active: bool = true
var _tween: Tween


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	resized.connect(_layout_art)


func show_character(character: DialogueCharacter, expression: StringName) -> void:
	if character == _character and expression == _expression:
		return
	var portrait := character.get_expression_portrait(expression)
	var keeps_rig := character == _character and portrait == null and is_animated()
	_character = character
	_expression = expression
	if keeps_rig:
		_apply_rig_expression(expression)
		return
	if _art != null:
		remove_child(_art)
		_art.queue_free()
	if portrait == null and character.rig_scene != null:
		_art = character.rig_scene.instantiate() as Control
		_art_size = character.default_portrait.get_size()
	else:
		var image := TextureRect.new()
		image.texture = portrait if portrait != null else character.default_portrait
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art = image
		_art_size = image.texture.get_size()
	add_child(_art)
	_apply_rig_expression(expression)
	_layout_art()


## Destaca a quien habla y atenúa a quien escucha.
func set_active(is_active: bool, animate: bool = true) -> void:
	_is_active = is_active
	pivot_offset = Vector2(size.x / 2.0, size.y)
	var target_color := Color.WHITE if is_active else LISTENER_COLOR
	var target_scale := Vector2.ONE * (1.0 if is_active else LISTENER_SCALE)
	if _tween != null:
		_tween.kill()
	if not animate:
		modulate = target_color
		scale = target_scale
		return
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_tween.tween_property(self, ^"modulate", target_color, CHANGE_SECONDS)
	_tween.tween_property(self, ^"scale", target_scale, CHANGE_SECONDS)


func is_active() -> bool:
	return _is_active


func get_character() -> DialogueCharacter:
	return _character


func get_expression() -> StringName:
	return _expression


## Muestra la figura animada, no un dibujo de la expresión.
func is_animated() -> bool:
	return _art != null and not _art is TextureRect


## El dibujo visible, o nulo con la figura animada.
func get_texture() -> Texture2D:
	return (_art as TextureRect).texture if _art is TextureRect else null


func get_rig() -> ExplorerRig:
	return _art as ExplorerRig


## Ajusta la boca del rig para lipsync (`0..6`), o `-1` para reposo de la expresión.
func set_mouth_frame(frame: int) -> void:
	var rig := get_rig()
	if rig != null:
		rig.set_mouth_frame(frame)


func _apply_rig_expression(expression: StringName) -> void:
	var rig := get_rig()
	if rig != null:
		rig.set_expression(expression)


func _layout_art() -> void:
	if _art == null or size.x <= 0.0 or size.y <= 0.0:
		return
	pivot_offset = Vector2(size.x / 2.0, size.y)
	var aspect := _art_size.x / _art_size.y
	var height := size.x * FULL_BODY_HEIGHT if aspect <= FULL_BODY_MAX_ASPECT else minf(size.y, size.x / aspect)
	_art.size = Vector2(height * aspect, height)
	_art.position = Vector2((size.x - _art.size.x) / 2.0, maxf(0.0, size.y - height))
