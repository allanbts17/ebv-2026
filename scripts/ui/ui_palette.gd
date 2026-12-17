class_name UiPalette
extends RefCounted
## Colores aprobados de la identidad visual (DESIGN.md §3). Los botones y tarjetas reproducen
## `res://assets/ui/palette.json`; una prueba comprueba que ambos coinciden. Los tonos de
## superficie salen de los prototipos HTML aprobados.

const PALETTE_JSON_PATH := "res://assets/ui/palette.json"

## Texto principal (chocolate). Solo sobre dorado, crema y arena claros.
const INK := Color("594332")
const WHITE := Color("ffffff")

## Fondo del área de juego y papel de las tarjetas de consigna.
const SAND := Color("f9e5be")
const CREAM := Color("fff7e6")
const PAPER := Color("fffdf4")
const PAPER_EDGE := Color("d8bb8a")
const PAPER_SHADOW := Color("d0ad7355")
## Fondo exterior cuando la ventana es más ancha que el área de juego.
const LETTERBOX := Color("263f3b")

## Contorno de foco y de ayuda (azul de los prototipos).
const FOCUS := Color("176c91")

const BUTTONS := {
	"gold": {"top": Color("ffd988"), "bottom": Color("f5b83d"), "edge": Color("b77b23"), "text": INK},
	"blue": {"top": Color("237da2"), "bottom": Color("176c91"), "edge": Color("104b68"), "text": WHITE},
	"green": {"top": Color("397d32"), "bottom": Color("32772d"), "edge": Color("22551f"), "text": WHITE},
	"coral": {"top": Color("b94e32"), "bottom": Color("b3452b"), "edge": Color("80301d"), "text": WHITE},
	"neutral": {"top": Color("fff2d6"), "bottom": Color("e7d5b5"), "edge": Color("a68a62"), "text": INK},
}

const CARDS := {
	"normal": {"fill": Color("fffdf4"), "edge": Color("d8bb8a"), "text": INK},
	"selected": {"fill": Color("d9f3ff"), "edge": Color("36a5ce"), "text": Color("123347")},
	"correct": {"fill": Color("e1f3d4"), "edge": Color("65b957"), "text": Color("173b19")},
	"wrong": {"fill": Color("ffe1d5"), "edge": Color("ef7957"), "text": Color("542218")},
	"help": {"fill": Color("fff1b3"), "edge": Color("e8a72b"), "text": INK},
}
