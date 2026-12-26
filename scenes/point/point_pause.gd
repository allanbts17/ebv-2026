class_name PointPause
extends Node
## Lo que rodea a una `PointSession` en juego: la pausa con sus ajustes de audio, la confirmación de
## salida y el aviso de que se acabó la arena. Lo comparten el juego y el laboratorio, para que las
## retos se prueben igual que se juegan.

## Cambió la pantalla que se ve: los ajustes de audio o, al cerrarlos, el desafío.
signal shown_screen_changed(screen: Control)

const OPTIONS_SCENE: PackedScene = preload("res://scenes/auxiliary/options_screen.tscn")

## Texto del botón que sale del desafío y si antes se confirma.
var exit_text: String = PointDialogs.EXIT_TEXT
var confirms_exit: bool = true

var _profile: GameProfile
var _dialog: InfoDialog
var _tap_shield: TapShield
var _host: Control
var _session: PointSession
## «Ajustes de audio» sobre el desafío en pausa, o nulo.
var _audio_settings: OptionsScreen


## `host` recibe los ajustes de audio, encima del desafío y debajo de `dialog`.
func setup(profile: GameProfile, dialog: InfoDialog, tap_shield: TapShield, host: Control) -> void:
	_profile = profile
	_dialog = dialog
	_tap_shield = tap_shield
	_host = host


## Llamar antes de `session.start()`.
func watch(session: PointSession) -> void:
	_session = session
	session.pause_enabled = true
	session.save_dialog = _dialog
	session.pause_requested.connect(_show_pause)
	session.time_expired.connect(_on_time_expired)


func get_audio_settings() -> OptionsScreen:
	return _audio_settings


func close_audio_settings() -> void:
	if _audio_settings != null:
		_host.remove_child(_audio_settings)
		_audio_settings.queue_free()
		_audio_settings = null
		shown_screen_changed.emit(_session)


func _show_pause() -> void:
	# No sustituir un aviso modal activo (por ejemplo, un guardado fallido).
	if _dialog.is_open():
		return
	PromptNarrator.stop()
	# Detiene lo que se mueve en el reto: canasta, burbujas y animaciones.
	_session.process_mode = Node.PROCESS_MODE_DISABLED
	PointDialogs.open_pause(_dialog, _session, _resume, _open_audio_settings,
			_confirm_exit if confirms_exit else _leave, exit_text)


func _resume() -> void:
	_session.process_mode = Node.PROCESS_MODE_INHERIT


## Detiene el desafío como la pausa, hasta que el niño decide.
func _on_time_expired() -> void:
	_session.process_mode = Node.PROCESS_MODE_DISABLED
	PointDialogs.open_time_up(_dialog, _session.is_replay(), _retry, _leave, exit_text)


func _retry() -> void:
	_resume()
	_session.retry()


func _confirm_exit() -> void:
	PointDialogs.open_exit(_dialog, _session.is_replay(), _resume, _leave)


func _leave() -> void:
	_resume()
	_session.leave()


## Encima del desafío, sin cerrarlo: al volver sigue la misma pausa y el mismo reto.
func _open_audio_settings() -> void:
	_audio_settings = OPTIONS_SCENE.instantiate() as OptionsScreen
	_host.add_child(_audio_settings)
	_audio_settings.show_options(_profile.settings, false)
	_audio_settings.set_sound_enabled(_profile.settings.sound_enabled)
	_audio_settings.sound_toggled.connect(_toggle_sound)
	_audio_settings.music_toggled.connect(_toggle_music)
	_audio_settings.voice_toggled.connect(_toggle_voice)
	_audio_settings.back_requested.connect(_return_to_pause)
	_audio_settings.primary_pressed.connect(_return_to_pause)
	shown_screen_changed.emit(_audio_settings)


func _return_to_pause() -> void:
	close_audio_settings()
	_session.set_sound_enabled(_profile.settings.is_any_audio_enabled())
	_session.get_round().refresh_voice()
	_tap_shield.block_for()
	_show_pause()


func _toggle_sound() -> void:
	_profile.toggle_sound()
	_audio_settings.set_sound_enabled(_profile.settings.sound_enabled)


func _toggle_music() -> void:
	_profile.toggle_music()
	_audio_settings.set_music_enabled(_profile.settings.music_enabled)


func _toggle_voice() -> void:
	_profile.toggle_voice()
	_audio_settings.set_voice_enabled(_profile.settings.voice_enabled)
