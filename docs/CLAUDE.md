# El cofre del tesoro · Instrucciones para Claude Code

Este archivo y `docs/BITACORA.md` son la versión vigente. El `CLAUDE.md` de la raíz solo lo importa para que Claude Code lo cargue al iniciar.

Juego infantil de la Escuela Bíblica de Vacaciones 2026. Los niños son arqueólogos. Exploran cinco niveles inspirados en el Arca del Pacto. Cada nivel contiene puntos y cada punto combina varios ejercicios de trivia. Completar un nivel revela una pista. Las cinco pistas habilitan la búsqueda del cofre, que revela un mensaje, versículo o enseñanza. En la interfaz usa «nivel», «punto» y «ejercicio».

## Dónde trabajar y qué leer

Antes de crear o modificar la interfaz, lee [`DESIGN.md`](../DESIGN.md) y el [índice de prototipos HTML aprobados](design/prototypes/README.md). La identidad visual, los cinco niveles, las diez trivias, las recompensas, el progreso, el desenlace y las seis pantallas auxiliares ya tienen referencias aprobadas. `DESIGN.md` es la fuente vigente de decisiones visuales; el GDD rige las mecánicas y el contenido. Si una decisión de juego aún está abierta, consúltala antes de fijarla. No confundas los prototipos HTML con una implementación de Godot: los controles de revisión y los datos ficticios no deben formar parte de la UI final. No sustituyas recursos o decisiones visuales sin revisión.

Trabaja desde la raíz del checkout del repositorio `ebv-2026`, donde está `project.godot`. En la PC original es `D:\Documentos\Godot_Proyects\Custom_Games\ebv-2026`. GameDesign (`D:\OneDrive\Documentos\ChatGPT\GameDesign`) conserva materiales fuente, pero no es necesario para empezar a integrar los recursos visuales aprobados: todos los archivos utilizados por los prototipos están en el repositorio. En una sesión remota usa las rutas relativas del checkout y no presupongas acceso a OneDrive.

| Recurso | Ruta | Uso |
|---|---|---|
| GDD editable | `D:\OneDrive\Documentos\ChatGPT\GameDesign\El cofre del tesoro - Reglas de trivia.docx` | Referencia de diseño para reglas, flujo y arte. Lee las secciones pertinentes antes de implementar. Las propuestas del GDD, como el número de ejercicios o el mapa en fragmentos, quedan abiertas. |
| Copia del GDD en el repositorio | `docs/El cofre del tesoro - Reglas de trivia.md` | Texto del GDD para sesiones sin acceso a GameDesign. Si difiere del .docx, manda el .docx. |
| Bitácora | `docs/BITACORA.md` | Registra hitos, decisiones de alcance y pruebas. |
| Referencia anterior | `D:\Documentos\Godot_Proyects\Custom_Games\Escalando` | Consulta `montanas.gd` y `trivia_handle.gd` para entender el flujo de etapas, puntos y formatos. Es un proyecto de referencia. |
| Proyecto Godot | Raíz del checkout (`project.godot`) | Código, escenas, bitácora y recursos aprobados. |
| Guía visual | `DESIGN.md` | Identidad visual y especificaciones de las pantallas aprobadas. |
| Prototipos HTML | `docs/design/prototypes/` | Referencia de composición, estados e interacciones; no trasladar literalmente a Godot. |
| Recursos visuales | `assets/ui/README.md`, `assets/mapa/`, `assets/arca/`, `assets/branding/` | Recursos locales, paleta, tipografías, licencias y arte aprobado. |

Usa el skill instalado `alexmeckes/godot-claude-skills` si está disponible en tu entorno. Selecciona `godot-code-gen` para GDScript y `godot-scene-design` para escenas e interfaz. Usa `godot-interactive` si está disponible para verificar la ejecución. Si Claude no carga los skills, sus archivos locales están en `C:\Users\allan\.claude\plugins\marketplaces\godot-claude-skills\skills\<nombre>\SKILL.md`.

## Gráficos y uso en Godot

