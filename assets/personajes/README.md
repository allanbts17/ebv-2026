# Expresiones y lipsync de Sofía y Mateo

Los diálogos usan las figuras base vectoriales animadas (`assets/personajes/sofia/base.webp` y `assets/personajes/mateo/base.webp`) con **rostro modular** sobre `ExplorerRig` (parches SVG anclados al hueso `Head`). Así conservan respiración, parpadeo, gestos y lipsync en todas las expresiones. La portada usa los mismos rigs; los originales de `assets/branding/` no cambian.

- **`ojos_expresiones.svg` (8×1):** frames `0–1` parpadeo vectorial, `2` `alegre`, `3` `asombro`, `4` `carino`, `5` `celebrando`, `6` `risa`, `7` `curiosidad` (Sofía) / `cansancio` (Mateo).
- **`bocas.svg` (9×1):** visemas de lipsync y bocas en reposo (`0` cerrada/M-B-P, `1` L/T/D/N/S, `2` A media, `3` A grande, `4` O, `5` U/W, `6` E/I, `7` F/V, `8` reposo `curiosidad`/`cansancio`). Los timelines de los 27 audios viven en `assets/audio/dialogues/lipsync.json` y se regeneran con `python tools/generar_lipsync.py`.
- **Opcional — dibujo completo por expresión:** si se deja `<personaje>/<expresion>.webp` o `.png` (con el mismo encuadre que `base.webp`, 316 × 720 para Sofía y 356 × 720 para Mateo), ese retrato completo sustituye al rig en esa línea.

| Expresión | Líneas que la usan |
|---|---|
| `sofia/alegre` | intro_juego 1, n1_fin 2, n3_inicio 2, n4_inicio 1, n5_inicio 2, final_juego 3 |
| `sofia/asombro` | n2_inicio 1, n3_fin 2 |
| `sofia/carino` | n2_fin 1, n4_fin 1, final_juego 1 |
| `sofia/celebrando` | n5_fin 1 |
| `sofia/curiosidad` | intro_juego 3 |
| `sofia/risa` | n1_inicio 2 |
| `mateo/alegre` | intro_juego 2, n2_fin 2, final_juego 4 |
| `mateo/asombro` | n5_inicio 1 |
| `mateo/cansancio` | n3_inicio 1 |
| `mateo/carino` | n4_inicio 2, final_juego 2 |
| `mateo/celebrando` | n1_fin 1, n3_fin 1, n4_fin 2, n5_fin 2 |
| `mateo/risa` | n1_inicio 1, n2_inicio 2 |

La expresión de cada línea se cambia en `data/dialogos/<escena>.tres`, campo `expression`.
