# El cofre del tesoro · Instrucciones para Claude Code

Este archivo y `docs/BITACORA.md` son la versión vigente. El `CLAUDE.md` de la raíz solo lo importa para que Claude Code lo cargue al iniciar.

Juego infantil de la Escuela Bíblica de Vacaciones 2026. Los niños son arqueólogos. Exploran cinco niveles inspirados en el Arca del Pacto. Cada nivel contiene puntos y cada punto combina varios ejercicios de trivia. Completar un nivel revela una pista. Las cinco pistas habilitan la búsqueda del cofre, que revela un mensaje, versículo o enseñanza. En la interfaz usa «nivel», «punto» y «ejercicio».

## Dónde trabajar y qué leer

Antes de crear o modificar la interfaz, lee [`DESIGN.md`](../DESIGN.md) en la raíz del repositorio: contiene la identidad visual vigente, estados de aprobación, recursos y criterios de diseño. Mantén las propuestas no aprobadas como prototipos y no sustituyas decisiones visuales sin revisión.

Trabaja desde `D:\Documentos\Godot_Proyects\Custom_Games\ebv-2026`, donde está `project.godot`. GameDesign (`D:\OneDrive\Documentos\ChatGPT\GameDesign`) contiene el GDD y los gráficos fuente, incluidos los que se generen después.

| Recurso | Ruta | Uso |
|---|---|---|
| GDD editable | `D:\OneDrive\Documentos\ChatGPT\GameDesign\El cofre del tesoro - Reglas de trivia.docx` | Referencia de diseño para reglas, flujo y arte. Lee las secciones pertinentes antes de implementar. Las propuestas del GDD, como el número de ejercicios o el mapa en fragmentos, quedan abiertas. |
| Copia del GDD en el repositorio | `docs/El cofre del tesoro - Reglas de trivia.md` | Texto del GDD para sesiones sin acceso a GameDesign. Si difiere del .docx, manda el .docx. |
| Bitácora | `docs/BITACORA.md` | Registra hitos, decisiones de alcance y pruebas. |
| Referencia anterior | `D:\Documentos\Godot_Proyects\Custom_Games\Escalando` | Consulta `montanas.gd` y `trivia_handle.gd` para entender el flujo de etapas, puntos y formatos. Es un proyecto de referencia. |
| Proyecto Godot | `D:\Documentos\Godot_Proyects\Custom_Games\ebv-2026` | Código, escenas, bitácora y copias de los gráficos que se usan en el juego. |

Usa el skill instalado `alexmeckes/godot-claude-skills`. Selecciona `godot-code-gen` para GDScript y `godot-scene-design` para escenas e interfaz. Usa `godot-interactive` si está disponible para verificar la ejecución. Si Claude no carga los skills, sus archivos locales están en `C:\Users\allan\.claude\plugins\marketplaces\godot-claude-skills\skills\<nombre>\SKILL.md`.

## Gráficos y uso en Godot

Las fuentes de la tabla se resuelven desde GameDesign. Revisa `D:\OneDrive\Documentos\ChatGPT\GameDesign\Graficos` para encontrar las nuevas imágenes. Copia los WebP seleccionados a `assets/mapa/` y `assets/arca/` dentro de ebv-2026, según corresponda. En escenas y scripts usa `res://assets/...` para que Android, PWA y web incluyan los recursos. Conserva los originales en GameDesign y actualiza la copia del juego cuando se seleccione una revisión.

| Fuente relativa | Uso |
|---|---|
| `Graficos/Mapa/mapa-general-v2.webp` | Fondo vertical del mapa general con las cinco zonas. Esta es la versión seleccionada. |
| `Graficos/Mapa/patio-de-las-alas.webp` | Fondo ampliado del nivel 1. Centros aproximados de los puntos, en porcentajes desde la esquina superior izquierda de la imagen: (28, 73), (71, 65), (29, 53), (72, 39) y (29, 29). |
| `Graficos/Arca/arca-ilustracion.webp` | Arca completa para «Encuentra en la escena». Superpón dos áreas táctiles en los querubines de la imagen. |
| `Graficos/Arca/arca-base.webp` | Base para «Arma la escena». |
| `Graficos/Arca/arca-tapa.webp` | Pieza móvil que se coloca sobre la base. |
| `Graficos/Arca/querubin-izquierdo.webp` y `Graficos/Arca/querubin-derecho.webp` | Piezas móviles, una por extremo. Usa este conjunto con su base y tapa. La ilustración completa tiene una silueta distinta. |

Los PNG del mapa son archivos fuente. `mapa-general.webp` y `mapa-general.png` corresponden al borrador anterior. Las cuatro zonas restantes ya aparecen en el mapa general y pueden usar fondos de prueba en sus vistas ampliadas.

