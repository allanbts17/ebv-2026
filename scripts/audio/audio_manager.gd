extends Node
## Autoload `AudioManager`: efectos y música por nombre. Cada archivo se conecta solo al ponerlo en
## `assets/audio/sfx/<id>.ogg` o `assets/audio/music/<id>.ogg`; mientras no exista, no suena nada y no
## es un error. El silencio general sigue en el bus principal (`GameSettings`).

const SFX_PATH := "res://assets/audio/sfx/%s.ogg"
const MUSIC_PATH := "res://assets/audio/music/%s.ogg"
const TRIVIA_VOICE_PATH := "res://assets/audio/trivias/%s.ogg"
const SFX_PLAYERS := 8
const SILENT_DB := -60.0
const MUSIC_BASE_DB := -8.0
## La narración de los retos suena más baja que su grabación original.
const TRIVIA_VOICE_DB := -6.0
const DUCK_DB := -22.0
const DUCK_SECONDS := 0.28
const DEFAULT_FADE_SECONDS := 1.2
const INITIAL_FADE_SECONDS := 0.4
## Cada cuánto se comprueba si habla la voz del sistema (`PromptNarrator` no avisa cuando termina).
const VOICE_CHECK_SECONDS := 0.2

## Secciones con nombre sobre una pista: permiten que la portada use el canto completo y el mapa /
## zona 1 entren directo en el coro con bucle desde ese mismo punto sin duplicar el archivo.
const MUSIC_CUES: Dictionary[StringName, Dictionary] = {
	&"bgm_title": { "track": &"su_gran_tesoro_es_amor", "start": 0.0, "loop_offset": 0.0 },
	&"bgm_map": { "track": &"su_gran_tesoro_es_amor", "start": 39.9, "loop_offset": 39.9 },
}

var _sfx_players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _music_players: Array[AudioStreamPlayer] = []
var _active_music: int = 0
var _voice_player: AudioStreamPlayer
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
	for index in 2:
		var music_player := AudioStreamPlayer.new()
		music_player.bus = &"Music"
		add_child(music_player)
		_music_players.append(music_player)
	_voice_player = AudioStreamPlayer.new()
	_voice_player.bus = &"Voice"
	_voice_player.volume_db = TRIVIA_VOICE_DB
	_voice_player.finished.connect(_update_ducking)
	add_child(_voice_player)
	var bus := AudioServer.get_bus_index(&"Music")
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, MUSIC_BASE_DB)


func _process(delta: float) -> void:
	if not is_music_playing() and not _is_ducking:
		return
	_voice_check_left -= delta
	if _voice_check_left > 0.0:
		return
	_voice_check_left = VOICE_CHECK_SECONDS
	_update_ducking()


## En segundo plano la música calla.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			for player in _music_players:
				player.stream_paused = true
			if _voice_player != null:
				_voice_player.stream_paused = true
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			for player in _music_players:
				player.stream_paused = false
			if _voice_player != null:
				_voice_player.stream_paused = false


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


## Cambia de pista o sección con crossfade suave. Pedir la que ya suena no la reinicia.
func play_music(id: StringName, fade_seconds: float = DEFAULT_FADE_SECONDS) -> void:
	if id == _music_id:
		return
	_music_id = id
	var cue: Dictionary = MUSIC_CUES.get(id, {})
	var track_id: StringName = cue.get("track", id)
	var start_seconds: float = float(cue.get("start", 0.0))
	var loop_offset: float = float(cue.get("loop_offset", 0.0))
	var base_stream := _load_stream(MUSIC_PATH % track_id)
	var stream: AudioStream = null
	if base_stream != null:
		stream = base_stream.duplicate() as AudioStream
		if stream is AudioStreamOggVorbis:
			var ogg := stream as AudioStreamOggVorbis
			ogg.loop = true
			ogg.loop_offset = loop_offset
	if _music_tween != null:
		_music_tween.kill()
	var outgoing := _music_players[_active_music]
	var had_music := outgoing.playing
	if stream == null and not had_music:
		return
	_active_music = 1 - _active_music
	var incoming := _music_players[_active_music]
	incoming.stop()
	var duration := fade_seconds if had_music else minf(fade_seconds, INITIAL_FADE_SECONDS)
	_music_tween = create_tween().set_parallel(true)
	if had_music:
		_music_tween.tween_property(outgoing, ^"volume_db", SILENT_DB, duration) \
				.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		_music_tween.tween_callback(outgoing.stop).set_delay(duration)
	if stream != null:
		incoming.stream = stream
		incoming.volume_db = SILENT_DB
		incoming.play(start_seconds)
		_music_tween.tween_property(incoming, ^"volume_db", 0.0, duration).from(SILENT_DB) \
				.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	_update_ducking()


func get_music_id() -> StringName:
	return _music_id


func get_music_track_path(id: StringName) -> String:
	var cue: Dictionary = MUSIC_CUES.get(id, {})
	var track_id: StringName = cue.get("track", id)
	return MUSIC_PATH % track_id


func is_music_playing() -> bool:
	return _music_players.any(func(player: AudioStreamPlayer) -> bool: return player.playing)


func is_ducking() -> bool:
	return _is_ducking


## Reproduce la narración grabada de una consigna (`assets/audio/trivias/<id>.ogg`).
## Si el reto es una variante `_facil` o `_reto` que comparte consigna, busca también el id base.
func play_trivia_voice(clip_id: String) -> bool:
	var stream := _load_trivia_stream(clip_id)
	if stream == null:
		return false
	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.play()
	_update_ducking()
	return true


func stop_trivia_voice() -> void:
	if _voice_player != null and _voice_player.playing:
		_voice_player.stop()
		_update_ducking()


func is_trivia_voice_playing() -> bool:
	return _voice_player != null and _voice_player.playing


func _load_trivia_stream(clip_id: String) -> AudioStream:
	if clip_id.is_empty():
		return null
	var stream := _load_stream(TRIVIA_VOICE_PATH % clip_id)
	if stream != null:
		return stream
	for suffix in ["_facil", "_reto"]:
		if clip_id.ends_with(suffix):
			return _load_stream(TRIVIA_VOICE_PATH % clip_id.trim_suffix(suffix))
	return null


## La música baja de inmediato mientras el diálogo está en pantalla.
func set_dialogue_open(is_open: bool) -> void:
	_is_dialogue_open = is_open
	_update_ducking()


func _update_ducking() -> void:
	_set_ducking(_is_dialogue_open or PromptNarrator.is_speaking())


func _set_ducking(is_active: bool) -> void:
	if is_active == _is_ducking:
		return
	_is_ducking = is_active
	if _duck_tween != null:
		_duck_tween.kill()
	var bus := AudioServer.get_bus_index(&"Music")
	if bus < 0:
		return
	var target_db := DUCK_DB if is_active else MUSIC_BASE_DB
	_duck_tween = create_tween()
	_duck_tween.tween_method(func(volume: float) -> void: AudioServer.set_bus_volume_db(bus, volume),
			AudioServer.get_bus_volume_db(bus), target_db, DUCK_SECONDS)


func _load_stream(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) as AudioStream if ResourceLoader.exists(path) else null
	return _streams[path]
