# El cofre del tesoro · Instrucciones para Claude Code

Este archivo y `docs/BITACORA.md` son la versión vigente. El `CLAUDE.md` de la raíz solo lo importa para que Claude Code lo cargue al iniciar.

Juego infantil de la Escuela Bíblica de Vacaciones 2026. Los niños son arqueólogos en una expedición de época bíblica que recorre cinco niveles (**El Campamento Base**, **El Valle de las Aguas**, **La Cumbre de Piedra**, **El Oasis Escondido** y **El Santuario**). Cada nivel contiene 5 puntos y cada punto combina 3 ejercicios de trivia, con **dos dificultades por rango de edad** (Fácil 5–9 años y Difícil 10–14 años). Completar un nivel revela una pista. Las cinco pistas habilitan la búsqueda del cofre en El Santuario, que revela el mensaje final. En la interfaz usa «nivel», «punto» y «ejercicio».

## Dónde trabajar y qué leer

Antes de crear o modificar la interfaz, lee [`DESIGN.md`](../DESIGN.md) y el [índice de prototipos HTML aprobados](design/prototypes/README.md). `DESIGN.md` rige las decisiones visuales; el GDD rige las mecánicas y el flujo; y `docs/Planificacion_Trivias_EBV_2026.md` contiene el guion completo de los 150 ejercicios (Fácil y Difícil). No confundas los prototipos HTML con una implementación de Godot: los controles de revisión y datos ficticios no deben formar parte de la UI final.

Trabaja desde la raíz del checkout del repositorio `ebv-2026`, donde está `project.godot`. En la PC original es `D:\Documentos\Godot_Proyects\Custom_Games\ebv-2026`. En una sesión remota usa siempre las rutas relativas del checkout y no presupongas acceso a OneDrive.

| Recurso | Ruta | Uso |
|---|---|---|
| Copia del GDD en el repositorio | `docs/El cofre del tesoro - Reglas de trivia.md` | Reglas oficiales de los **12 formatos**, 2 dificultades, pista opcional y las 5 zonas definitivas. |
| Planificación completa de trivias | `docs/Planificacion_Trivias_EBV_2026.md` | Banco completo de los **150 ejercicios** (5 niveles × 5 puntos × 3 ejercicios × 2 dificultades), control anti-repetición y mensaje final del cofre. |
| Informe de continuidad | `docs/Informe de continuidad EBV 2026.md` | Resumen ejecutivo del estado del proyecto para retomar sesiones. |
| Bitácora | `docs/BITACORA.md` | Registra hitos, decisiones de alcance y pruebas. |
| Proyecto Godot | Raíz del checkout (`project.godot`) | Código, escenas, pruebas y recursos. |
| Guía visual | `DESIGN.md` | Identidad visual y especificaciones de las pantallas aprobadas. |
| Prototipos HTML | `docs/design/prototypes/` | Referencia de composición, estados e interacciones; no trasladar literalmente a Godot. |
| Recursos visuales | `assets/ui/README.md`, `assets/mapa/`, `assets/arca/`, `assets/branding/` | Recursos locales, paleta, tipografías, licencias y arte. |

Usa el skill instalado `alexmeckes/godot-claude-skills` si está disponible en tu entorno (`godot-code-gen`, `godot-scene-design`, `godot-interactive`).

## Gráficos y uso en Godot

- Los recursos de `assets/ui/`, `assets/arca/` y `assets/branding/` están aprobados para producción.
- **Nota importante sobre `assets/mapa/`:** Las imágenes actuales de los mapas (`mapa-general-v2.webp`, `patio-de-las-alas.webp`, `mapa-galeria.webp`, `mapa-terraza.webp`, `mapa-sendero.webp`, `mapa-dunas.webp`) son **temporales** y serán reemplazadas más adelante por ilustraciones definitivas de las cinco nuevas zonas (*El Campamento Base, El Valle de las Aguas, La Cumbre de Piedra, El Oasis Escondido y El Santuario*). Mantén las escenas desacopladas de los archivos de imagen para facilitar el reemplazo.
- Muestra siempre los fondos conservando su proporción y calcula las áreas táctiles sobre el rectángulo visible de la imagen tras escalarla.

