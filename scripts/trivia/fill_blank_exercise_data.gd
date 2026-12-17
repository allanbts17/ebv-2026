class_name FillBlankExerciseData
extends ChoiceExerciseData
## «Completa la frase» (GDD §8): una frase corta con un espacio y dos o tres palabras para
## llenarlo. Comparte reglas y escena de selección con «Escoge la mejor opción»: se comprueba al
## tocar. Al acertar, la frase se muestra entera.

## Marca del espacio dentro de `sentence`.
const BLANK := "___"

## Frase con un único espacio marcado con `BLANK`, por ejemplo «El sol sale por el ___.».
@export_multiline var sentence: String = ""


func get_format_name() -> String:
	return "Completa la frase"


## Texto antes y después del espacio.
func get_sentence_parts() -> PackedStringArray:
	return sentence.split(BLANK)


func get_filled_sentence() -> String:
	return sentence.replace(BLANK, options[correct_index])


func is_valid() -> bool:
	return super() and sentence.count(BLANK) == 1 and not has_images()
