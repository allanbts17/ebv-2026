# Plan de adaptación a pantallas

Complementa la sección 4 de [`PENDIENTES.md`](PENDIENTES.md). La etapa 1 (capas a todo el ancho) se hizo el 2026-12-25; las otras dos esperan decisiones de Allan.

## Cómo se adapta hoy el juego

El juego se diseña a 720 × 1280 y la ventana se escala por el alto (`canvas_items`, `expand`). Todo se juega en una columna de 720 unidades, centrada; `PaperBackdrop` continúa el papel y el paisaje a los lados. En pantallas más alargadas que 9:16 la columna ocupa todo el ancho y crece hacia abajo. En las demás aparecen lados: computadoras, tabletas y también celulares cortos o con las barras del navegador visibles.

Los diálogos, los avisos, la pausa, el velo y el bloqueo de toques cubren la ventana entera, con su contenido centrado. Los comprueba en seis tamaños `tests/ui/responsive_test.tscn`.

## Etapa 2 · Celulares

- **Celular horizontal.** Todo queda diminuto: en 844×390, un botón de 96 unidades mide unos 29 px (se recomiendan 48). Propuesta: un aviso «Gira tu celular», solo en pantallas táctiles de poco alto, que detiene el reloj del reto. La alternativa es rediseñar cada reto en horizontal.
- **Muesca y barras.** Hoy no se consideran. Leer el área segura y apartar de ella cabecera, pie, diálogos y avisos; los fondos siguen llegando al borde. Hay que comprobarlo en celulares reales, sobre todo con el juego instalado.

## Etapa 3 · Computadora y tableta

- **Letra pequeña.** En ventanas de poco alto (1366×768), los textos secundarios de 24 unidades bajan a unos 11 px. Subirlos a 28 o más donde quepan.
- **Espacio lateral.** Los retos usan solo la columna central. Propuesta: conservarla y no rediseñar los 21 formatos. Si se quiere aprovechar el ancho, empezar por los que ganan con él: diferencias, búsquedas y rompecabezas.
