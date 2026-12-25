# Ilustraciones de los retos (`assets/trivias/`)

> Los usos y códigos de este inventario son los del banco anterior de 150 retos. El uso vigente está en `docs/Planificacion_Trivias_EBV_2026.md`; varias tarjetas ya no aparecen en las zonas.

Banco visual de los retos: «¿Quién o qué es?», «Encuentra en la escena», «Encuentra las diferencias» y «Arma la escena».

> **Etapa 3B2:** los cinco WebP compartidos de `assets/arca/` se adaptaron al estilo vectorial, conservando sus dimensiones y anclajes de montaje y linterna.

## Estado actual (2026-12-24)

- **Generadas e integradas:** **73 / 73 (100 % completado)** ilustraciones en PNG, normalizadas y verificadas (`diferencias/`: 9/9, `escenas/`: 8/8, `arma/`: 20/20, `tarjetas/`: 36/36).
- **Pendientes de generar:** **0** — banco visual completo para los 75 retos de `data/expedicion/`.
- **`metas/`:** dos SVG hechos para «Flujo de agua» (`meta_lavacro` y `meta_campamento`), pendientes del visto bueno de Allan.
- **`metas/arbol_*.svg`:** piezas del árbol de «Flujo de agua» (tronco seco, tres copas de hojas y flor), arte original del proyecto pendiente del visto bueno de Allan. `PathGoal` las coloca y las hace brotar. Se importan con mipmaps.

## Inventario integrado (65)

### `diferencias/` (9 / 9 · 1152×864 · 4:3 exacto)

Las 3 tripletas comparten dimensiones exactas (`1152×864`), requisito de `SpotDifferenceExerciseData.is_valid()`. Diferencias reales verificadas visualmente y con mapa de píxeles:

| Archivo | Uso | Diferencias reales frente al `original` |
|---|---|---|
| `dif_angel_original.png` | `N1-P3-E2` | Base (ángel tocando trompeta) |
| `dif_angel_facil_3.png` | `N1-P3-E2` (F) | **3:** (1) borde del cuello de la túnica, (2) franjas de mangas/puños, (3) anillos de la trompeta |
| `dif_angel_dificil_5.png` | `N1-P3-E2` (D) | **5:** (1) borde del cuello, (2) franjas de mangas/puños, (3) anillos de la trompeta, (4) listón detrás de la espalda, (5) espiral del viento a la izquierda |
| `dif_sacerdote_arca_original.png` | `N2-P1-E2` | Base (sacerdote junto al Arca) |
| `dif_sacerdote_arca_facil_3.png` | `N2-P1-E2` (F) | **3:** (1) faja del sacerdote, (2) borla/amarre de la cortina derecha, (3) flecos del borde inferior izquierdo de la alfombra |
| `dif_sacerdote_arca_dificil_5.png` | `N2-P1-E2` (D) | **5:** (1) cola del turbante/mitra, (2) faja del sacerdote, (3) borla cortina derecha, (4) borla cortina izquierda, (5) flecos de la alfombra |
| `dif_vara_original.png` | `N4-P3-E1` | Base (vara florecida de Aarón) |
| `dif_vara_facil_3.png` | `N4-P3-E1` (F) | **3:** (1) capullo superior, (2) hojas del ramillete superior central, (3) almendra izquierda |
| `dif_vara_dificil_5.png` | `N4-P3-E1` (D) | **5:** (1) capullo superior de la flor, (2) capullo inferior de la flor, (3) nudo del tronco central, (4) hoja del ramillete superior, (5) almendra izquierda |

> **Etapa 3B2 (2026-12-24):** las tres tripletas parten de una base vectorial común; las seis variantes modifican únicamente las regiones previstas. Importación sin pérdida para los nueve PNG; seis recursos `.tres` recalibrados. [Registro](../../docs/design/montaje-diferencias-vectoriales.md).

### `escenas/` (8 / 8 · 1152×864 · 4:3)

Etapa 3B1 (24-12-2026): las ocho escenas se migraron a apariencia vectorial conservando propósito, rutas y resolución. Se recalibraron regiones de linterna de Arca y Sinaí; las de vara y maná se conservaron tras comprobación visual. [Registro](../../docs/design/escenas-tarjetas-vectoriales.md).
| Archivo | Descripción | Uso |
|---|---|---|
| `escena_arca_iluminada.png` | Arca iluminada en el Lugar Santísimo (tapa dorada + resplandor central) | `N2-P5-E2` (F) |
| `escena_arca_mal_acomodada.png` | Arca con vasija de maná, vara florecida y candelabro afuera | `N2-P5-E2` (D) |
| `escena_salon_mandamientos.png` | Salón con niño devolviendo lápiz/cuaderno y niña recogiendo libros *(origen: `escena_salon_obediencia.jpg`)* | `N3-P4-E3` (F) |
| `escena_monte_sinai.png` | Monte Sinaí con nube, fuego y barrera al pie | `N3-P4-E3` (D) |
| `escena_doce_varas.png` | Interior del Tabernáculo con varas secas y 1 vara florecida (once secas y una florecida; la consigna pide tocar la única florecida) | `N4-P2-E2` (F) |
| `escena_vara_signos_vida.png` | Vara florecida al amanecer con brotes, flores y almendras *(origen: `escena_vara_amanecer.jpg`)* | `N4-P2-E2` (D) |
| `escena_mana_promesas.png` | Desierto al amanecer con hojuelas brillantes *(origen: `escena_desierto_mana_brillante.jpg`)* | `N5-P1-E3` (F) |
| `escena_campamento_mana.png` | Campamento al amanecer con sol, canasta y hojuelas *(origen: `escena_campamento_mana_manana.jpg`)* | `N5-P1-E3` (D) |

