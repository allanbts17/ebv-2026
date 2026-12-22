# Auditoría técnica QA · EBV 2026 — 22 de diciembre de 2026

## 1. Identificación y alcance

- Repositorio: `allanbts17/ebv-2026`.
- Rama permanente de auditoría: `qa/audit`, creada desde `main`.
- Commit auditado (inmutable): [`6fc4c8ee02fe7cc43b2fb07f36ad69cb613ada04`](https://github.com/allanbts17/ebv-2026/commit/6fc4c8ee02fe7cc43b2fb07f36ad69cb613ada04), «feat(juego): añadir pantallas auxiliares y menú de opciones (fase 7)».
- Fecha: 2026-12-22 (Panamá). Entorno Linux, Godot 4.8.stable.official.6b1d9928d, GDScript, modo headless.
- Fuentes de requisitos: `docs/CLAUDE.md`, `docs/El cofre del tesoro - Reglas de trivia.md`, `docs/Planificacion_Trivias_EBV_2026.md`, `DESIGN.md` y bitácora del repositorio. La versión actual del repositorio prevalece sobre documentos históricos.
- Alcance: unitarias, integración, funcionales y casos límite, regresión, análisis estático y calidad. No se modificó código de producción, recursos ni pruebas en el commit del informe. No se mezcló la rama con main.

**Dictamen: fase 7 estable en los recorridos cubiertos, con excepciones que deben resolverse antes de cargar y distribuir la expedición definitiva.** La batería existente pasó; los casos adversos añadidos revelan fallos que aquella no cubre. No equivale a certificación de producción ni de plataforma.

| Prioridad | Cantidad | Criterio |
|---|---:|---|
| High | 4 | Impide implementar retos definitivos sin cambios o compromete la integridad/recuperación del avance. |
| Medium | 6 | Afecta validación, legibilidad, cumplimiento de diseño o prevención de regresiones; corregir antes de publicación. |
| Low | 3 | Deuda de mantenibilidad, aislamiento de pruebas o documentación. |
| **Total** | **13** | Los pendientes de alcance ya reconocidos se enumeran aparte. |

## 2. Resultados de las cinco categorías

| Categoría | Método y alcance | Resultado |
|---|---|---|
| 1. Unitarias | Sondas independientes sobre modelos sin UI (intentos, canastas, orden, pareo, búsqueda, carta, progreso), validación de datos y estados límite. Se ejecutaron sin framework externo mediante un script local SceneTree. | Reglas normales correctas (32 comprobaciones unitarias U01–U31, U19 ejecutada dos veces); fallos de validación y persistencia en los casos P01–P07. |
| 2. Integración | Instanciación de vistas de 26 recursos de trivia de laboratorio; los 12 formatos aparecen en la fábrica; expedición de prueba, guardado/carga, ajustes y flujos de juego. | 60 comprobaciones suplementarias de integración correctas, incluidas 52 de validación/fábrica, más pruebas de flujo. Fallo inducido de escritura: el jugador avanza sin persistir. |
| 3. Funcionales y casos límite | 12 formatos, reinicio, ayuda tras dos errores, doble toque, punto bloqueado, repetición, pausa, salida, opción de dificultad, sellos y carta. Se contrastó el contrato de datos con el guion de 150 ejercicios. | Flujos de prueba correctos; incompatibilidades reales con conteo 11+1, distractores, datos inválidos, texto largo y guardado adverso. |
| 4. Regresión | Las 18 escenas de prueba existentes (13 laboratorio incluyendo punto, 4 juego, 1 UI) en el commit actual; clics enviados al viewport, aserciones originales preservadas. | 18/18 completas; 1.427 comprobaciones exitosas, 0 fallidas, 0 errores de script. No se ejecutó una comparación binaria contra una revisión anterior ni una evaluación visual por captura. |
| 5. Análisis estático y calidad | Importación, arranque, carga de todos los GDScript, escenas y recursos .tres; inspección del diseño de datos, señales, ciclo de vida, flujo y persistencia. | 121 scripts + 57 escenas + 35 recursos = 213 cargas correctas; 0 fallos de carga después de importar. Arquitectura razonablemente modular; deficiencias detalladas abajo. No se midió cobertura de líneas ni memoria y no se ejecutó un linter externo. |

### 2.1 Batería de regresión existente

| Escena (en `tests/`) | Comprobaciones OK | Fallos | Código de salida |
|---|---:|---:|---:|
| game/auxiliary_test.tscn | 105 | 0 | 0 |
| game/difficulty_test.tscn | 63 | 0 | 0 |
| game/game_flow_test.tscn | 265 | 0 | 0 |
| game/sealed_letter_test.tscn | 166 | 0 | 0 |
| lab/choice_flow_test.tscn | 39 | 0 | 0 |
| lab/count_share_flow_test.tscn | 73 | 0 | 0 |
| lab/fill_blank_flow_test.tscn | 37 | 0 | 0 |
| lab/pairing_flow_test.tscn | 52 | 0 | 0 |
| lab/point_flow_test.tscn | 72 | 0 | 0 |
| lab/scene_build_flow_test.tscn | 80 | 0 | 0 |
| lab/scene_search_flow_test.tscn | 63 | 0 | 0 |
| lab/select_all_flow_test.tscn | 62 | 0 | 0 |
| lab/spot_difference_flow_test.tscn | 67 | 0 | 0 |
| lab/story_order_flow_test.tscn | 49 | 0 | 0 |
| lab/what_would_you_do_flow_test.tscn | 115 | 0 | 0 |
| lab/who_is_flow_test.tscn | 38 | 0 | 0 |
| lab/word_order_flow_test.tscn | 57 | 0 | 0 |
| ui/theme_test.tscn | 24 | 0 | 0 |
| **Total** | **1.427** | **0** | **18/18 OK** |

Se contó cada línea `  ok` de salida, incluidas las verificaciones finales del recorrido y del contador de errores de script, no solo las pruebas a nivel de archivo. Las cantidades reflejan la ejecución real, no las cifras históricas de la bitácora. `point_flow_test` produjo la advertencia esperada al cargar un JSON deliberadamente dañado.

### 2.2 Sondas suplementarias

99 comprobaciones ejecutadas: 92 correctas, 7 fallidas (P01–P07). No se suman a la batería de regresión; son distintas, aunque incluyen ámbitos solapados. Además se ejecutaron dos comprobaciones dirigidas de integración/geometry, ambas reprodujeron un problema (H04, M01).

| Caso | Resultado observado | Hallazgo |
|---|---|---|
| P01: progreso con `done=999` y `completed=false` | Saneamiento no ocurre; empieza en índice 2, done sigue en 999 y registrar el índice 2 devuelve false. | H03 |
| P02: reparto real [11, 1] | `CountShareExerciseData.is_valid()` devuelve false. | H01 |
| P03: 4 piezas, 3 destinos válidos + distractor | `SceneBuildExerciseData.is_valid()` devuelve false. | H02 |
| P04: recurso genérico con prompt y sin formato | `TriviaExerciseData.is_valid()` devuelve true pese a que su fábrica no lo admite. | M03 |
| P05: opción correcta vacía | `ChoiceExerciseData.is_valid()` devuelve true. | M04 |
| P06: palabra «A-2» | `WordOrderExerciseData.is_valid()` devuelve true. | M04 |
| P07: dos zonas idénticas en búsqueda | `SceneSearchExerciseData.is_valid()` devuelve true. | M02 |
| S08: ruta de guardado sin directorio padre | Error 7, avance en memoria e índice 1, diálogo cerrado; al cargar, avance 0. | H04 |
| S09: opción larga de N2-P3-E3 Difícil | Tarjeta 112 unidades; contenido 182; no contenido dentro de tarjeta, rectángulo de texto interseca insignia. | M01 |

## 3. Hallazgos High

### H01 · Cuenta y reparte rechaza la distribución requerida 11+1
**Confirmado (P02).** `scripts/trivia/count_share_exercise_data.gd:7-9,48-59` impone MAX_TARGET=6 y rechaza cualquier objetivo superior. El guion, `docs/Planificacion_Trivias_EBV_2026.md:1145-1165`, pide en N4-P1-E2 Difícil 11 varas en el soporte común y 1 en el central. Reproducir con un recurso CountShareExerciseData, prompt no vacío, basket_names=["Soporte común","Lugar central"], basket_targets=[11,1] y extra_tokens=2: is_valid() == false. `LevelData.is_valid` y `ExpeditionData.is_valid` propagan esa invalidez.

**Impacto:** no se puede introducir fielmente el ejercicio definitivo; el inicio señala expedición inválida. **Corrección sugerida:** admitir la cantidad requerida (con límite total sensato), ajustar la representación de fichas (`scenes/trivia/count_share/basket_tokens.gd:27-41`) y comprobar las cantidades 0, 1, 6, 11, 12, sobrantes y devolución. Aceptación: completar N4-P1-E2 en ambas dificultades, con ayuda y sin ayuda, en retrato.

### H02 · Arma la escena no implementa distractores ni admite 5 piezas
**Confirmado (P03).** `scripts/trivia/scene_build_exercise_data.gd:9-10,45-60` exige igual cantidad de piezas y destinos, mismo multiconjunto de clases y máximo 4 piezas. `scenes/trivia/scene_build/scene_build_exercise.gd:44-56,83-96,196-211` dimensiona los lugares desde el número de piezas. En N1-P5-E3 Difícil, cuatro piezas y tres destinos válidos producen is_valid() == false. También afectados N2-P5-E3 (5 piezas/4 válidas), N3-P5-E3 (3/2), N4-P5-E3 (4/3), N5-P5-E3 (4/3): guion líneas 406, 757, 1108, 1459, 1810.

**Impacto:** los cinco retos finales Difícil no se representan conforme al guion. **Corrección:** desacoplar cantidad de lugares y bandeja, permitir piezas sobrantes y validar que todos los lugares puedan completarse; confirmar por ocupación de destinos y no por cantidad de piezas. Probar elegir el distractor, recolocar, resolver solo los lugares, ayuda, reinicio, cinco piezas y doble toque.

### H03 · Un progreso semánticamente corrupto puede dejar un punto sin avance persistido
**Confirmado (P01).** `scripts/progress/progress_store.gd:34-46` solo verifica la estructura general; `scripts/progress/expedition_progress.gd:59-63,158-170,183-199` acepta cualquier done numérico no negativo y limita el índice mostrado sin sanearlo.
Reproducción: en un progreso nuevo para el primer punto de N1 Fácil (tres ejercicios), guardar JSON válido con `points: {"prueba_nivel_1/0":{"done":999,"completed":false}}`; cargar. La sonda obtuvo `get_start_exercise=2`, `get_completed_exercises=999`, `record_exercise(level,0,2)=false`. El índice en memoria se muestra, pero el modelo no registra el acierto; `PointSession` sigue avanzando y puede incluso mostrar el fin de punto sin que este esté completado, por las líneas 81-83 y 107-117.

**Impacto:** punto que no desbloquea el siguiente, avance incoherente al reabrir y pérdida de confianza. La prueba existente `tests/lab/point_flow_test.gd:69-81` cubre JSON sintácticamente inválido, no estos estados. **Corrección:** validación de esquema y coherencia contra los recursos de la dificultad al cargar (claves y rangos, entero exacto, orden de puntos, carta/sellos). Definir política de recuperación y versiones; nunca mostrar éxito si record_exercise falló. Probar archivos truncados, negativos, fraccionarios, fuera de rango, claves desconocidas y estados incompatibles.

### H04 · Fallo de escritura silencioso para el jugador
**Confirmado (S08).** `scripts/progress/progress_store.gd:49-62` devuelve false si falla FileAccess.open, pero `scenes/point/point_session.gd:81-83,107-117` ignora ese resultado y continúa. Patrón similar en `scenes/game/game_flow.gd:154-156,340-361,393-395`. Sonda: instanciar GameFlow con `progress_path_format="user://non_existent_directory/progress_%s.json"`, resolver el primer ejercicio (emitir pressed de tarjeta correcta y Continuar). Consola: «No se pudo guardar ... (error 7)»; índice siguiente=1, memory_done=1, dialog=false; recarga=0. Ruta inducida de forma aislada, no fallo normal en el entorno.

**Impacto:** el niño cree haber guardado y pierde el avance al cerrar si hubo error de almacenamiento; el mismo riesgo afecta sellos/carta. Riesgo adicional no simulado: escritura directa sobre el archivo sin reemplazo atómico ni copia, vulnerable a interrupciones. **Corrección:** detectar todos los fallos, informar con reintento y preservar la última versión válida; escribir temporal y reemplazar verificando error. En web comprobar persistencia efectiva. Agregar prueba de carpeta ausente/escritura denegada y comportamiento ante cierre durante guardado.

## 4. Hallazgos Medium

### M01 · Opciones largas no caben en las tarjetas comunes
**Confirmado geométricamente (S09); ya anotado como pendiente en docs/CLAUDE.md:62.** `scenes/trivia/choice/choice_exercise.gd:68-74` no llama fit_height_to_content; `scenes/trivia/choice/choice_card.gd:59-69` ofrece esa solución y `choice_card.tscn:8-23` fija un mínimo de 112. En la sonda se introdujeron las opciones reales de N2-P3-E3 Difícil (planificación 615-623), se marcó correcta la opción larga y se midieron rectángulos en retrato 540×960, área lógica 720×1280. Tarjeta tamaño (676,112); contenido (640,182), fuera de tarjeta; texto (566,144) interseca área de insignia. No se capturó imagen, por lo que no se afirma un resultado de render visual real.

**Corrección:** ajustar alturas y reservar área de estado dentro de la columna; manejar textos largos sin que el pie quede fuera. Probar textos definitivos en todas las variantes, los estados de acierto, error y ayuda, en retrato y ancho.

### M02 · La validación de zonas acepta objetivos superpuestos
**Confirmado en datos (P07); bloqueo de UI es riesgo, no reproducido mediante toques.** `scripts/trivia/scene_search_exercise_data.gd:26-36` admite dos Rect2 exactamente iguales. `scenes/trivia/scene_search/scene_search_exercise.gd:136-145,165-176` crea controles táctiles incluso ampliados a 96 unidades, que pueden taparse entre sí. Aplica también a SpotDifference por herencia. **Corrección:** validar superposición y separación mínima después de escalar en los tamaños objetivo; avisar al cargar las coordenadas y añadir prueba real de toque de cada objetivo.

### M03 · Se acepta un formato base que la fábrica no soporta
**Confirmado en datos (P04).** `scripts/trivia/trivia_exercise_data.gd:13-18` considera válido un recurso base con prompt; `scripts/progress/point_data.gd:17-23` puede aceptarlo; `scenes/trivia/trivia_view_factory.gd:19-45` no tiene escena para ese subtipo base y devuelve null. `scenes/trivia/trivia_round.gd:73-92,108-115` asume vista no nula. Adicionalmente, `scenes/game/game_flow.gd:57-64` registra la expedición inválida, pero continúa. **Impacto:** una carga incorrecta de contenido puede provocar errores en tiempo de ejecución. **Corrección:** contrato de formatos registrados, validate_expedition previo a abrir, manejo visible de recurso inválido sin intentar instanciar. Prueba con recurso base, null, tipo desconocido y expedición incompleta.

### M04 · Validación permisiva de opciones vacías y caracteres
**Confirmado (P05–P06).** `scripts/trivia/choice_exercise_data.gd:31-40` valida cantidad, índice e imágenes pero no texto (correcta vacía admitida). `scripts/trivia/word_order_exercise_data.gd:29-32` solo comprueba longitud y espacio ASCII; acepta «A-2». `scripts/trivia/select_all_exercise_data.gd:50-62` tampoco descarta opciones vacías. **Corrección:** contrastar textos con strip_edges, opciones visibles no ambiguas, caracteres admitidos en palabras y normalización Unicode de tildes; añadir casos inválidos y recursos de prueba en ambos idiomas/dificultades según aplique.

### M05 · Pareo y Elige todas no soportan las imágenes previstas para Fácil
**Confirmado por inspección de contrato.** Planificación: líneas 25, 33, 39, 167, 283, 518 y 587, entre otras, requieren imágenes. `scripts/trivia/pairing_exercise_data.gd:10-11`, `scenes/trivia/pairing/pairing_exercise.gd:66-75`, `scenes/trivia/pairing/pairing_item.gd:27-30` solo admiten texto. `scripts/trivia/select_all_exercise_data.gd:9-14` y `scenes/trivia/select_all/select_all_exercise.gd:106-113` tampoco pasan texturas a las tarjetas, aunque ChoiceCard sí admite imagen. **Impacto:** reduce el apoyo visual del grupo de 5–9 años o exige cambiar el guion sin autorización. **Corrección:** extender datos y vistas con imágenes opcionales, obligarlas mediante validación de contenido Fácil cuando el guion lo indica; comprobar textos, iconos y área táctil.

### M06 · Regresión no automatizada de forma reproducible en CI/headless original
**Confirmado.** No hay workflow activo versionado en `.github/workflows/` ni lanzador común en el commit. `tests/flow_test_base.gd:104-107` espera frame_post_draw; en headless la prueba original theme_test se quedó esperando después de 20 comprobaciones y timeout de 25 s. Para completar esta auditoría se sustituyó únicamente esa función de captura en una copia temporal por dos fotogramas de proceso; se preservaron todas las aserciones. **Corrección:** añadir modo headless sin captura en el harness, runner que unifique resultados, timeout, XDG/user:// aislado, y GitHub Actions con Godot 4.8. Separar una tarea con servidor gráfico virtual para capturas y regresión visual. Incorporar sondas P01–P07 como pruebas permanentes cuando se corrijan.

## 5. Hallazgos Low

### L01 · Laboratorio comparte ruta de estado entre pruebas
`tests/lab/lab_flow_test.gd:8,14-17` usa test_progreso.json para todos los recorridos de laboratorio y lo borra al iniciar. Las pruebas de juego ya usan su identificador propio (`tests/game/game_flow_test_base.gd:15-25`). No se observó interferencia en esta ejecución porque se aisló XDG_DATA_HOME por escena. **Recomendación:** nombrar cada archivo de laboratorio por prueba, incluidos archivos de trabajo auxiliares y capturas; mantener aislamiento también en CI.

### L02 · GameFlow reúne muchas responsabilidades
`scenes/game/game_flow.gd` contiene 439 líneas, construcción de pantallas, ajustes, guardado de recompensas, navegación, diálogos, pausa y lectura. Funciona en las pruebas y no es necesario reescribirlo ahora. **Recomendación:** extraer colaboradores pequeños (servicio de persistencia/ajustes y navegación) cuando crezca la complejidad; preservar las señales tipadas y no fragmentar sin necesidad. Priorizar tests de contrato antes de refactorizar.

### L03 · Comentarios de PointSession no reflejan la decisión de salida de fase 7
`scenes/point/point_session.gd:3-5` dice que solo se registra al pulsar Continuar, «nunca antes»; la implementación de 67-78 guarda también al salir confirmado si ya estaba resuelto, según la decisión documentada en docs/CLAUDE.md y BITACORA. **Recomendación:** sincronizar el contrato de la clase con la regla real, mantener los tests actuales de pausa y salida.

## 6. Cobertura, arquitectura y pendientes de alcance

Fortalezas: modelos RefCounted sin UI, recursos tipados, datos separados de escenas, señales tipadas y reutilización de vistas en los formatos derivados; protección de doble toque, aislamiento de progreso por edad y separación de ajustes. La batería previa prueba gran parte de lo construido. Revisión SOLID/POO cualitativa, no puntuación automática.

Pendientes de entrega **ya declarados** en docs/CLAUDE.md:56-66, no sumados a los 13 hallazgos:
- La escena principal (`scenes/game/game.tscn:4,19`) apunta a data/expedicion_prueba. La expedición validada tiene cinco niveles, **39 ejercicios referenciados en Fácil y 35 en Difícil (20 recursos distintos por dificultad)**; solo nivel 1 tiene senior_points propios y los otros reutilizan Fácil. El plan prescribe 75+75. Esta es una limitación de alcance deliberada de fase 7; no son 150 ejercicios reales auditados. Antes de liberar, validar exactamente 5×5×3 por dificultad, 150 ejercicios con arte/soluciones, sin fallback involuntario ni duplicación no prevista.
- Arte definitivo de diferencias y otras trivias, efectos de sonido y audio automático recomendado en Fácil.
- No hay export_presets.cfg versionado. No se probaron exportación Web/PWA, persistencia real del navegador/uso sin conexión, Android táctil, botón atrás, dispositivos reales, voz del sistema, rendimiento ni revisión visual de capturas. La falta de display gráfico no constituye un fallo del juego. Estos son requisitos de verificación antes de distribución.

## 7. Reproducción y limitaciones metodológicas

1. Checkout exacto del commit indicado; instalar Godot 4.8. `godot --headless --path . --editor --import --quit` terminó 0. La primera importación fría emitió mensajes de fuentes y texturas aún no importadas al cargar el tema custom; tras finalizar, una segunda importación terminó 0 sin errores/advertencias y se cargaron los 213 archivos. `godot --headless --path . --quit-after 120` terminó 0 sin errores.
2. En el entorno Linux no había display utilizable; Xorg no pudo abrir sockets. El test original de UI headless se detuvo al esperar la captura. En copia local se reemplazó SOLO el cuerpo de `FlowTestBase._screenshot` (líneas 104–107) por `await _frames(2)` y parámetro `_file_name`. No se modificaron aserciones, reglas, escenas ni datos. Todos los cambios temporales y el cambio generado por importación de icon.svg.import se revirtieron antes de publicar.
3. Ejecutar cada escena de la tabla en headless, con directorio XDG_DATA_HOME diferente y timeout 150s, máximo cuatro procesos en paralelo:

```bash
export XDG_DATA_HOME="$(mktemp -d)"
timeout 150 godot --headless --path . --max-fps 120 res://tests/game/auxiliary_test.tscn
```

   Repetir por cada escena y consultar código de salida, línea Resultado y SCRIPT ERROR. Para la ejecución gráfica original, no omitir capturas y ejecutar `godot --path . res://tests/game/auxiliary_test.tscn` con display. En esta auditoría los cálculos de layout sí se ejercitaron, pero no hubo validación visual de píxeles.
4. Las sondas extra se ejecutaron como scripts SceneTree locales mediante `godot --headless --path . --script /ruta/probe.gd`, con archivos user:// exclusivos. La tabla 2.2 y las referencias de cada hallazgo detallan entradas y resultados reproducibles. Ejemplo mínimo de los tres casos principales de validación y persistencia (ejecutar dentro de un SceneTree, tras importar):

```gdscript
var count := CountShareExerciseData.new()
count.prompt = "Reparte las 12 varas."
count.basket_names = ["Soporte común", "Lugar central"]
count.basket_targets = [11, 1]
print(count.is_valid()) # false; esperado true

var build := SceneBuildExerciseData.new()
build.prompt = "Arma el Arca"
var tex := load("res://assets/arca/arca-base.webp") as Texture2D
build.base_image = tex
build.piece_names = ["tapa", "izquierdo", "derecho", "distractor"]
build.piece_images = [tex, tex, tex, tex]
build.piece_kinds = ["tapa", "izq", "der", "otro"]
build.slot_areas = [Rect2(0,0,0.1,0.1), Rect2(0.3,0,0.1,0.1), Rect2(0.6,0,0.1,0.1)]
build.slot_kinds = ["tapa", "izq", "der"]
print(build.is_valid()) # false; esperado true

var expedition := load("res://data/expedicion_prueba/expedicion_prueba.tres") as ExpeditionData
var level := expedition.get_level(0)
var damaged := ExpeditionProgress.from_dict({
    ExpeditionProgress.point_key(level, 0): {"done":999, "completed":false}
})
var idx := damaged.get_start_exercise(level, 0)
print(idx, " ", damaged.get_completed_exercises(level,0), " ", damaged.record_exercise(level,0,idx))
# 2 999 false; se espera sanear o rechazar el estado inconsistente
```

   Los scripts temporales no se añadieron al repositorio, por decisión de mantener el alcance exclusivamente documental y no introducir cambios de código. Para próxima auditoría, convertir las reproducciones en pruebas de regresión permanentes una vez aprobadas las correcciones.

## 8. Orden recomendado y criterio de cierre

1. H01/H02: adaptar contratos de conteo y montaje antes de convertir planificación a .tres; volver a probar los seis retos afectados de Difícil.
2. H03/H04: asegurar integridad y recuperabilidad del progreso; probar tanto ausencia de archivo como corrupción y fallo de guardado en Fácil/Difícil.
3. M01–M05: cerrar validadores, áreas táctiles, textos e imágenes antes de cargar todo el banco.
4. M06/L01: estandarizar el proceso de pruebas y ejecutar en CI. L02/L03 pueden tratarse progresivamente.
5. Completar el contenido de producción y pruebas de plataforma. Repetir la batería completa después de cada conjunto de cambios.

**Criterio para aprobar una versión:** cero High abiertos, suite de regresión y casos límite nuevos verdes, contenido real válido y 75 ejercicios por dificultad, revisión visual/táctil de las dos dificultades, guardado demostrado en Web/PWA y Android. Para una revisión posterior, mantener `qa/audit` como rama de informes, registrar el nuevo SHA de main y crear un archivo nuevo fechado, sin modificar main ni sobrescribir los informes anteriores. No se corrigieron los fallos aquí.
