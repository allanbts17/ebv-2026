# Etapa 3B1 — Retratos, lugares y escenas vectoriales

24-12-2026. Allan revisó la PWA de las etapas 1, 2 y 3A y pidió continuar. Se conserva la rama de revisión; la portada, guías, mapas y reglas no se modifican en este lote.

[Muestra de las 18 tarjetas](prototypes/tarjetas-vectoriales.webp) · [Muestra de las ocho escenas](prototypes/escenas-vectoriales.webp).

## Origen y continuidad

Ilustraciones originales de la migración de EBV generadas con ImageGen, a partir de las imágenes existentes de este repositorio y la referencia 3A. No son SVG, no contienen material de terceros descargado. Se separaron las celdas, eliminaron 1–2 píxeles de juntas, ajustaron proporcionalmente a los lienzos operativos y exportaron PNG. Las imágenes fuente anteriores están en Git. Se preservaron las rutas y los .import existentes.

| Familia | Cantidad | Fuente generada PNG | SHA-256 |
|---|---:|---|---|
| Retratos A | 4 | exec-c27084a6-c5b0-4dce-b228-9e5cd542335f.png | 2171e6dbc6d3f1caac1b7d73ded10df7c408dea87beba22b9ca4b178f85eff07 |
| Retratos B | 3 | exec-4c179170-70fb-4ff1-9a47-28c451392e57.png | 099098d4e200315f8208c39a5cf3fe47618a0ca723b0dc6097c6554077713db0 |
| Lugares A | 6 | exec-b3bebdcf-a4b0-4f7f-91c1-a1d8e389e998.png | 7ba24190e44bc9b50f5ea9f4a620945091b6149e41766dd1fa1d5ad1d367c7c4 |
| Lugares B | 5 | exec-e95142ab-85a7-4880-868c-900d0e121182.png | 013390d2c620617cf642a044297cd4520e11c67e994e9a88a8718da71e5fbc74 |
| Rompecabezas | 4 | exec-24d8e07c-f7ac-48b6-ab7a-2138942b5f64.png | 505a64c6cfb489c90eba2f5822c9aad577d8cc7f3d68baadb1cabfbbfee746e0 |
| Búsquedas | 4 | exec-852a906f-65fa-4daa-8c37-fd9e40b363f2.png | d689e0099eb8ab82cc68da221750a87888734282c6bf0c8c870eac8a7fd96608 |

Tarjetas: 512×512, escala de importación anterior, 12 en uso entre 83 archivos de ejercicios/variantes y 6 en reserva. Escenas: 1152×864, 4:3 exacto. El conjunto fuente baja de 67.375.215 a 14.242.483 bytes; no es una medición de la PWA. Los cuatro rompecabezas conservan contenido (incluida la colocación intencionalmente incorrecta del candelabro, vara y maná alrededor del Arca) sin modificar divisiones o datos. El retrato genérico de explorador es una tarjeta de reserva, no reemplaza a Mateo.

## Linterna

| Ejercicio | Objetivo(s) y regiones normalizadas x, y, ancho, alto |
|---|---|
| N2-P1-E3 | Tapa (0.21, 0.51, 0.58, 0.10); luz (0.38, 0.13, 0.24, 0.33). |
| N3-P1-E3 | Nube (0.04, 0.015, 0.92, 0.15); fuego (0.39, 0.17, 0.23, 0.23); barrera (0.01, 0.75, 0.98, 0.10). Se evita solapar fuego y región de nube. |
| N4-P2-E1 | Vara única florecida, región previa (0.595, 0.3, 0.105, 0.59). |
| N5-P1-E3 | Dos hojuelas doradas, regiones previas (0.15, 0.66, 0.22, 0.2) y (0.67, 0.56, 0.19, 0.18). |

Coordenadas contrastadas visualmente contra las imágenes cortadas definitivas. Se mantienen textos, objetivos, soluciones, radio de luz y dificultad. Godot 4.8 headless: importadas y cargadas 26 texturas con los mismos ajustes .import y dimensiones, 0 errores; la prueba aislada no sustituye la interacción real.

## Siguiente lote (3B2)

Las nueve imágenes de diferencias y las veinte piezas/bases de montaje, incluidos recursos de Arca compartidos, conservan el arte anterior. En diferencias, usar una base común y modificaciones estrictamente localizadas, comprobar cantidad y región de cada cambio; no generar variantes completas independientes. En montaje, validar la silueta, tamaño, orientación, anclas, piezas y aciertos. Después, etapa 3C (metas y sellos), etapa 4 (interfaz) y etapa 5 (pulido).