## Estado actual y orden de implementación

Las Fases 1 a 6 (base visual, las 10 trivias originales, punto jugable, portada con rig 2D, mapa, niveles, recompensas, cuaderno y desenlace con cofre) ya están implementadas y verificadas (382 comprobaciones en `tests/game/game_flow_test.tscn`, más `theme_test` y las 11 pruebas del laboratorio según `docs/BITACORA.md`).

### Próximo trabajo (en este orden)

1. **Nuevos tipos de trivia #11 y #12 + pruebas en el laboratorio (PRIORIDAD INMEDIATA):**
   - Implementar **«¿Qué harías tú?»** (`WhatWouldYouDoExerciseData` o variante de `ChoiceExerciseData` con tarjeta/viñeta de situación cotidiana + 2 o 3 acciones).
   - Implementar **«Encuentra las diferencias»** (`SpotDifferenceExerciseData` y su vista reutilizando la lógica táctil de `SceneSearchExerciseData`, mostrando dos ilustraciones —arriba/abajo en vertical o lado a lado en ancho— y contador de 3 o 5 diferencias).
   - Registrar ambos formatos en `TriviaViewFactory`, crear datos de prueba ficticios en `data/lab/`, añadirlos a `scenes/lab/trivia_lab.tscn` y escribir sus **pruebas automatizadas completas** (acierto, error, pista opcional, segundo intento, ayuda, reinicio, doble toque y verificación de layout vertical y ancho).
2. **Pista opcional (`hint` vacío) y ampliación de «¿Quién o qué es?»:**
   - Actualizar `TriviaFeedback.show_error()` para que cuando `hint` esté vacío (`""`) no quede un texto en blanco ni un salto de línea sobrante, mostrando un mensaje breve de ánimo por defecto.
   - Actualizar el título/etiqueta de `WhoIsExerciseData` a `«¿Quién o qué es?»` (soportando tanto retratos de personajes como objetos/lugares).
3. **Sistema de dos dificultades (Fácil 5–9 años / Difícil 10–14 años):**
   - Añadir `difficulty: StringName = &"junior"` (`&"junior"` / `&"senior"`) en `GameSettings` (`user://ajustes.json`).
   - Extender `LevelData` con `senior_points: Array[PointData]` (con *fallback* a `points` si está vacío) y métodos `get_points_for(difficulty)` / `get_point_for(index, difficulty)`, manteniendo el mismo mapa y posiciones.
   - Adaptar `ProgressStore` / `GameFlow` para conservar progreso por dificultad (o según se confirme) y exponer el selector de dificultad en la portada/ajustes.
4. **Fase 7 · Pantallas auxiliares (`auxiliares.html`):**
   - Instrucciones, pausa, salida con avance conservado, punto bloqueado, repetición, ajustes de audio y selector de dificultad.
5. **Carga de la expedición real (`docs/Planificacion_Trivias_EBV_2026.md`) y pruebas de plataforma:**
   - Cargar los 5 niveles reales (150 ejercicios) con los nombres definitivos de las 5 zonas, verificar regresión completa, exportación Web/PWA (incluyendo modo sin conexión) y prueba táctil en Android.

## Código y verificación

- Usa Godot 4.8, GDScript tipado, 2D y renderizador Compatibility. Diseña para retrato en móvil y centra el área de juego en ventana ancha.
- Aplica POO y SOLID: la escena maneja la interacción, el `Resource` guarda los datos, el controlador gestiona la secuencia y el progreso, y la comunicación usa señales tipadas.
- Prueba cada trivia nueva por su entrada normal: acierto, error (con y sin pista), reintento, ayuda tras 2 errores, reinicio y protección contra doble toque.
- Actualiza `docs/BITACORA.md` al cerrar cada hito.