### `arma/` (20 / 20)
Etapa 3B2: cuatro bases y 16 piezas regeneradas; se conservan sus rutas, escalas y anclas. Las tablas conjuntas tienen numeración I–IV / V–X.

**Bases (4 / 4 · 1152×864 · 4:3):**
| Archivo | Uso |
|---|---|
| `base_propiciatorio.png` | `N2-P5-E3` (F/D) |
| `base_arca_abierta.png` | `N3-P5-E3` (F/D) y `N5-P5-E3` (D) |
| `base_vara_seca.png` | `N4-P5-E3` (F/D) |
| `base_arca_interior_parcial.png` | `N5-P5-E3` (F) |

**Piezas sueltas (16 / 16 · 512×512 · alfa transparente verificado, geometría operativa conservada):**
| Archivo | Uso | Nota |
|---|---|---|
| `pieza_candelabro.png` | Distractor `N1-P5-E3` (D) y `N5-P5-E3` (D) | Alfa transparente |
| `pieza_borde_dorado.png` | `N2-P5-E3` (F/D) | Alfa transparente |
| `pieza_resplandor_divino.png` | `N2-P5-E3` (D) | Origen: `pieza_resplandor.png` |
| `pieza_vasija_barro.png` | Distractor `N2-P5-E3` (D) | Alfa transparente |
| `pieza_tabla_1.png` | `N3-P5-E3` (F/D) | Transparente de origen |
| `pieza_tabla_2.png` | `N3-P5-E3` (F/D) | Transparente de origen |
| `pieza_figura_barro.png` | Distractor `N3-P5-E3` (D) | Origen: `pieza_estatuilla_barro.png` |
| `pieza_hojas_verdes.png` | `N4-P5-E3` (F/D) | Transparente de origen |
| `pieza_flores_almendro.png` | `N4-P5-E3` (F/D) | Transparente de origen |
| `pieza_almendras.png` | `N4-P5-E3` (F/D) | Transparente de origen |
| `pieza_corona_oro.png` | Distractor `N4-P5-E3` (D) | Origen: `pieza_corona_rey.png` |
| `pieza_vasija_base.png` | `N5-P5-E3` (F) | Origen: `pieza_vasija_mana_vacia.png` |
| `pieza_hojuelas_mana.png` | `N5-P5-E3` (F) | Alfa transparente; geometría conservada |
| `pieza_vasija_mana_llena.png` | `N5-P5-E3` (F/D) | Alfa transparente; geometría conservada |
| `pieza_tablas_juntas.png` | `N5-P5-E3` (D) | Alfa transparente; geometría conservada |
| `pieza_vara_florecida.png` | `N5-P5-E3` (D) | Alfa transparente; geometría conservada |

### `tarjetas/` (36 / 36 · 1:1)

Etapa 3A (24-12-2026): las 18 tarjetas `objeto_*.png` se regeneraron con fondo transparente y se normalizaron a 512 × 512 (mismo tamaño operativo de importación). Las 17 activas mantienen sus rutas y respuestas; `objeto_panes_proposicion.png` es una reserva sin uso vigente. Etapa 3B1: retratos y lugares también migrados a 512 × 512 (mismo tamaño de importación); 12 activos y 6 de reserva. Los originales permanecen en Git. Canasta compartida nueva: `objetos/canasta.png`, 720 × 540. Ver [registro de recursos](../../docs/design/objetos-vectoriales.md).
- **Retratos (7 / 7):** `retrato_aaron.png`, `retrato_explorador.png`, `retrato_jesus.png`, `retrato_moises.png`, `retrato_pastor.png`, `retrato_rey_terrenal.png`, `retrato_soldado.png`.
- **Lugares y días (11 / 11):** `lugar_atrio.png`, `lugar_casa_comun.png`, `lugar_dia_cosecha.png`, `lugar_dia_expiacion.png`, `lugar_dia_trompetas.png`, `lugar_lugar_santisimo.png`, `lugar_lugar_santo.png`, `lugar_monte_carmelo.png`, `lugar_monte_olivos.png`, `lugar_monte_sinai.png`, `lugar_santuario.png`.
- **Objetos (18 / 18):** `objeto_biblia.png`, `objeto_brujula.png`, `objeto_cinturon_lino.png`, `objeto_gafas_perdon.png`, `objeto_lampara_aceite.png`, `objeto_lupa.png`, `objeto_mana.png`, `objeto_mesa_comun.png`, `objeto_mitra.png`, `objeto_mochila.png`, `objeto_panes_proposicion.png`, `objeto_piedra_desierto.png`, `objeto_propiciatorio.png`, `objeto_rama_palmera.png`, `objeto_tortas_cebada.png`, `objeto_tunica_lino.png`, `objeto_vara_aaron.png`, `objeto_varal_arca.png`.