Los recursos de la tabla **ya están disponibles en GitHub y aprobados para la integración visual**. Usa los archivos del checkout y las rutas `res://assets/...` en escenas y scripts, sin copiarlos de nuevo desde OneDrive ni reemplazarlos por fondos de prueba. Conserva los originales fuente cuando estén disponibles. Consulta `assets/ui/README.md`, `assets/ui/palette.json` y `assets/ui/licenses/` antes de integrar el tema; preserva los recursos y sus licencias.

| Recurso en el repositorio | Uso |
|---|---|
| `assets/mapa/mapa-general-v2.webp` | Mapa general aprobado con las cinco zonas. |
| `assets/mapa/patio-de-las-alas.webp` | Nivel 1, Patio de las Alas. Centros de ejemplo (x,y en % sobre imagen visible): (28,73), (71,65), (29,53), (72,39), (29,29). |
| `assets/mapa/mapa-galeria.webp` | Nivel 2, Galería de la Tapa. |
| `assets/mapa/mapa-terraza.webp` | Nivel 3, Terraza de las Tablas. |
| `assets/mapa/mapa-sendero.webp` | Nivel 4, Sendero de los Brotes. |
| `assets/mapa/mapa-dunas.webp` | Nivel 5, Dunas del Maná. |
| `assets/arca/arca-ilustracion.webp` | Arca completa para «Encuentra en la escena». Superpón dos áreas táctiles en los querubines. |
| `assets/arca/arca-base.webp`, `arca-tapa.webp`, `querubin-izquierdo.webp`, `querubin-derecho.webp` (todos en `assets/arca/`) | Piezas coordinadas para «Arma la escena». La ilustración completa tiene silueta distinta. |
| `assets/branding/logo-exploradores.webp` | Logo original con los dos niños exploradores. |
| `assets/ui/buttons/`, `cards/`, `icons/`, `markers/`, `rewards/`, `fonts/` | Componentes, recompensas, tipografías locales y estados aprobados. |

Las cinco vistas ampliadas ya tienen sus fondos aprobados. Para los niveles 2–5, consulta `docs/design/prototypes/principales.html` y determina las posiciones de los medallones sobre la imagen visible. No uses las versiones antiguas del mapa como reemplazo ni inventes nuevas ilustraciones para estos escenarios. Las ilustraciones específicas de ejercicios que siguen pendientes deben mantenerse claramente diferenciadas de las definitivas.

Muestra los fondos conservando su proporción. Calcula las posiciones de los botones y áreas táctiles con respecto al rectángulo visible de la imagen tras escalarla. Añade números, candados, selección y progreso con nodos de interfaz de Godot. Las piezas transparentes tienen zonas táctiles cómodas aunque su silueta sea pequeña.

## Orden de implementación

Las diez mecánicas ya están implementadas y comprobadas en el laboratorio, según `docs/BITACORA.md`. No volver a crear desde cero estas escenas ni perder sus pruebas. Antes de cambiar el código, inspecciona el estado real de tu rama y sincroniza los cambios aprobados de `main` conservando el trabajo existente. Presenta un plan de integración por fases y espera aprobación del plan.

