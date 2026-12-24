# Mapas vectoriales · EBV 2026

Fecha: 24-12-2026. Fuente de estilo: [Oasis aprobado por Allan](prototypes/oasis-vectorial-aprobado.webp). La imagen de cada mapa anterior del repositorio fue referencia de composición; ImageGen produjo nuevas ilustraciones 2D de apariencia vectorial, sin rótulos ni controles, con autorización para continuar la migración. No son SVG ni recursos de otro juego. Cada PNG original de generación se conserva en la sesión de producción; los WebP operativos se derivaron con ImageMagick, 756 × 1344, calidad 86. Los fondos anteriores permanecen en el historial Git. La aprobación específica de los cinco nuevos fondos aún está pendiente.

| Fondo operativo | PNG de referencia de producción | SHA-256 del PNG original | Tamaño WebP |
|---|---|---|---:|
| [campamento-base](../../assets/mapa/mapa-campamento-base.webp) | `exec-5bde5d2a-da76-4c7d-bed2-d7de5607987c.png` · 941x1672 | `f206f91d13852d0cf0b6e36d61db613c0528eeaea05c278c2de47b3a40caf483` | 138670 B |
| [valle-aguas](../../assets/mapa/mapa-valle-aguas.webp) | `exec-a8d4c5a9-7c77-4b13-a5ed-5a47be7f57f7.png` · 941x1672 | `55dc6908568af404bd276f70df8518c82f4112061db0798eae4495c5bca10a16` | 133318 B |
| [cumbre-piedra](../../assets/mapa/mapa-cumbre-piedra.webp) | `exec-1f24bc9e-e67b-4c11-9a0e-50eb95c9f440.png` · 941x1672 | `abeec4d8bd3567954c8729f461c62ee595ad2f1bc83a99cfa64ba317dcb0514e` | 88986 B |
| [santuario](../../assets/mapa/mapa-santuario.webp) | `exec-d915e7f8-5718-4285-9544-9e0d13579640.png` · 941x1672 | `c49334065c9d9375b034c1d02a42961938044d720b0a5c55b9afed27e2858ac5` | 108186 B |
| [general](../../assets/mapa/mapa-general.webp) | `exec-cb9fd5d9-d6f1-44e8-a561-ede6e6cfcaf1.png` · 941x1672 | `ae9991adc7497fde5da67c559cc6728804393d351613a45ac460c5928382ecdc` | 147716 B |
| [oasis-escondido](../../assets/mapa/mapa-oasis-escondido.webp) | `exec-f395a0ba-fa8a-439d-9a3a-3e242fed8249.png` · 941x1672 | `fa06a5c854f64631f2f8a808e86cc58c19f9cc417e345f74c38ab037cb6f6a91` | 110554 B |

## Anclas de los puntos

Coordenadas normalizadas (x, y) sobre la imagen visible — de punto 1 a 5, no sobre la ventana. Ajustadas según el sendero, el objetivo final y la distancia visual entre medallones.

| Nivel | P1 · P2 · P3 · P4 · P5 |
|---|---|
| [campamento-base](../../assets/mapa/mapa-campamento-base.webp) | (0.58, 0.9) · (0.42, 0.7) · (0.45, 0.5) · (0.77, 0.39) · (0.3, 0.23) |
| [valle-aguas](../../assets/mapa/mapa-valle-aguas.webp) | (0.62, 0.85) · (0.6, 0.62) · (0.22, 0.51) · (0.69, 0.4) · (0.35, 0.18) |
| [cumbre-piedra](../../assets/mapa/mapa-cumbre-piedra.webp) | (0.47, 0.89) · (0.29, 0.69) · (0.67, 0.51) · (0.29, 0.29) · (0.62, 0.17) |
| [oasis-escondido](../../assets/mapa/mapa-oasis-escondido.webp) | (0.35, 0.9) · (0.72, 0.75) · (0.18, 0.57) · (0.27, 0.37) · (0.65, 0.24) |
| [santuario](../../assets/mapa/mapa-santuario.webp) | (0.75, 0.8) · (0.21, 0.63) · (0.74, 0.45) · (0.21, 0.33) · (0.55, 0.18) |

El mapa general mantiene `map_heights = PackedFloat32Array(0.86, 0.7, 0.51, 0.315, 0.13)`; corresponde a campamento, río/puente, cumbre, oasis y santuario. Los rótulos siguen alternando de lado y el mapa no incorpora textos ni controles.

## Verificación

- Los seis WebP se importaron y cargaron en Godot 4.8 con tamaño 756 × 1344.
- Prueba headless aislada usando los scripts reales `ImageBoard` e `ImageFitting` de main y controles de prueba con tamaño mínimo 164 × 175 (huella aproximada del `PointMarker` actual): las 25 anclas coinciden con los centros calculados por el tablero, no se solapan ni salen del tablero a 720 × 1000, 720 × 920 y 1200 × 1000.
- Pendiente: comprobar en escenas completas con los medallones reales, sus estrellas y rótulos, la interacción, estados, escalado y aspecto en móvil/web; prueba de regresión completa. Revisar fondos de forma individual con Allan antes de publicar.

## Siguiente

Etapa 3: objetos, iconografía y recursos de ejercicios. Etapa 4: interfaz. Etapa 5: pulido, parpadeo y expresiones de exploradores.
