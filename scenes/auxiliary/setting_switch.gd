class_name SettingSwitch
extends Button
## Interruptor «Sí» (azul) / «No» (neutro) de un ajuste (auxiliares.html, `.switch`). No cambia
## solo: quien guarda el ajuste actualiza `is_on`, así nunca muestra algo distinto de lo guardado.

const SWITCH_SIZE := Vector2(124, 96)

var is_on: bool = true:
	set(value):
		if value != is_on and is_visible_in_tree():
			AudioManager.play_sfx(&"ui_switch")
			JuiceFx.bounce(self, 0.1)
		is_on = value
		text = "Sí" if is_on else "No"
		theme_type_variation = &"BlueButton" if is_on else &"NeutralButton"
		accessibility_name = "%s: %s" % [_setting_name, text]

var _setting_name: String


func _init(setting_name: String = "") -> void:
	_setting_name = setting_name
	custom_minimum_size = SWITCH_SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	focus_mode = Control.FOCUS_NONE
	is_on = true
