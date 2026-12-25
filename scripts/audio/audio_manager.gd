extends Node
## Autoload `AudioManager`: efectos y música por nombre. Cada archivo se conecta solo al ponerlo en
## `assets/audio/sfx/<id>.ogg` o `assets/audio/music/<id>.ogg`; mientras no exista, no suena nada y no
## es un error. El silencio general sigue en el bus principal (`GameSettings`).

const SFX_PATH := "res://assets/audio/sfx/%s.ogg"
const MUSIC_PATH := "res://assets/audio/music/%s.ogg"
const SFX_PLAYERS := 8
const SILENT_DB := -60.0
const DUCK_DB := -10.0
const DUCK_SECONDS := 0.25
## Cada cuánto se comprueba si alguien habla: la voz del sistema no avisa cuando termina.
const VOICE_CHECK_SECONDS := 0.2

var _sfx_players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _music_player := AudioStreamPlayer.new()
var _music_id: StringName = &""
var _music_tween: Tween
var _duck_tween: Tween
var _is_ducking: bool = false
var _voice_check_left: float = 0.0
## Diálogo de Sofía y Mateo en pantalla.
var _is_dialogue_open: bool = false
var _streams: Dictionary[String, AudioStream] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for index in SFX_PLAYERS:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX"
		add_child(player)
		_sfx_players.append(player)
	_music_player.bus = &"Music"
	add_child(_music_player)


func _process(delta: float) -> void:
	if not _music_player.playing:
		return
	_voice_check_left -= delta
	if _voice_check_left > 0.0:
		return
	_voice_check_left = VOICE_CHECK_SECONDS
	_set_ducking(_is_dialogue_open or PromptNarrator.is_speaking())


## En segundo plano la música calla.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			_music_player.stream_paused = true
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			_music_player.stream_paused = false


## Solo estos sonidos no musicales reciben una variación mínima de tono para no cansar al repetirse.
const FOLEY_IDS: Array[StringName] = [
	&"ui_tap", &"sand_brush", &"card_flip", &"page_turn", &"stamp_hit", &"tile_rotate", &"score_tick",
]
const FOLEY_JITTER := 0.015


## Tono firme por defecto (`pitch_jitter = 0.0`) para que los efectos musicales no suenen desafinados.
## Si no se indica `pitch_jitter` y el sonido es foley repetitivo, aplica una variación mínima.
func play_sfx(id: StringName, pitch_jitter: float = -1.0, pitch: float = 1.0) -> void:
	var stream := _load_stream(SFX_PATH % id)
	if stream == null:
		return
	var jitter := FOLEY_JITTER if (pitch_jitter < 0.0 and id in FOLEY_IDS) else maxf(pitch_jitter, 0.0)
	var player := _sfx_players[_next_player]
	_next_player = (_next_player + 1) % SFX_PLAYERS
	player.stream = stream
	player.pitch_scale = pitch * (randf_range(1.0 - jitter, 1.0 + jitter) if jitter > 0.0 else 1.0)
	player.play()


## Un efecto continuo, en bucle, para el reproductor de quien lo usa; nulo si aún no existe.
func get_loop(id: StringName) -> AudioStream:
	var stream := _load_stream(SFX_PATH % id)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	return stream


## Cambia de pista bajando la anterior. Pedir la que ya suena no la reinicia.
func play_music(id: StringName, fade_seconds: float = 0.8) -> void:
	if id == _music_id:
		return
	_music_id = id
	var stream := _load_stream(MUSIC_PATH % id)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	if _music_tween != null:
		_music_tween.kill()
	if stream == null and not _music_player.playing:
		return
	_music_tween = create_tween()
	if _music_player.playing:
		_music_tween.tween_property(_music_player, ^"volume_db", SILENT_DB, fade_seconds / 2.0)
	_music_tween.tween_callback(_swap_music.bind(stream))
	if stream != null:
		_music_tween.tween_property(_music_player, ^"volume_db", 0.0, fade_seconds).from(SILENT_DB) \
				.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)


func get_music_id() -> StringName:
	return _music_id


## La música baja mientras el diálogo está en pantalla.
func set_dialogue_open(is_open: bool) -> void:
	_is_dialogue_open = is_open


func _swap_music(stream: AudioStream) -> void:
	_music_player.stop()
	_music_player.stream = stream
	if stream != null:
		_music_player.play()


func _set_ducking(is_active: bool) -> void:
	if is_active == _is_ducking:
		return
	_is_ducking = is_active
	if _duck_tween != null:
		_duck_tween.kill()
	var bus := AudioServer.get_bus_index(&"Music")
	_duck_tween = create_tween()
	_duck_tween.tween_method(func(volume: float) -> void: AudioServer.set_bus_volume_db(bus, volume),
			AudioServer.get_bus_volume_db(bus), DUCK_DB if is_active else 0.0, DUCK_SECONDS)


func _load_stream(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) as AudioStream if ResourceLoader.exists(path) else null
	return _streams[path]
