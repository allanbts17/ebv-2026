# Etapa 3A — Objetos vectoriales
24-12-2026. Continuidad de la estética aprobada: formas claras de detalle intermedio, geometría orgánica, 2–3 tonos, oro/arena/terracota, sin texturas pictóricas ni brillo fotorrealista.

[Muestra de revisión sobre crema](prototypes/objetos-vectoriales.webp).

## Inventario y fuentes

Ilustraciones originales generadas por ImageGen para este proyecto usando la referencia visual aprobada de cofre, brújula, estrella y pergamino. No son SVG ni se atribuyen al pack de terceros previo. Originales PNG conservados en la sesión de producción, derivados PNG mediante recorte técnico de celdas, eliminación de residuos alfa débiles, escalado proporcional y centrado sobre lienzo transparente. Se mantienen las rutas de los 24 recursos existentes y se añade un PNG de canasta. Los archivos anteriores están en Git.

| Familia | Recursos | PNG fuente | SHA-256 |
|---|---|---|---|
| Recompensas | 6: cofre, brújula, estrella, pergamino, libro, candado | `exec-2fd7395c-7e50-4cc9-9911-14526f666d59.png` (1536x1024) | `dfcd4fdc9ffe3b1b82bfde628d57cd3b704355d27be49ad467202de25e52df79` |
| Aventura | 6: Biblia, brújula, lupa, gafas, mochila, lámpara | `exec-896cada2-9514-4399-9bf4-fb8945545fe4.png` (1536x1024) | `6e688f01e05d19d12f5ec674c3b89ecea54dda0b61938e2d34993cfa79dbebee` |
| Santuario | 5: cinturón, mitra, túnica, propiciatorio, mesa | `exec-f9850bc5-b786-4e49-84ba-94ce14a956e2.png` (1536x1024) | `f25dedf623287ce244749261b0896277362dcc08170c335e0448f0f002f6999d` |
| Naturaleza | 6: maná, piedra, tortas, vara, varal, palmera | `exec-8d396d80-6183-4487-baf5-d18bb35110f2.png` (1536x1024) | `b2040e50a99f0371cb2aa13fd18b066684d64b97049ec48a2765f3fcdf25d796` |
| Panes | 1: 12 panes en bandeja (reserva) | `exec-8fb64363-6245-41c1-86fe-c702044b2250.png` (1774x887) | `fc344d998349fd1db42faa4a945c0f3578d21a736b5aadd732eec8e5bd3368e9` |
| Canasta | 1: canasta de dos minijuegos | `exec-8a8fd662-7852-49b7-890d-c19dd5677e96.png` (1448x1086) | `2ea79e5fed0848d820cec39e2bef04e87fd6c263e5193c81efa8a9f030f2a4bf` |

Las 18 tarjetas ahora pesan 2.167.004 bytes frente a 34.220.637 bytes de los originales (94 % menos en archivos fuente, no una medición de descarga web); importación operativa 512 × 512 sin cambios de identificadores. De 83 ejercicios/variantes de los niveles se encontraron 17 tarjetas de objetos activas; la de panes no aparece en el banco vigente, pero se conserva y muestra doce piezas. No se modificaron respuestas ni datos de ejercicios.

Canasta: 720 × 540, transparente, sustituye el SVG en ambas escenas. Arte ajustado a 4:3; `BasketTokens.ART_ASPECT` corresponde al PNG y `CatchExerciseView.MOUTH` se alinea a la boca visible (x .10, y .46, ancho .80, alto .16); se conserva tamaño de juego, velocidades y reglas. Se mantiene el SVG anterior como referencia.

## Verificación y próximos pasos

- Godot 4.8 headless: las 25 texturas se importaron y cargaron con tamaños correctos y esquinas transparentes, usando los ajustes de importación existentes para las 24 sustituciones. También se verificó la geometría de boca con ImageFitting y dibujado de fichas con BasketTokens aislado. 0 errores. No equivale a prueba completa del juego.
- Regresión completa de los mapas revisados (etapa 2) pasó: [Godot QA](https://github.com/allanbts17/ebv-2026/actions/runs/51610999407).
- Pendiente: CI del nuevo commit, revisión en pantallas, acierto/error y captura táctil real.
- Etapa 3B: escenas, retratos, diferencias y piezas de montaje. Generar y aprobar por ejercicio; para diferencias y búsquedas preservar exactamente regiones, cantidad de cambios y soluciones; para montaje, conservar escala y anclas. No reemplazar automáticamente.
- Etapa 3C: metas de agua, sellos, reloj, estrellas y otros recursos de dinámicas; etapa 4: revisión de la interfaz completa.
