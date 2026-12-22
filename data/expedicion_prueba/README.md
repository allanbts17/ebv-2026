# Expedición de prueba

**Datos ficticios, no es contenido de la EBV.** Sirven para recorrer el juego completo mientras se define el contenido.

- `expedicion_prueba.tres` reúne los cinco niveles y el mapa general. Las alturas de los botones del mapa son las de `DESIGN.md` (mapa general).
- `nivel_N_*.tres` usan los nombres, temas y fondos aprobados, con cinco puntos cada uno, como en los prototipos. Los centros de los medallones del Patio de las Alas son los de `DESIGN.md`; los de los niveles 2 a 5 salen de `docs/design/prototypes/principales.html` y se comprobaron sobre cada ilustración.
- Cada nivel lleva el nombre y el símbolo de su Sello de Valor (Reverencia, Perdón, Amor y Respeto, Servicio y Confianza).
- El nivel 1 tiene además `senior_points`, con ejercicios distintos, para probar la dificultad Difícil. Los demás niveles usan los mismos ejercicios en las dos.
- La Carta Sellada no es de prueba: usa `data/carta/carta_sellada.tres`, con los textos definitivos de `docs/Planificacion_Trivias_EBV_2026.md`.
- Los ejercicios son los ejemplos del laboratorio (`data/lab/`). Cuántos puntos tiene cada nivel y cuántos ejercicios cada punto sigue abierto en el GDD.
- Los identificadores (`prueba_nivel_N`) no deben reutilizarse en el contenido definitivo: así un avance de prueba guardado nunca se confunde con el del juego.

Para el contenido definitivo, crear otra expedición con los mismos fondos y posiciones, y asignarla a `scenes/game/game.tscn`.
