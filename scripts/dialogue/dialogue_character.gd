class_name DialogueCharacter
extends Resource
## Un personaje que habla en los diálogos. Su dibujo para una expresión se busca, en este orden:
## `portraits`, un archivo con el nombre de la expresión en `portraits_folder` (basta con dejarlo
## ahí) y, si no hay, la figura base: la animada (`rig_scene`) o `default_portrait`.

enum StageSide { LEFT, RIGHT }

const DEFAULT_EXPRESSION := &"default"
const PORTRAIT_EXTENSIONS: Array[String] = ["webp", "png"]

@export var id: StringName
@export var display_name: String = ""
@export var default_side: StageSide = StageSide.LEFT

@export_group("Nombre")
@export var name_plate_color: Color = Color("176c91")
@export var name_text_color: Color = Color.WHITE

@export_group("Retratos")
## Figura base, de cuerpo entero.
@export var default_portrait: Texture2D
## Figura base animada (respira y parpadea). Opcional; debe tener la proporción de `default_portrait`.
@export var rig_scene: PackedScene
@export var portraits: Dictionary[StringName, Texture2D] = {}
@export_dir var portraits_folder: String = ""


## El dibujo propio de esa expresión, o nulo si todavía no existe.
func get_expression_portrait(expression: StringName) -> Texture2D:
	if portraits.get(expression) != null:
		return portraits[expression]
	if portraits_folder.is_empty() or expression == DEFAULT_EXPRESSION:
		return null
	for extension in PORTRAIT_EXTENSIONS:
		var path := "%s/%s.%s" % [portraits_folder, expression, extension]
		if ResourceLoader.exists(path, "Texture2D"):
			return load(path) as Texture2D
	return null


func get_portrait(expression: StringName) -> Texture2D:
	var portrait := get_expression_portrait(expression)
	return portrait if portrait != null else default_portrait


func is_valid() -> bool:
	return not String(id).is_empty() and not display_name.is_empty() and default_portrait != null
