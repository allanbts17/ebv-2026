# Expedición real

Contenido definitivo de la EBV 2026: 5 zonas × 5 desafíos × 3 retos = **75 retos**, según `docs/Planificacion_Trivias_EBV_2026.md`. `scenes/game/game.tscn` abre `expedicion.tres`.

- `nivel_N/nN_pP_eE.tres`: un archivo por reto, con el código del guion (`N1-P3-E1` → `n1_p3_e1`). Los dos modos usan el mismo. Para corregir un texto, edita ese archivo y el guion.
- `*_facil.tres` y `*_reto.tres`: solo los 5 rompecabezas (4 o 9 piezas) y las 3 «Encuentra las diferencias» (3 o 5). **Comparten los textos: corrige los dos.**
- `nivel_N_*.tres`: desafíos, mapa, medallones y sello de cada zona. Nombra los retos y el mapa por su ruta (`exercise_paths`, `background_path`) para que se carguen al abrirlos; no los enlaces como recursos, porque el juego volvería a cargarlos todos al arrancar. `senior_points` son los desafíos del modo Normal. Su `id` identifica el avance guardado: **no cambiarlo tras publicar**.
- **Orden de las opciones.** El juego las muestra como están guardadas; la posición de la correcta está repartida. `correct_index` debe seguir a su opción si se reordenan. Las tarjetas de «Inspector con sello» también salen en su orden, con los dos grupos mezclados.
- **Zonas** (`target_areas`, `slot_areas`): fracciones de la imagen, de 0 a 1. Si dos objetivos se solapan, gana el más pequeño.
- **«Flujo de agua».** `tiles` y `rotations` van por filas; `is_valid()` exige que haya camino y que no empiece resuelto. `goal_name` y `goal_image` definen la meta; sin dibujo es un árbol.
- **«Candado antiguo».** `sentence` es opcional: una frase con un `___` por rueda, que se lee con lo que marca cada una.
- **«Arma la escena».** Piezas y bases usan recortes (`AtlasTexture`) medidos sobre la imagen importada: 512 px las piezas, 1152 px las bases. Si se cambia el límite de tamaño al importar, hay que recalcularlos. Un distractor es una pieza cuya clase no aparece en `slot_kinds`. Con `any_place = true`, cada pieza de la escena vale en cualquier lugar.

Prueba: `tests/content/contenido_nivel_1_test.tscn` a `contenido_nivel_5_test.tscn`.
