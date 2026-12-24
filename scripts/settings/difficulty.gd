class_name Difficulty
extends RefCounted
## Los dos modos por rango de edad (GDD, «Reglas comunes»). Juegan los mismos ejercicios y cambia el
## apoyo: «Fácil» lleva pistas y lectura automática; «Reto» no. El identificador se guarda en
## los ajustes y da nombre al archivo de avance: no cambiarlo después de publicar el juego.

const JUNIOR: StringName = &"junior"
const SENIOR: StringName = &"senior"
const ALL: Array[StringName] = [JUNIOR, SENIOR]

const NAMES: Dictionary[StringName, String] = { JUNIOR: "Fácil", SENIOR: "Reto" }
const AGES: Dictionary[StringName, String] = { JUNIOR: "5 a 9 años", SENIOR: "10 a 14 años" }


static func is_valid(difficulty: StringName) -> bool:
	return ALL.has(difficulty)


static func get_display_name(difficulty: StringName) -> String:
	return NAMES[difficulty]


static func get_ages(difficulty: StringName) -> String:
	return AGES[difficulty]


## «Fácil» juega con apoyos: lectura automática, pista escrita, señales y símbolos guía.
static func shows_guides(difficulty: StringName) -> bool:
	return difficulty == JUNIOR


## «Fácil · 5 a 9 años».
static func get_caption(difficulty: StringName) -> String:
	return "%s · %s" % [get_display_name(difficulty), get_ages(difficulty)]
