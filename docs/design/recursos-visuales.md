# Registro de recursos visuales

Procedencia, medidas y contratos del arte adaptado a la estética vectorial (24 y 25-12-2026). Las reglas de arte están en [DESIGN.md](../../DESIGN.md).

- **Ilustraciones (WebP y PNG):** originales del proyecto generadas con ImageGen a partir del arte anterior y de la [referencia aprobada](prototypes/oasis-vectorial-aprobado.webp). No son SVG ni material de terceros. Las versiones anteriores están en git.
- **SVG:** dibujo original del proyecto. Los medallones y algunas alternativas de recompensas derivan de recursos CC0; ver [licencias](../../assets/ui/licenses/rewards-SOURCES.txt).
- **Personajes y logo:** material del evento aportado por Allan; las adaptaciones conservan su diseño.
- **Muestras:** [objetos](prototypes/objetos-vectoriales.webp), [tarjetas](prototypes/tarjetas-vectoriales.webp) y [escenas](prototypes/escenas-vectoriales.webp).

## Medidas y contratos

Al sustituir un recurso, conservar su ruta, su `.import`, su medida y lo indicado aquí.

| Recurso | Medida | Contrato |
|---|---|---|
| `assets/mapa/mapa-*.webp` | 756 × 1344 | Medallones en `point_positions` de cada zona y `map_heights` de la expedición, en fracciones de la imagen visible. Se ajustan al sendero; no deben solaparse (huella de 164 × 175) ni salirse. |
| `assets/mapa/extensiones/` | 1536 × 1024 | Fuente de los panoramas; no se usa en el juego ni se exporta. Redibuja el mapa más ancho, pero desplazado y con otra escala. |
| `assets/mapa/panoramas/` | 2016 × 1344 | Los genera `tools/generar_panoramas.py` a partir del mapa y su extensión: el centro es el mapa original y los lados, la extensión alineada con él. La unión va dentro de los 130 px de cada borde, donde el juego muestra el panorama en lugar del mapa (`ImageBoard.SEAM_BAND`). Si la pantalla es más ancha, `map_extension.gdshader` desvanece los extremos hacia el papel (`ImageBoard.SIDE_FEATHER`). `mascara-agua-*.webp` son las máscaras de agua del panorama. Si cambia un mapa, una extensión o una máscara, vuelve a ejecutar el script. |
| `assets/mapa/ambiente/` | Nubes de 257–320 × 92–146; ave 512 × 128; máscaras 756 × 1344 | Nubes y ave con fondo transparente. `ave-vuelo.webp` son 4 fotogramas de 128 × 128 en fila, con el ave mirando hacia +X (`MapAmbientLayer`). `mascara-agua-valle.webp` y `mascara-agua-oasis.webp` son sin pérdida y alineadas píxel a píxel con su mapa: R, ríos y lagunas; G, cascadas y espuma; el resto, negro (`MapWaterLayer.WATER_MASKS`). |
| `assets/trivias/tarjetas/` | 512 × 512 | Objetos con transparencia. |
| `assets/trivias/escenas/` | 1152 × 864 | Objetivos de la linterna en `target_areas` de cada `.tres`; si cambia el dibujo, hay que recalibrarlos. |
| `assets/trivias/diferencias/` | 1152 × 864 | Tres tripletas con una base común. Las variantes cambian solo dentro de sus zonas; importación sin pérdida. |
| `assets/trivias/arma/` | Bases 1152 × 864; piezas 512 × 512 | Los recortes (`AtlasTexture`) y las posiciones dependen de esta medida y de los límites visibles. |
| `assets/arca/` | La original de cada archivo | Silueta y anclas de montaje y linterna. |
| `assets/trivias/objetos/canasta.png` | 720 × 540 | Compartida por dos formatos: `BasketTokens.ART_ASPECT` y `CatchExerciseView.MOUTH`. |
| `assets/trivias/metas/` | 256 × 256 (metas) | Estados apagado y activado. El árbol se arma por piezas en `PathGoal`. |
| `assets/theme/icons/clue_*.svg` | 80 × 80 | Símbolos de los cinco sellos. |
| `assets/ui/dynamics/` | Estrellas 96 × 96; reloj 96 × 136 | La arena y los segundos se dibujan por código. |
| `assets/ui/buttons/`, `cards/` | viewBox 280 × 64 y 280 × 72 | Márgenes de nueve partes, sin texto. |
| `assets/ui/icons/audio_message.svg` | 128 × 128 (viewBox 64 × 64) | Altavoz crema para «Escuchar mensaje», adaptado en SVG de la propuesta original de ImageGen del 28-12-2026 (ChatGPT/OpenAI, para EBV 2026). Sin recursos de terceros. Original de referencia conservado en la biblioteca de Allan. |
| `assets/ui/markers/` | 246 × 300 | Número dinámico, gancho o candado. |
| `assets/ui/rewards/` | 512 × 512 | Transparencia. |
| `assets/branding/logo-portada.webp` | — | Adaptado de la marca EBV 26 V2 aportada por Allan. |

