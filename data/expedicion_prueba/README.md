# Expedición de prueba

**Datos ficticios, no es contenido de la EBV.** Sirven para recorrer el juego completo mientras se define el contenido.

- `expedicion_prueba.tres` reúne las cinco zonas y el mapa general. Las alturas de los botones del mapa son las de `DESIGN.md` (mapa general).
- `nivel_N_*.tres` usan los nombres, temas y fondos definitivos (`assets/mapa/`), con cinco desafíos cada uno, como en los prototipos. Los centros de los medallones de El Campamento Base y de las zonas 2 a 5 están calibrados sobre los nuevos mapas en `assets/mapa/`.
- Cada zona lleva el nombre y el símbolo de su Sello de Valor (Reverencia, Perdón, Amor y Respeto, Servicio y Confianza).
- La zona 1 tiene además `senior_points`, con retos distintos, para probar la dificultad Normal. Las demás zonas usan los mismos retos en las dos.
- La Carta Sellada no es de prueba: usa `data/carta/carta_sellada.tres`, con los textos definitivos de `docs/Planificacion_Trivias_EBV_2026.md`.
- Los retos son los ejemplos del laboratorio (`data/lab/`). Cuántos desafíos tiene cada zona y cuántos retos cada desafío sigue abierto en el GDD.
- Los identificadores (`prueba_nivel_N`) no deben reutilizarse en el contenido definitivo: así un avance de prueba guardado nunca se confunde con el del juego.

Para el contenido definitivo, crear otra expedición con los mismos fondos y posiciones, y asignarla a `scenes/game/game.tscn`.
