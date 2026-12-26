# Ilustraciones de los retos (`assets/trivias/`)

Banco visual completo de los 75 retos de `data/expedicion/`. Qué imagen usa cada reto está en su `.tres` y en `docs/Planificacion_Trivias_EBV_2026.md`. Procedencia, medidas y lo que hay que conservar al sustituir un archivo: [`recursos-visuales.md`](../../docs/design/recursos-visuales.md).

| Carpeta | Contenido | Medida |
|---|---|---|
| `tarjetas/` | 36 tarjetas: `retrato_*` (7), `lugar_*` (11) y `objeto_*` (18) | 512 × 512 |
| `escenas/` | 8 escenas de «Busca en la oscuridad» y «Rompecabezas» | 1152 × 864 |
| `diferencias/` | 3 tripletas: `original`, `facil_3` y `dificil_5` | 1152 × 864 |
| `arma/` | 4 bases y 16 piezas transparentes de «Arma la escena» | Bases 1152 × 864; piezas 512 × 512 |
| `objetos/` | Canasta de «Cuenta y reparte» y «Atrapa en la canasta» | 720 × 540 |
| `metas/` | Metas de «Flujo de agua» y piezas del árbol (`PathGoal`), importadas con mipmaps | SVG |

## Diferencias

Cada tripleta debe medir lo mismo (`SpotDifferenceExerciseData.is_valid()`). Los cambios respecto al `original` son:

| Tripleta | Fácil (3) | Normal añade (5 en total) |
|---|---|---|
| `dif_angel_*` (`N1-P3-E2`) | Cuello de la túnica, franjas de las mangas, anillos de la trompeta | Listón a la espalda, viento junto a las nubes |
| `dif_sacerdote_arca_*` (`N2-P1-E2`) | Faja del sacerdote, borla de la cortina derecha, flecos de la alfombra | Cola del turbante, borla de la cortina izquierda |
| `dif_vara_*` (`N4-P3-E1`) | Capullo de arriba, hojas de arriba, almendra izquierda | Nudo del tallo, capullo de abajo |

## Reserva

Sin uso en los 75 retos, pero se conservan: `lugar_atrio`, `lugar_dia_cosecha`, `lugar_dia_trompetas`, `lugar_lugar_santo`, `objeto_panes_proposicion`, `retrato_explorador`, `retrato_jesus`, `base_arca_interior_parcial`, `pieza_hojuelas_mana` y `pieza_vasija_base`.
