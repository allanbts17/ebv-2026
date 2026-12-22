class_name SealedLetter
extends RefCounted
## Reglas para abrir la Carta Sellada, sin interfaz: el niño elige un sello y toca la frase que
## completa. Cada sello y cada frase se nombran por el índice de su nivel, así que un sello encaja
## en la frase de su mismo índice.
## - Si encaja, la frase queda resuelta y ya no cambia.
## - Si no, el sello vuelve a la bandeja. Tras dos errores se ofrece ayuda, que señala un sello y
##   su frase para que el niño los coloque. Al encajar un sello la cuenta empieza de nuevo.

enum Outcome { IGNORED, CORRECT, WRONG }

const NONE := -1

var _solved: Array[bool] = []
var _selected: int = NONE
var _last_wrong_seal: int = NONE
var _attempts := AttemptTracker.new()


func _init(seal_count: int) -> void:
	_solved.resize(seal_count)
	_solved.fill(false)


func get_selected_seal() -> int:
	return _selected


func is_solved(index: int) -> bool:
	return _solved[index]


func count_solved() -> int:
	return _solved.count(true)


func is_open() -> bool:
	return count_solved() == _solved.size()


func is_help_available() -> bool:
	return _attempts.is_help_available() and not is_open()


## Elige el sello, o lo suelta si ya estaba elegido. Devuelve falso si ya está colocado.
func select_seal(seal: int) -> bool:
	if _solved[seal]:
		return false
	_selected = NONE if _selected == seal else seal
	return true


## Coloca el sello elegido en la frase. Sin sello elegido, o en una frase resuelta, no pasa nada.
func touch_phrase(phrase: int) -> Outcome:
	if _selected == NONE or _solved[phrase]:
		return Outcome.IGNORED
	var seal := _selected
	_selected = NONE
	if seal != phrase:
		_last_wrong_seal = seal
		_attempts.register_failure()
		return Outcome.WRONG
	_solved[phrase] = true
	_last_wrong_seal = NONE
	_attempts.reset()
	return Outcome.CORRECT


## Sello que conviene señalar en la ayuda: el elegido, el último que no encajó o el primero libre.
func get_help_seal() -> int:
	if _selected != NONE:
		return _selected
	if _last_wrong_seal != NONE:
		return _last_wrong_seal
	return _solved.find(false)
