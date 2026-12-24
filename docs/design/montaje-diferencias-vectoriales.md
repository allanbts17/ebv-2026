# Etapa 3B2 — Montaje, Arca y diferencias vectoriales

24-12-2026. Continuación de [etapa 3B1](escenas-tarjetas-vectoriales.md) en la rama de vista previa. Se conserva el diseño de los niños, los mapas y el propósito de cada ejercicio. Se migra el banco completo de montaje y diferencias; sin cambiar las mecánicas ni la cantidad de aciertos.

## Recursos integrados

- `assets/trivias/arma/`: cuatro bases 1152 × 864 y 16 piezas con alfa de 512 × 512 (mismo tamaño operativo de importación anterior). Se preservan los límites visibles y las posiciones/escala de las piezas. Candelabro de siete brazos; tablas I–IV y V–X; vara, vasijas y maná.
- `assets/arca/`: cinco WebP transparentes, conservando dimensiones originales, silueta funcional, varales, tapa, querubines y coordenadas del montaje y linterna.
- `assets/trivias/diferencias/`: nueve PNG 1152 × 864, tres tripletas que parten de una base vectorial común. Las variantes se componen con ediciones localizadas de la imagen generada, no con regeneraciones completas independientes. Compresión de importación sin pérdida en las nueve imágenes.
- Se recalibran seis recursos `.tres` de N1-P3-E2, N2-P1-E2 y N4-P3-E1: zonas normalizadas y nombres correspondientes a los cambios visibles; no se modifican consignas, explicaciones, pistas ni reglas.

## Comprobaciones

Godot 4.8, proyecto aislado con los metadatos del repositorio: 34 de 34 texturas importadas, cero fallos, dimensiones y transparencia verificadas. Los nueve PNG de diferencias importados coinciden píxel a píxel con sus archivos fuente. Comparación RGB de cada variante con su base: píxeles con delta superior a 20 por zona y cero píxeles modificados fuera de la unión de las zonas. Se comprobaron también las superposiciones de montaje contra las anclas existentes. Queda pendiente probar la interacción de cada ejercicio en el juego real.

| Variante | Zonas | Píxeles significativos por zona | Píxeles fuera |
|---|---|---|---|
| angel_facil_3 | Cuello de la túnica · Franjas de las mangas · Anillos de la trompeta | 4343, 10144, 1843 | 0 |
| angel_dificil_5 | Viento junto a las nubes · Listón a la espalda · Cuello de la túnica · Franjas de las mangas · Anillos de la trompeta | 29953, 30020, 4343, 10144, 1843 | 0 |
| sacerdote_arca_facil_3 | Faja del sacerdote · Borla de la cortina derecha · Flecos de la alfombra | 28192, 4814, 9745 | 0 |
| sacerdote_arca_dificil_5 | Cola del turbante · Faja del sacerdote · Borla de la cortina derecha · Borla de la cortina izquierda · Flecos de la alfombra | 4308, 28192, 4814, 4384, 9745 | 0 |
| vara_facil_3 | Capullo de arriba · Hojas de arriba · Almendra izquierda | 3648, 61500, 15043 | 0 |
| vara_dificil_5 | Nudo del tallo · Capullo de arriba · Capullo de abajo · Hojas de arriba · Almendra izquierda | 2933, 3648, 2936, 64311, 15043 | 0 |

## Siguiente etapa

3C: metas de flujo, sellos y recursos de dinámicas (reloj y estrellas); después etapa 4: interfaz gráfica. Los originales se conservan en el historial Git. No se fusiona main ni se publica Firebase desde esta rama.
