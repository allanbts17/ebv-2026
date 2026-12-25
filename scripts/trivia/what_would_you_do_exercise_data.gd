class_name WhatWouldYouDoExerciseData
extends ChoiceExerciseData
## «¿Qué harías tú?» (GDD §11): la consigna cuenta una situación cotidiana y cada opción es una
## acción; una sola refleja el valor de la zona. Comparte reglas con «Escoge la mejor opción» y
## añade la viñeta de la situación. Casi nunca lleva pista (`hint` vacío).

## Opcional: dibujo de la situación. Vacío = solo la consigna.
@export var situation_image: Texture2D


func get_format_name() -> String:
	return "¿Qué harías tú?"


func has_situation_image() -> bool:
	return situation_image != null
