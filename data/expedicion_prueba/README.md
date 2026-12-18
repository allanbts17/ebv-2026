# Expedición de prueba

**Datos ficticios, no es contenido de la EBV.** Sirven para recorrer el juego completo mientras se define el contenido.

- `expedicion_prueba.tres` reúne los cinco niveles y el mapa general. Las alturas de los botones del mapa son las de `DESIGN.md` (mapa general).
- `nivel_N_*.tres` usan los nombres, temas y fondos aprobados, con cinco puntos cada uno, como en los prototipos. Los centros de los medallones del Patio de las Alas son los de `DESIGN.md`; los de los niveles 2 a 5 salen de `docs/design/prototypes/principales.html` y se comprobaron sobre cada ilustración.
- Cada nivel lleva el nombre y el símbolo de su pista (Querubines, Propiciatorio, Tablas de la Ley, Vara de Aarón y Maná, con los símbolos del GDD dibujados en `recompensas.html`). La pista es la franja del mapa general que le corresponde, del campamento (nivel 1) a las Dunas (nivel 5). El mapa en fragmentos es la propuesta aprobada en lo visual; su forma definitiva sigue abierta en el GDD.
- `tesoro_prueba.tres` (`prueba_tesoro`) es la búsqueda final y el cofre de `recompensas.html`: el orden de los fragmentos en la bandeja, los tres lugares que se pueden tocar en el mapa unido (canastas, galería y relieves de alas, en las posiciones del prototipo) y el «Mensaje final propuesto». La mecánica exacta de la búsqueda y el mensaje del cofre siguen abiertos en el GDD; el equipo de la EBV elegirá el mensaje, versículo o enseñanza.
- Los ejercicios son los ejemplos del laboratorio (`data/lab/`). Cuántos puntos tiene cada nivel y cuántos ejercicios cada punto sigue abierto en el GDD.
- Los identificadores (`prueba_nivel_N`) no deben reutilizarse en el contenido definitivo: así un avance de prueba guardado nunca se confunde con el del juego.

Para el contenido definitivo, crear otra expedición con los mismos fondos y posiciones, y asignarla a `scenes/game/game.tscn`.
