# EBV 2026 · El cofre del tesoro
## Informe para retomar el proyecto desde cualquier dispositivo

### Idea y recorrido
Juego infantil de la Escuela Bíblica de Vacaciones 2026 para Android y navegador (PWA) desarrollado en **Godot 4 (GDScript tipado, 2D, Compatibility)**. Los niños son arqueólogos en una expedición de época bíblica con **cinco niveles**, cada uno con **5 puntos** y **3 ejercicios por punto**, en **dos dificultades por rango de edad** (con progreso independiente por dificultad):
- **Fácil (5–9 años — Pequeños Exploradores):** 75 ejercicios (`progreso_junior.json`).
- **Difícil (10–14 años — Grandes Arqueólogos):** 75 ejercicios (`progreso_senior.json`).

Completar todos los puntos de un nivel entrega un **Sello de Valor** para el cuaderno de campo. Al reunir los cinco sellos al llegar a **El Santuario**, el jugador desbloquea una **Carta Sellada** (colocando cada valor en su frase sobre Jesús) que revela el mensaje final de amor.

### Niveles de la expedición (Nombres definitivos)

| Nivel | Zona del mapa | Elemento del Arca | Sello de Valor | Texto base | Símbolo |
|---|---|---|---|---|---|
| 1 | **El Campamento Base** | Los Querubines | **Reverencia** | Éxodo 25:18–22 | Dos alas |
| 2 | **El Valle de las Aguas** | El Propiciatorio | **Perdón** | Éxodo 25:21–22; Heb. 4:16 | Tapa dorada |
| 3 | **La Cumbre de Piedra** | Las Tablas de la Ley | **Amor y Respeto** | Éxodo 20:1–17; Juan 14:15 | Dos tablas |
| 4 | **El Oasis Escondido** | La Vara de Aarón | **Servicio** | Números 17:1–10 | Rama florida |
| 5 | **El Santuario** | El Maná | **Confianza** | Éxodo 16:4–32; Juan 6:35 | Canasta |

### Los doce formatos de trivia
1. Escoge la mejor opción (`ChoiceExerciseData`)
2. Pareo (`PairingExerciseData`)
3. Ordena la palabra (`WordOrderExerciseData`, máx. 8 letras)
4. ¿Quién o qué es? (`WhoIsExerciseData`, ampliado a personajes y objetos/lugares)
5. Ordena la historia (`StoryOrderExerciseData`)
6. Encuentra en la escena (`SceneSearchExerciseData`)
7. Arma la escena (`SceneBuildExerciseData`, cierre de cada nivel)
8. Elige todas las que encajan (`SelectAllExerciseData`)
9. Completa la frase (`FillBlankExerciseData`)
10. Cuenta y reparte (`CountShareExerciseData`)
11. **¿Qué harías tú?** *(Nuevo — dilemas cotidianos con 2 o 3 acciones)*
12. **Encuentra las diferencias** *(Nuevo — 3 diferencias en Fácil, 5 en Difícil)*

**Regla actualizada de pista opcional:** `hint` puede quedar vacío (`""`) en ejercicios donde una pista regalaría la respuesta; en ese caso solo se muestra un mensaje breve de ánimo para reintentar.

### Documentación vigente en el repositorio
- `docs/El cofre del tesoro - Reglas de trivia.md` — GDD actualizado (12 formatos, 2 dificultades, 5 zonas y desenlace de Carta Sellada).
- `docs/Planificacion_Trivias_EBV_2026.md` — Guion completo de los **150 ejercicios** y textos de la Carta Sellada listos para `.tres`.
- `docs/CLAUDE.md` — Instrucciones técnicas y hoja de ruta vigente para Claude Code.
- `docs/BITACORA.md` — Historial de hitos verificados (Fases 1–6 completas, 382 comprobaciones en `game_flow_test.tscn`).

### Próximo paso inmediato
1. Implementar y probar en el laboratorio los **dos nuevos tipos de trivia** (*¿Qué harías tú?* y *Encuentra las diferencias*) con sus pruebas automatizadas.
2. Ajustar `TriviaFeedback` para pistas opcionales (`hint == ""`) y actualizar la etiqueta de *¿Quién o qué es?*.
3. Integrar el sistema de **dos dificultades** (`junior` / `senior` con progreso separado), adaptar el desenlace a la **Carta Sellada** y completar la **Fase 7 (pantallas auxiliares)**.
4. Reemplazar los mapas temporales por el arte final de las 5 zonas nuevas y cargar los 150 ejercicios reales.