## Huellas de los PNG originales

Los originales de generación se conservaron en la sesión de producción, no en el repositorio.

| Uso | Archivo | SHA-256 |
|---|---|---|
| Mapa Campamento Base | `exec-5bde5d2a-da76-4c7d-bed2-d7de5607987c.png` | `f206f91d13852d0cf0b6e36d61db613c0528eeaea05c278c2de47b3a40caf483` |
| Mapa Valle de las Aguas | `exec-5d95546e-9e14-4ceb-a4ff-3a1d55e34b0e.png` | `22d0052a92db025a7aff7c9f31a80989fe40c6130d9a6957d9f36faddfa5e73d` |
| Mapa Cumbre de Piedra | `exec-da390bbb-208b-4618-98cf-520f7a52c5d5.png` | `67048437216a20f458e3c2cfd7e46b58da40d1f9fdff3fc3b973f1ca002d0540` |
| Mapa Santuario | `exec-d915e7f8-5718-4285-9544-9e0d13579640.png` | `c49334065c9d9375b034c1d02a42961938044d720b0a5c55b9afed27e2858ac5` |
| Mapa general | `exec-a3723df0-e759-46fc-8905-90d0e66cc94a.png` | `5caf87324506c91ab0f5750950d03a78dccaa45d5993d0088fc16837f46175fa` |
| Mapa Oasis Escondido | `exec-f395a0ba-fa8a-439d-9a3a-3e242fed8249.png` | `fa06a5c854f64631f2f8a808e86cc58c19f9cc417e345f74c38ab037cb6f6a91` |
| 6 recompensas | `exec-2fd7395c-7e50-4cc9-9911-14526f666d59.png` | `dfcd4fdc9ffe3b1b82bfde628d57cd3b704355d27be49ad467202de25e52df79` |
| Tarjetas: 6 de aventura | `exec-896cada2-9514-4399-9bf4-fb8945545fe4.png` | `6e688f01e05d19d12f5ec674c3b89ecea54dda0b61938e2d34993cfa79dbebee` |
| Tarjetas: 5 del Santuario | `exec-f9850bc5-b786-4e49-84ba-94ce14a956e2.png` | `f25dedf623287ce244749261b0896277362dcc08170c335e0448f0f002f6999d` |
| Tarjetas: 6 de naturaleza | `exec-8d396d80-6183-4487-baf5-d18bb35110f2.png` | `b2040e50a99f0371cb2aa13fd18b066684d64b97049ec48a2765f3fcdf25d796` |
| Tarjeta: panes | `exec-8fb64363-6245-41c1-86fe-c702044b2250.png` | `fc344d998349fd1db42faa4a945c0f3578d21a736b5aadd732eec8e5bd3368e9` |
| Canasta | `exec-8a8fd662-7852-49b7-890d-c19dd5677e96.png` | `2ea79e5fed0848d820cec39e2bef04e87fd6c263e5193c81efa8a9f030f2a4bf` |
| Retratos A (4) | `exec-c27084a6-c5b0-4dce-b228-9e5cd542335f.png` | `2171e6dbc6d3f1caac1b7d73ded10df7c408dea87beba22b9ca4b178f85eff07` |
| Retratos B (3) | `exec-4c179170-70fb-4ff1-9a47-28c451392e57.png` | `099098d4e200315f8208c39a5cf3fe47618a0ca723b0dc6097c6554077713db0` |
| Lugares A (6) | `exec-b3bebdcf-a4b0-4f7f-91c1-a1d8e389e998.png` | `7ba24190e44bc9b50f5ea9f4a620945091b6149e41766dd1fa1d5ad1d367c7c4` |
| Lugares B (5) | `exec-e95142ab-85a7-4880-868c-900d0e121182.png` | `013390d2c620617cf642a044297cd4520e11c67e994e9a88a8718da71e5fbc74` |
| Escenas de rompecabezas (4) | `exec-24d8e07c-f7ac-48b6-ab7a-2138942b5f64.png` | `505a64c6cfb489c90eba2f5822c9aad577d8cc7f3d68baadb1cabfbbfee746e0` |
| Escenas de búsqueda (4) | `exec-852a906f-65fa-4daa-8c37-fd9e40b363f2.png` | `d689e0099eb8ab82cc68da221750a87888734282c6bf0c8c870eac8a7fd96608` |