Muestra los fondos conservando su proporción. Calcula las posiciones de los botones y áreas táctiles con respecto al rectángulo visible de la imagen tras escalarla. Añade números, candados, selección y progreso con nodos de interfaz de Godot. Las piezas transparentes tienen zonas táctiles cómodas aunque su silueta sea pequeña.

## Orden de implementación

1. **Primera entrega.** En el proyecto existente, crea un laboratorio de trivias que se pueda abrir al ejecutar. Implementa solo **Escoge la mejor opción** con datos ficticios. Incluye un acierto, un error, pista, reintento y reinicio de la ronda. Verifica el flujo con ratón y el diseño en formato vertical.
2. **Una mecánica por vez.** Implementa y verifica cada formato en el laboratorio antes de pasar al siguiente. Orden sugerido tras Escoge: Pareo, Ordena la palabra, ¿Quién es?, Ordena la historia, Encuentra en la escena, Arma la escena, Elige todas las que encajan, Completa la frase y Cuenta y reparte. Para los formatos visuales puedes usar figuras de prueba y después incorporar los gráficos indicados. Mantén cada ejemplo disponible para repetir la prueba.
3. **Punto jugable.** Encadena ejercicios de distintos tipos en un punto de prueba. El índice avanza al continuar después del acierto. El último ejercicio marca el punto como completado. Después integra desbloqueo, persistencia y repetición.
4. **Nivel y expedición.** Integra Patio de las Alas, entrega y guardado de la pista, desbloqueo del siguiente nivel y mapa general. Completa luego los demás niveles y la búsqueda final según el GDD y las decisiones confirmadas.
5. **Pruebas de plataforma.** Haz una prueba temprana del laboratorio en navegador cuando haya plantillas de exportación. Antes de distribuir, comprueba la exportación web/PWA, el arranque sin conexión después de una primera carga y la experiencia táctil en Android. Registra qué se probó y qué sigue pendiente.

## Código y verificación

Si consultas Escalando, toma como referencia la experiencia del jugador: el avance por puntos, la variedad de rondas y la respuesta al acertar o fallar. Diseña la arquitectura de ebv-2026 según sus propias necesidades. Prioriza legibilidad, mantenibilidad y facilidad de prueba incluso cuando eso implique implementar el mismo flujo de otra forma. Reutiliza código antiguo únicamente si cumple los criterios de esta guía y aporta una ventaja concreta.

- Usa Godot 4.8, GDScript tipado, 2D y renderizador Compatibility. Confirma la versión disponible y usa las plantillas que le correspondan. Diseña para retrato en móvil y centra el área de juego cuando la ventana web sea más ancha.
- Aplica POO y SOLID con responsabilidades pequeñas. La escena representa y maneja la interacción del ejercicio. Los datos contienen consigna, opciones, solución y pista. El controlador conoce la secuencia y el progreso. Comunica el resultado mediante señales tipadas. Usa composición de nodos y comparte comportamiento cuando varios formatos lo necesiten.
- Mantén nombres descriptivos, métodos cortos y tipos explícitos donde ayuden a leer. Usa una escena por interacción distinta y reutiliza variantes que tienen el mismo comportamiento. Por ejemplo, «¿Quién es?» puede usar la escena de selección con retratos. Empieza con los datos mínimos de la primera mecánica y extiende su representación a partir de los siguientes casos.
- Prueba cada trivia por su entrada normal. Recorre acierto, error, reintento y reinicio. En mecánicas de varios toques, verifica corrección de selecciones y confirmación. Comprueba que las pulsaciones repetidas no provoquen un segundo avance.
- Usa botones grandes, toque simple y controles visibles. Conserva estados identificables por ícono o texto. Mantén los ejercicios sin temporizador y coloca los datos de prueba en recursos o archivos distinguibles del contenido de la EBV.
- Actualiza `docs/BITACORA.md` al cerrar un hito. Resume el resultado, cómo se verificó y el siguiente paso. Agrupa las trivias por entregas cuando corresponda. Deja los detalles de archivos, cambios menores y depuración en el historial de código.

## Próximo trabajo

Ya están cerrados en el laboratorio los diez formatos del GDD (ver `docs/BITACORA.md`). Sigue con el paso 3, **punto jugable**: encadena ejercicios de distintos tipos en un punto de prueba con datos ficticios. El índice avanza al pulsar «Continuar» tras el acierto, la interfaz muestra «Ejercicio N de M» y el último ejercicio marca el punto como completado. `TriviaRound` ya presenta un ejercicio y emite `completed`; el controlador del punto conoce la secuencia y el progreso. Después integra desbloqueo, persistencia y repetición. Cubre el recorrido en `tests/`, extendiendo `LabFlowTest` o con una base equivalente.
