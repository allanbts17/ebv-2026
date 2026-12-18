class_name ExplorerSprite
extends TextureRect
## Muestra un explorador con cuerpo maestro bloqueado píxel a píxel, parpadeo quirúrgico (4×1)
## y respiración, inclinación y balanceo continuos a 60 FPS mediante `explorer_idle.gdshader`.

const IDLE_SHADER: Shader = preload("res://scenes/title/explorer_idle.gdshader")
const BLINK_FRAMES: PackedInt32Array = [0, 1, 2, 3]
const BLINK_DURATIONS: PackedFloat32Array = [2.75, 0.06, 0.095, 0.06]

@export var sprite_sheet: Texture2D:
	set(value):
		sprite_sheet = value
		texture = value

@export_range(1, 8) var frame_count: int = 4:
	set(value):
		frame_count = maxi(1, value)
		_sync_shader()

@export var phase_offset: float = 0.0
@export var speed_scale: float = 1.0
@export var breath_period: float = 3.2
@export var breath_lift: float = 0.0085
@export var chest_expand: float = 0.006
@export var head_tilt: float = 0.014
@export var sway_period: float = 4.6
@export var sway_amp: float = 0.004
@export var lens_glint_enabled: bool = false
@export var lens_center: Vector2 = Vector2(0.835, 0.285)
@export var lens_radius: float = 0.095
@export var playing: bool = true

var _elapsed: float = 0.0
var _step_index: int = 0
var _step_time: float = 0.0
var _frame_index: int = 0
var _cycle_duration: float = 0.0
var _shader_mat: ShaderMaterial


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture = sprite_sheet

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = IDLE_SHADER
	material = _shader_mat

	for duration in BLINK_DURATIONS:
		_cycle_duration += duration
	_apply_initial_phase()


func _process(delta: float) -> void:
	if not playing or not is_visible_in_tree():
		return
	advance(delta)


func advance(delta: float) -> void:
	if delta <= 0.0:
		return
	var scaled_delta := delta * maxf(speed_scale, 0.01)
	_elapsed += scaled_delta
	_step_time += scaled_delta
	while _step_time >= BLINK_DURATIONS[_step_index]:
		_step_time -= BLINK_DURATIONS[_step_index]
		_step_index = (_step_index + 1) % BLINK_FRAMES.size()
	_frame_index = clampi(BLINK_FRAMES[_step_index], 0, maxi(frame_count - 1, 0))
	_sync_shader()


func get_frame_count() -> int:
	return frame_count


func get_current_frame() -> int:
	return _frame_index


func get_elapsed() -> float:
	return _elapsed


func is_animating() -> bool:
	return playing and sprite_sheet != null and frame_count >= 4 and _shader_mat != null


func set_frame_for_preview(frame: int) -> void:
	_frame_index = clampi(frame, 0, maxi(frame_count - 1, 0))
	_sync_shader()


func _apply_initial_phase() -> void:
	_elapsed = 0.0
	_step_index = 0
	_step_time = 0.0
	_frame_index = BLINK_FRAMES[0]
	if phase_offset > 0.0 and _cycle_duration > 0.0:
		advance(fmod(phase_offset, _cycle_duration))
	else:
		_sync_shader()


func _sync_shader() -> void:
	if _shader_mat == null:
		return
	_shader_mat.set_shader_parameter(&"time_sec", _elapsed)
	_shader_mat.set_shader_parameter(&"frame_index", _frame_index)
	_shader_mat.set_shader_parameter(&"frame_count", frame_count)
	_shader_mat.set_shader_parameter(&"breath_period", breath_period)
	_shader_mat.set_shader_parameter(&"breath_lift", breath_lift)
	_shader_mat.set_shader_parameter(&"chest_expand", chest_expand)
	_shader_mat.set_shader_parameter(&"head_tilt", head_tilt)
	_shader_mat.set_shader_parameter(&"sway_period", sway_period)
	_shader_mat.set_shader_parameter(&"sway_amp", sway_amp)
	_shader_mat.set_shader_parameter(&"lens_glint_enabled", lens_glint_enabled)
	_shader_mat.set_shader_parameter(&"lens_center", lens_center)
	_shader_mat.set_shader_parameter(&"lens_radius", lens_radius)
