# Mapas vectoriales · EBV 2026

Fecha: 24-12-2026. Fuente de estilo: [Oasis aprobado por Allan](prototypes/oasis-vectorial-aprobado.webp). La imagen de cada mapa anterior del repositorio fue referencia de composición; ImageGen produjo nuevas ilustraciones 2D de apariencia vectorial, sin rótulos ni controles, con autorización para continuar la migración. No son SVG ni recursos de otro juego. Cada PNG original de generación se conserva en la sesión de producción; los WebP operativos se derivaron con ImageMagick, 756 × 1344, calidad 86. Los fondos anteriores permanecen en el historial Git. La aprobación específica de los cinco nuevos fondos aún está pendiente.

| Fondo operativo | PNG de referencia de producción | SHA-256 del PNG original | Tamaño WebP |
|---|---|---|---:|
| [campamento-base](../../assets/mapa/mapa-campamento-base.webp) | `exec-5bde5d2a-da76-4c7d-bed2-d7de5607987c.png` · 941x1672 | `f206f91d13852d0cf0b6e36d61db613c0528eeaea05c278c2de47b3a40caf483` | 138670 B |
| [valle-aguas](../../assets/mapa/mapa-valle-aguas.webp) | `exec-5d95546e-9e14-4ceb-a4ff-3a1d55e34b0e.png` · 941x1672 | `22d0052a92db025a7aff7c9f31a80989fe40c6130d9a6957d9f36faddfa5e73d` | 159752 B |
| [cumbre-piedra](../../assets/mapa/mapa-cumbre-piedra.webp) | `exec-da390bbb-208b-4618-98cf-520f7a52c5d5.png` · 941x1672 | `67048437216a20f458e3c2cfd7e46b58da40d1f9fdff3fc3b973f1ca002d0540` | 88366 B |
| [santuario](../../assets/mapa/mapa-santuario.webp) | `exec-d915e7f8-5718-4285-9544-9e0d13579640.png` · 941x1672 | `c49334065c9d9375b034c1d02a42961938044d720b0a5c55b9afed27e2858ac5` | 108186 B |
| [general](../../assets/mapa/mapa-general.webp) | `exec-a3723df0-e759-46fc-8905-90d0e66cc94a.png` · 941x1672 | `5caf87324506c91ab0f5750950d03a78dccaa45d5993d0088fc16837f46175fa` | 166814 B |
| [oasis-escondido](../../assets/mapa/mapa-oasis-escondido.webp) | `exec-f395a0ba-fa8a-439d-9a3a-3e242fed8249.png` · 941x1672 | `fa06a5c854f64631f2f8a808e86cc58c19f9cc417e345f74c38ab037cb6f6a91` | 110554 B |

## Revisión de topografía orgánica

Allan pidió eliminar mesetas simétricas y curvas repetidas. Se volvieron a generar Cumbre de Piedra, Valle de las Aguas y mapa general utilizando sus anteriores versiones vectoriales y las ilustraciones originales como referencia de topografía. Se conservan los seis escenarios, el puente, la ruta continua, las zonas y el estilo vectorial moderado. Las imágenes previas permanecen en Git. Se reajustaron 10 anclas del Valle y la Cumbre; no se cambiaron las alturas del mapa general. La primera iteración del Valle tenía un corte junto a la cascada, corregido en la versión final. 

## Anclas de las zonas desafío

Coordenadas normalizadas (x, y) sobre la imagen visible — de zona desafío 1 a 5, no sobre la ventana. Ajustadas según el sendero, el objetivo final y la distancia visual entre medallones.

| Nivel | P1 · P2 · P3 · P4 · P5 |
|---|---|
| [campamento-base](../../assets/mapa/mapa-campamento-base.webp) | (0.58, 0.9) · (0.42, 0.7) · (0.45, 0.5) · (0.77, 0.39) · (0.3, 0.23) |
| [valle-aguas](../../assets/mapa/mapa-valle-aguas.webp) | (0.51, 0.88) · (0.25, 0.685) · (0.17, 0.49) · (0.26, 0.295) · (0.47, 0.1) |
| [cumbre-piedra](../../assets/mapa/mapa-cumbre-piedra.webp) | (0.44, 0.9) · (0.78, 0.67) · (0.18, 0.52) · (0.76, 0.38) · (0.52, 0.18) |
| [oasis-escondido](../../assets/mapa/mapa-oasis-escondido.webp) | (0.35, 0.9) · (0.72, 0.75) · (0.18, 0.57) · (0.27, 0.37) · (0.65, 0.24) |
| [santuario](../../assets/mapa/mapa-santuario.webp) | (0.75, 0.8) · (0.21, 0.63) · (0.74, 0.45) · (0.21, 0.33) · (0.55, 0.18) |

El mapa general mantiene `map_heights = PackedFloat32Array(0.86, 0.7, 0.51, 0.315, 0.13)`; corresponde a campamento, río/puente, cumbre, oasis y santuario. Los rótulos siguen alternando de lado y el mapa no incorpora textos ni controles.

## Verificación

- Los seis WebP se importaron y cargaron en Godot 4.8 con tamaño 756 × 1344.
- Prueba headless aislada usando los scripts reales `ImageBoard` e `ImageFitting` de main y controles de prueba con tamaño mínimo 164 × 175 (huella aproximada del `PointMarker` actual): las 25 anclas coinciden con los centros calculados por el tablero, no se solapan ni salen del tablero a 720 × 1000, 720 × 920 y 1200 × 1000.
- La suite completa de GitHub Actions de la etapa anterior terminó correctamente ([Godot QA](https://github.com/allanbts17/ebv-2026/actions/runs/51606047135)); debe repetirse para la revisión orgánica. Prueba aislada de los seis fondos y 25 anclas repetida tras el ajuste: 0 errores.
- Pendiente: comprobar en escenas completas con los medallones reales, sus estrellas y rótulos, la interacción, estados, escalado y aspecto en móvil/web; prueba de regresión completa. Revisar fondos de forma individual con Allan antes de publicar.

## Siguiente

Etapa 3: objetos, iconografía y recursos de retos. Etapa 4: interfaz. Etapa 5: pulido, parpadeo y expresiones de exploradores.