1. **Base visual compartida.** Inspecciona el Theme existente y crea o adapta un Theme de Godot y componentes reutilizables conforme a `DESIGN.md`. Usa fuentes locales, estilos escalables, estados y contraste aprobados. No incrustes texto ni medallones en los fondos. Mantén el laboratorio funcionando.
2. **Trivias existentes.** Aplica la identidad visual a los diez formatos con la galería HTML como referencia. Conserva la lógica, los datos, las señales, el feedback y las reglas de ayuda. Ejecuta sus pruebas y revisa el render vertical y ancho.
3. **Punto jugable.** Encadena ejercicios de distintos tipos en un punto de prueba. Avanza únicamente al continuar tras resolver el ejercicio; el último marca el punto completado. Después integra desbloqueo, persistencia, reanudación y repetición. Prueba el doble toque y la no duplicación de avance.
4. **Inicio, mapa y niveles.** Integra la portada, mapa general y las cinco vistas ampliadas con los fondos aprobados y sus hitboxes relativos a la imagen. Mantén los escenarios y la navegación consistentes.
5. **Recompensas y progreso.** Implementa fin de punto y nivel, entrega única de pista, cuaderno y desbloqueo de la búsqueda al reunir cinco pistas. Consulta `recompensas.html`. No añadas monedas ni puntuación ajena al GDD.
6. **Desenlace.** Usa las referencias aprobadas para búsqueda del tesoro, apertura, mensaje, consulta posterior y resumen final. El contenido definitivo del mensaje y la mecánica exacta del rompecabezas siguen abiertos; usa datos de prueba identificables hasta su definición.
7. **Auxiliares.** Integra instrucciones, pausa, salida con avance conservado, bloqueo, repetición y ajustes de audio conforme a `auxiliares.html`.
8. **Pruebas de plataforma.** Valida cada fase antes de avanzar. Comprueba el laboratorio, navegación, persistencia y pruebas de regresión; luego exportación web/PWA, arranque sin conexión tras una primera carga, y toque real en Android. Registra en la bitácora las pruebas realizadas y las que no se pudieron ejecutar.

## Código y verificación

Si consultas Escalando, toma como referencia la experiencia del jugador: el avance por puntos, la variedad de rondas y la respuesta al acertar o fallar. Diseña la arquitectura de ebv-2026 según sus propias necesidades. Prioriza legibilidad, mantenibilidad y facilidad de prueba incluso cuando eso implique implementar el mismo flujo de otra forma. Reutiliza código antiguo únicamente si cumple los criterios de esta guía y aporta una ventaja concreta.

- Usa Godot 4.8, GDScript tipado, 2D y renderizador Compatibility. Confirma la versión disponible y usa las plantillas que le correspondan. Diseña para retrato en móvil y centra el área de juego cuando la ventana web sea más ancha.
- Aplica POO y SOLID con responsabilidades pequeñas. La escena representa y maneja la interacción del ejercicio. Los datos contienen consigna, opciones, solución y pista. El controlador conoce la secuencia y el progreso. Comunica el resultado mediante señales tipadas. Usa composición de nodos y comparte comportamiento cuando varios formatos lo necesiten.
- Mantén nombres descriptivos, métodos cortos y tipos explícitos donde ayuden a leer. Usa una escena por interacción distinta y reutiliza variantes que tienen el mismo comportamiento. Por ejemplo, «¿Quién es?» puede usar la escena de selección con retratos. Empieza con los datos mínimos de la primera mecánica y extiende su representación a partir de los siguientes casos.
- Prueba cada trivia por su entrada normal. Recorre acierto, error, reintento y reinicio. En mecánicas de varios toques, verifica corrección de selecciones y confirmación. Comprueba que las pulsaciones repetidas no provoquen un segundo avance.
- Usa botones grandes, toque simple y controles visibles. Conserva estados identificables por ícono o texto. Mantén los ejercicios sin temporizador y coloca los datos de prueba en recursos o archivos distinguibles del contenido de la EBV.
- Actualiza `docs/BITACORA.md` al cerrar un hito. Resume el resultado, cómo se verificó y el siguiente paso. Agrupa las trivias por entregas cuando corresponda. Deja los detalles de archivos, cambios menores y depuración en el historial de código.

## Próximo trabajo

La revisión visual de las pantallas está cerrada y sus recursos están organizados en el repositorio. Inspecciona el estado actual, verifica las diez pruebas del laboratorio, presenta el plan de integración y comienza después de su aprobación con la base visual compartida y la adaptación de las trivias. El siguiente hito funcional continúa siendo el **punto jugable** con datos ficticios: `TriviaRound` ya presenta un ejercicio y emite `completed`; el controlador del punto conoce la secuencia y el progreso. Cubre el recorrido en `tests/`, extendiendo `LabFlowTest` o usando una base equivalente. No des por implementadas las escenas aprobadas hasta verificarlas en Godot. Las animaciones, música, contenido bíblico específico y recursos pendientes de ejercicios podrán definirse posteriormente sin bloquear esta integración.
