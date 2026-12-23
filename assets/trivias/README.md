# Ilustraciones de trivias (`assets/trivias/`)

Banco visual para los **42 ejercicios dependientes de imagen** (`docs/Planificacion_Trivias_EBV_2026.md`): «¿Quién o qué es?», «Encuentra en la escena», «Encuentra las diferencias» y «Arma la escena».

> **Arte reutilizado intacto:** `assets/arca/` (`arca-ilustracion.webp`, `arca-base.webp`, `arca-tapa.webp`, `querubin-izquierdo.webp`, `querubin-derecho.webp`) cubre `N1-P3-E1` (Fácil y Difícil), `N1-P5-E3` y los querubines de `N2-P5-E3`. No se modifica.

## Estado actual (2026-12-22)

- **Generadas y listas:** **11 / 73** ilustraciones (convertidas a PNG; las piezas sueltas de `arma/` tienen fondo blanco removido a transparencia).
- **Pendientes por límite de cuota del generador (`HTTP 429 RESOURCE_EXHAUSTED` en `gemini-nano-banana-3`, reinicio ~5 h):** **62 / 73** ilustraciones.

## Generadas (11)

### `tarjetas/` (6 / 36 · 1024×1024 · 1:1)
| Archivo | Descripción | Uso |
|---|---|---|
| `retrato_moises.png` | Retrato de Moisés con cayado y dos tablas | `N3-P1-E1` (F) |
| `retrato_rey_terrenal.png` | Rey bíblico con corona y manto púrpura | `N2-P3-E1` (F) |
| `retrato_pastor.png` | Joven pastor bíblico con oveja | `N3-P1-E1` (F) |
| `objeto_tunica_lino.png` | Túnica blanca sencilla de lino | `N1-P2-E1` (D) |
| `objeto_propiciatorio.png` | Tapa dorada del Arca con querubines | `N2-P1-E1` (F) |
| `objeto_mesa_comun.png` | Mesa sencilla rústica de madera | `N2-P1-E1` (F) |

### `escenas/` (2 / 8 · 1152×864 · 4:3)
| Archivo | Descripción | Uso |
|---|---|---|
| `escena_arca_iluminada.png` | Arca iluminada en el Lugar Santísimo (tapa dorada + resplandor central) | `N2-P5-E2` (F) |
| `escena_doce_varas.png` | Interior del Tabernáculo con varas secas y 1 vara florecida *(nota visual: muestra 10 secas + 1 florecida = 11 en total; la consigna pide tocar la única florecida)* | `N4-P2-E2` (F) |

### `arma/` (3 / 20)
| Archivo | Dimensiones | Uso |
|---|---|---|
| `base_arca_interior_parcial.png` | 1152×864 (4:3) | `N5-P5-E3` (F) |
| `pieza_candelabro.png` | 1024×1024 (alfa transparente) | Distractor `N1-P5-E3` (D) y `N5-P5-E3` (D) |
| `pieza_borde_dorado.png` | 1024×1024 (alfa transparente) | `N2-P5-E3` (F/D) |

### `diferencias/` (0 / 9)
Ninguna generada todavía (prioridad #1 al reponer cuota).

## Pendientes de generar (62)

### Prioridad 1 · `diferencias/` (9 · 4:3 apaisadas; originales + ediciones exactas)
- `dif_angel_original.png`, `dif_angel_facil_3.png`, `dif_angel_dificil_5.png` (`N1-P3-E2`)
- `dif_sacerdote_arca_original.png`, `dif_sacerdote_arca_facil_3.png`, `dif_sacerdote_arca_dificil_5.png` (`N2-P1-E2`)
- `dif_vara_original.png`, `dif_vara_facil_3.png`, `dif_vara_dificil_5.png` (`N4-P3-E1`)

### Prioridad 2 · `escenas/` (6 · 4:3 apaisadas)
- `escena_arca_mal_acomodada.png` (`N2-P5-E2` D)
- `escena_salon_mandamientos.png` (`N3-P4-E3` F)
- `escena_monte_sinai.png` (`N3-P4-E3` D)
- `escena_vara_signos_vida.png` (`N4-P2-E2` D)
- `escena_mana_promesas.png` (`N5-P1-E3` F)
- `escena_campamento_mana.png` (`N5-P1-E3` D)

### Prioridad 3 · `arma/` (17 · 3 bases 4:3 + 14 piezas 1:1 sobre blanco puro)
- Bases: `base_propiciatorio.png`, `base_arca_abierta.png`, `base_vara_seca.png`
- Piezas: `pieza_resplandor_divino.png`, `pieza_vasija_barro.png`, `pieza_tabla_1.png`, `pieza_tabla_2.png`, `pieza_figura_barro.png`, `pieza_hojas_verdes.png`, `pieza_flores_almendro.png`, `pieza_almendras.png`, `pieza_corona_oro.png`, `pieza_vasija_base.png`, `pieza_hojuelas_mana.png`, `pieza_vasija_mana_llena.png`, `pieza_tablas_juntas.png`, `pieza_vara_florecida.png`

### Prioridad 4 · `tarjetas/` (30 · 1:1 cuadradas)
- Retratos (4): `retrato_aaron.png`, `retrato_jesus.png`, `retrato_explorador.png`, `retrato_soldado.png`
- Lugares y días (11): `lugar_santuario.png`, `lugar_casa_comun.png`, `lugar_atrio.png`, `lugar_lugar_santo.png`, `lugar_lugar_santisimo.png`, `lugar_dia_expiacion.png`, `lugar_dia_cosecha.png`, `lugar_dia_trompetas.png`, `lugar_monte_sinai.png`, `lugar_monte_olivos.png`, `lugar_monte_carmelo.png`
- Objetos (15): `objeto_cinturon_lino.png`, `objeto_mitra.png`, `objeto_gafas_perdon.png`, `objeto_brujula.png`, `objeto_lupa.png`, `objeto_vara_aaron.png`, `objeto_varal_arca.png`, `objeto_rama_palmera.png`, `objeto_mana.png`, `objeto_piedra_desierto.png`, `objeto_panes_proposicion.png`, `objeto_tortas_cebada.png`, `objeto_biblia.png`, `objeto_mochila.png`, `objeto_lampara_aceite.png`
