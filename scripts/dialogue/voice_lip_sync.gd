class_name VoiceLipSync
extends RefCounted
## Controla la forma de la boca durante la voz de los diálogos.
## Soporta dos modos intercambiables:
## - `CARTOON_VISEMES`: usa los timelines de visemas en español (`lipsync.json`, frames `0..7`:
##   cerrada/M-B-P, L/T/D/N/S, A media, A grande, O, U/W, E/I, F/V), sincronizados con
##   `AudioStreamPlayer.get_playback_position()` (100% exacto también en Web/PWA).
## - `VOLUME`: lee el pico en tiempo real del bus `Voice` y mapea a apertura `0..3`.

enum Mode { CARTOON_VISEMES, VOLUME }

const VOICE_BUS_NAME := &"Voice"
const CUES_PATH := "res://assets/audio/dialogues/lipsync.json"
const MIN_DB := -44.0
const MAX_DB := -6.0
const ATTACK_SPEED := 32.0
const RELEASE_SPEED := 18.0
const HYSTERESIS := 0.04
## Umbrales de nivel normalizado (0..1) para pasar a entreabierta (1), media (2) y muy abierta (3).
const OPEN_THRESHOLDS: Array[float] = [0.10, 0.34, 0.64]

static var _cached_clips: Dictionary = {}
static var _cache_loaded: bool = false

var mode: Mode = Mode.CARTOON_VISEMES

var _level: float = 0.0
var _frame: int = -1
var _bus_index: int = -1
var _clip_id: String = ""
var _current_cues: Array = []


func _init(bus_name: StringName = VOICE_BUS_NAME) -> void:
	_bus_index = AudioServer.get_bus_index(bus_name)


func reset() -> void:
	_level = 0.0
	_frame = -1


## Asocia el clip de audio actual (p. ej. `"intro_juego_01_sofia"`) para buscar sus visemas.
func set_clip(clip_id: String) -> void:
	_clip_id = clip_id
	_current_cues = []
	if clip_id.is_empty():
		return
	var clips := _load_clips()
	var found: Variant = clips.get(clip_id, null)
	if found is Array:
		_current_cues = found as Array


func has_viseme_cues() -> bool:
	return not _current_cues.is_empty()


## Devuelve el frame de boca para este instante (`0..7`), o `-1` cuando está en reposo.
func sample(delta: float, is_speaking: bool, playback_position: float = 0.0) -> int:
	if not is_speaking:
		reset()
		return -1
	if mode == Mode.CARTOON_VISEMES and not _current_cues.is_empty():
		_frame = sample_cues(_current_cues, playback_position)
		return _frame
	return sample_from_bus(delta, true)


## Lee el pico actual del bus de voz y devuelve el frame de boca (`0..3`), o `-1` en reposo.
func sample_from_bus(delta: float, is_speaking: bool) -> int:
	if not is_speaking:
		reset()
		return -1
	if _bus_index < 0:
		_bus_index = AudioServer.get_bus_index(VOICE_BUS_NAME)
	var peak_db := -200.0
	if _bus_index >= 0:
		peak_db = maxf(
				AudioServer.get_bus_peak_volume_left_db(_bus_index, 0),
				AudioServer.get_bus_peak_volume_right_db(_bus_index, 0))
	return update_from_db(peak_db, delta)


## Actualiza el suavizado y el frame de boca a partir de un volumen en decibelios.
func update_from_db(peak_db: float, delta: float) -> int:
	var target := clampf((peak_db - MIN_DB) / (MAX_DB - MIN_DB), 0.0, 1.0)
	var speed := ATTACK_SPEED if target > _level else RELEASE_SPEED
	var weight := clampf(delta * speed, 0.0, 1.0)
	_level = lerpf(_level, target, weight)
	_frame = _map_level_to_frame(_level, maxi(_frame, 0))
	return _frame


func get_level() -> float:
	return _level


func get_mouth_frame() -> int:
	return _frame


## Busca en una lista ordenada de pares `[tiempo_seg, frame]` el visema activo en `position_sec`.
static func sample_cues(cues: Array, position_sec: float) -> int:
	if cues.is_empty():
		return 0
	var lo := 0
	var hi := cues.size() - 1
	var best := 0
	while lo <= hi:
		var mid := (lo + hi) >> 1
		var entry: Array = cues[mid]
		if float(entry[0]) <= position_sec:
			best = mid
			lo = mid + 1
		else:
			hi = mid - 1
	var chosen: Array = cues[best]
	return int(chosen[1])


static func _load_clips() -> Dictionary:
	if _cache_loaded:
		return _cached_clips
	_cache_loaded = true
	if not FileAccess.file_exists(CUES_PATH):
		return _cached_clips
	var raw := FileAccess.get_file_as_string(CUES_PATH)
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		var clips: Variant = (parsed as Dictionary).get("clips", null)
		if clips is Dictionary:
			_cached_clips = clips as Dictionary
	return _cached_clips


static func _map_level_to_frame(level: float, previous_frame: int) -> int:
	var next_frame := 0
	for i in OPEN_THRESHOLDS.size():
		var threshold := OPEN_THRESHOLDS[i]
		if previous_frame > i:
			threshold -= HYSTERESIS
		if level >= threshold:
			next_frame = i + 1
	return next_frame
