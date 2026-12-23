# Expedición real

Contenido definitivo de la EBV 2026: 5 niveles × 5 puntos × 3 ejercicios × 2 dificultades = **150 ejercicios**, según `docs/Planificacion_Trivias_EBV_2026.md`. `scenes/game/game.tscn` abre `expedicion.tres`.

- `nivel_N/nN_pP_eE_facil.tres` y `_dificil.tres`: un archivo por ejercicio, con el código del guion (`N1-P3-E2` → `n1_p3_e2_*`). Para corregir un texto, edita ese archivo y el guion.
- `nivel_N_*.tres`: puntos, mapa, medallones y sello de cada nivel. Su `id` identifica el avance guardado: **no cambiarlo tras publicar**.
- **Orden de las opciones.** El juego las muestra como están guardadas. En el guion la correcta suele ir primero; aquí su posición está repartida. `correct_index` (o `correct_indices`) debe seguir a su opción si se reordenan.
- **Zonas** (`target_areas`, `slot_areas`): fracciones de la imagen, de 0 a 1. Si dos objetivos se solapan, el último queda encima.
- **«Arma la escena».** Piezas y bases usan recortes (`AtlasTexture`) medidos sobre la imagen importada: 512 px las piezas, 1152 px las bases. Si se cambia el límite de tamaño al importar, hay que recalcularlos. Un distractor es una pieza cuya clase no aparece en `slot_kinds`.

Prueba: `tests/content/contenido_nivel_1_test.tscn` a `contenido_nivel_5_test.tscn`.
