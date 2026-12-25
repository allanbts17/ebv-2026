# Plan de adaptación a pantallas

Revisión del 2026-12-25, a partir de dos problemas vistos por Allan en computadora. Complementa la sección 5 de [`PENDIENTES.md`](PENDIENTES.md).

## Cómo se adapta hoy el juego

El juego se diseña a 720 × 1280 y la ventana se escala por el alto (`canvas_items`, `expand`). Todo se juega en una columna de 720 unidades, centrada; `PaperBackdrop` continúa el papel y el paisaje a los lados. En pantallas más alargadas que 9:16 la columna ocupa todo el ancho y crece hacia abajo. En las demás aparecen lados: computadoras, tabletas y también celulares cortos o con las barras del navegador visibles.

Tamaños revisados con capturas de 14 pantallas: 360×640, 390×844, 360×560, 768×1024, 1024×768, 1280×610, 1280×540 y 844×390.

## Hallazgos

| # | Problema | Dónde se ve | Etapa |
|---|---|---|---|
| 1 | El fondo oscuro del diálogo cubre solo la columna; tocar los lados tampoco avanza el texto | Toda ventana más ancha que 9:16 | 1 |
| 2 | Lo mismo en la pausa y en todos los avisos (`InfoDialog`), en el velo entre pantallas y en los laboratorios | Igual | 1 |
| 3 | El marco de la portada dibuja la silueta de un celular | Igual; en celular, queda pegado al borde | 1 |
| 4 | El polvo de la portada y el confeti se cortan en el borde de la columna | Igual | 1 |
| 5 | «Ajustes de audio», abierto desde la pausa, no coincide con la cabecera y el pie que se ven a los lados | Igual | 1 |
| 6 | En un celular horizontal todo queda diminuto: un botón de 96 unidades mide unos 29 px (se recomiendan 48) | 844×390 | 2 |
| 7 | No se consideran la muesca ni la barra inferior del celular | Celulares con muesca, sobre todo con el juego instalado | 2 |
| 8 | En ventanas de poco alto, los textos secundarios de 24 unidades bajan a unos 11 px | Portátiles de 1366×768 | 3 |
| 9 | En pantallas anchas los retos usan solo la columna central; los lados quedan vacíos | Computadora y tableta horizontal | 3 |

Lo que ya funciona: mapas, zonas, cabeceras y pies se extienden a todo el ancho; ninguna de las pantallas revisadas corta textos ni botones.

## Etapa 1 · Capas a pantalla completa (hecha el 2026-12-25)

- Sacar de la columna el velo, los diálogos, los avisos y el bloqueo de toques: cubren la ventana entera. Su contenido (retratos, ventana de texto, tarjeta y «Saltar») sigue centrado en el mismo sitio.
- Quitar el marco de la portada en todos los tamaños. Extenderlo a la ventana lo dejaría pegado a los bordes, donde lo cortan las esquinas redondeadas de los celulares.
- En ventanas anchas, la portada muestra el paisaje extendido completo, sin la unión entre la columna y los lados. Cerrar también la línea de un píxel que aparecía en esa unión.
- Hacer que los lados sigan a «Ajustes de audio».
- Repartir el polvo y el confeti por todo el ancho.
- Hacer lo mismo en los laboratorios.
- Prueba automática en seis tamaños: `tests/ui/responsive_test.tscn`.

## Etapa 2 · Celulares (requiere decisión de Allan)

- **Celular horizontal.** Propuesta: un aviso «Gira tu celular», solo en pantallas táctiles de poco alto, que detiene el reloj del reto. La alternativa es rediseñar cada reto en horizontal.
- **Muesca y barras.** Leer el área segura y apartar de ella cabecera, pie, diálogos y avisos; los fondos siguen llegando al borde. Hay que comprobarlo en celulares reales.

## Etapa 3 · Computadora y tableta (requiere decisión de Allan)

- **Letra pequeña.** Subir los textos secundarios a 28 unidades o más donde quepan.
- **Espacio lateral.** Propuesta: conservar la columna y no rediseñar los 21 formatos. Si se quiere aprovechar, empezar por los que ganan con el ancho: diferencias, búsquedas y rompecabezas.
