# Voces de los diálogos

Un archivo por línea, con este nombre y extensión `.ogg` (preferida), `.mp3` o `.wav`:

`<escena>_<número de línea, dos cifras>_<personaje>`, por ejemplo `intro_juego_01_sofia.ogg` o `n1_fin_02_sofia.ogg`.

- **Escenas:** `intro_juego`, `n1_inicio` a `n5_inicio`, `n1_fin` a `n5_fin` y `final_juego`: 27 líneas. Los textos están en [`docs/GUION_DIALOGOS.md`](../../../docs/GUION_DIALOGOS.md) y `data/dialogos/`.
- El juego los encuentra solo por el nombre: no hay que editar ningún recurso. Mientras falte uno, su línea aparece solo con texto.
- Al importarlos, deben quedar sin bucle («Loop» desactivado).
- `tools/generar_voces.py` crea las que falten. Después de cambiar una voz, regenera `lipsync.json` con `python tools/generar_lipsync.py`.
