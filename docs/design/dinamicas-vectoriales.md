# Etapa 3C — Metas, sellos y dinámicas

24-12-2026 · Estética vectorial de detalle intermedio: contornos cálidos, facetas de sombra y luces simples, lectura en tamaños pequeños. Arte SVG original dibujado para el proyecto, sin fuentes de terceros nuevas. Referencia: Oasis aprobado y los objetos y escenas de etapas 3A–3B2.

| Recurso | Cambio | Contrato preservado |
|---|---|---|
| `assets/trivias/metas/meta_campamento.svg`, `meta_lavacro.svg` | Campamento y lavacro con sombras planas, agua y detalles de materiales | 256 × 256, alfa, rutas, escala y estado apagado/activado |
| `assets/theme/icons/clue_*.svg` | Alas, tapa del Arca, tablas, rama florecida y canasta | 80 × 80, mismos motivos y rutas de los sellos y pistas, estados intactos |
| `assets/ui/dynamics/star-earned.svg`, `star-empty.svg` | Estrellas dorada y vacía | 96 × 96, área, conteo, separación y tamaño lógico de `StarRow` iguales |
| `assets/ui/dynamics/hourglass-frame.svg` | Marco con veta dorada; arena sigue dibujándose dinámicamente | 96 × 136, tamaño lógico 24 × 34, número de segundos, alerta y animación intactos |
| SealBadge | Lacre de borde orgánico y luz, estado bloqueado discreto | Cuatro estados, símbolos, huella y progreso intactos |
| PathTile / PathEnds | Relieve de piedra, roca facetada, manantial con reflejos | Tipo y rotación de canal, uniones, agua seca/mojada, posición de entrada/salida intactas |
| LockBody / ArcadeItem | Arco metálico, brillo de madera y remaches; reflejos de burbuja | Animación de apertura, rueda, tamaño, estado y zona táctil sin cambios |

La canasta y brújula usadas por dinámicas ya fueron migradas en 3A; no se duplican. Excavación y sello de inspector conservan su dibujo funcional; revisión visual de la tarjeta y los fondos de interfaz en etapa 4.

## Validación

- Se mantienen los siete metadatos de importación existentes y se añaden los tres de nuevos SVG. Godot 4.8 importó los 10 recursos con dimensiones y transparencia verificadas.
- Se rasterizaron en el motor y revisaron las diez ilustraciones. Se ejecutó un proyecto aislado con las clases reales y dependencias del juego: límites de estrellas, segundos y aviso, estado y símbolo de sello, instanciación de los cuatro tipos de loseta con giro, meta, apertura y burbuja. Cero fallos. No sustituye la prueba visual en dispositivo ni la regresión completa.
- La etapa 3B2 pasó QA global en GitHub (run 51642902189). La revisión 3C se publicará únicamente por el pipeline beta de GitHub heredado del main 3029a60.

## Continuación

Etapa 4: interfaz gráfica, componentes, pantallas y estados; respetar tipografía, accesibilidad, contrastes y navegación. Revisión posterior en dispositivos. Etapa 5: pulido.
