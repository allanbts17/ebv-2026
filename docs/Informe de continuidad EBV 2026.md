# EBV 2026 · El cofre del tesoro
## Informe para retomar el proyecto desde cualquier dispositivo

### Idea y recorrido
Juego infantil de la Escuela Bíblica de Vacaciones 2026 para Android y navegador (PWA) desarrollado en **Godot 4 (GDScript tipado, 2D, Compatibility)**. Los niños son arqueólogos en una expedición de época bíblica con **cinco niveles**, cada uno con **5 zonas desafío** y **3 retos por zona desafío**, con un solo banco de **75 retos** y **dos modos por rango de edad**, cada uno con su propio progreso:
- **Fácil (5–9 años, con pistas):** `progreso_junior.json`.
- **Normal (10–14 años, sin pistas):** `progreso_senior.json`.

Completar todas las zonas desafío de un nivel entrega un **Sello de Valor** para el cuaderno de campo. Al reunir los cinco sellos al llegar a **El Santuario**, el jugador desbloquea una **Carta Sellada** (colocando cada valor en su frase sobre Jesús) que revela el mensaje final de amor.

### Niveles de la expedición (Nombres definitivos)

| Nivel | Zona del mapa | Elemento del Arca | Sello de Valor | Texto base | Símbolo |
|---|---|---|---|---|---|
| 1 | **El Campamento Base** | Los Querubines | **Reverencia** | Éxodo 25:18–22 | Dos alas |
| 2 | **El Valle de las Aguas** | El Propiciatorio | **Perdón** | Éxodo 25:21–22; Heb. 4:16 | Tapa dorada |
| 3 | **La Cumbre de Piedra** | Las Tablas de la Ley | **Amor y Respeto** | Éxodo 20:1–17; Juan 14:15 | Dos tablas |
| 4 | **El Oasis Escondido** | La Vara de Aarón | **Servicio** | Números 17:1–10 | Rama florida |
| 5 | **El Santuario** | El Maná | **Confianza** | Éxodo 16:4–32; Juan 6:35 | Canasta |

### Los formatos de los retos
Los niveles usan los 9 formatos dinámicos (canasta, burbujas, sello, linterna, excavación, memorama, candado, agua y rompecabezas), uno de cada uno por nivel, y 8 de estos 12 clásicos (todos menos 1, 2, 6 y 8):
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
12. **Encuentra las diferencias** *(Nuevo — 3 diferencias en Fácil, 5 en Normal)*

**Pista escrita:** `hint` se muestra al fallar en Fácil y se omite en Normal, que solo da un mensaje de ánimo.

### Documentación vigente en el repositorio
- `docs/El cofre del tesoro - Reglas de trivia.md` — GDD actualizado (21 formatos, 2 modos, 5 zonas y desenlace de Carta Sellada).
- `docs/Planificacion_Trivias_EBV_2026.md` — Guion completo de los **75 retos** y textos de la Carta Sellada listos para `.tres`.
- `docs/CLAUDE.md` — Instrucciones técnicas y hoja de ruta vigente para Claude Code.
- `docs/BITACORA.md` — Historial de hitos verificados (Fases 1–7, formatos #11 y #12, dos dificultades y Carta Sellada completos).

### Próximo paso inmediato
Los 75 retos reales ya están cargados en `data/expedicion/`.

La versión Web/PWA está publicada en https://ebv-2027.web.app. Lo que falta está en `docs/PENDIENTES.md`, en orden de trabajo.
