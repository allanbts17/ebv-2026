# EBV 2026 · Identidad visual (propuesta aprobada provisionalmente)

Referencia interactiva: https://ebv-2026-muestra-visual.celestialsloth32.chatgpt.site/

- `buttons/`: fondos SVG, sin texto incorporado. Gold (principal), blue (información/continuar), green (acierto), coral (error/acción), neutral (secundario o deshabilitado, según contexto).
- `cards/`: normal, selected, correct, wrong, help. SVG separados de texto e iconos.
- `markers/`: medallones de punto disponible, completado y bloqueado; incluye el SVG fuente del medallón.
- `rewards/`: seis objetos PNG transparentes de apariencia vectorial, 512 × 512, regenerados en etapa 3A; alternativas SVG históricas para estrella y cofre. No confundir PNG con recursos vectoriales.
- `icons/`: controles y estados de interfaz, SVG.
- `fonts/`: Lilita One, Baloo 2 (400, 600, 700), Luckiest Guy; `licenses/` contiene licencias y procedencia.
- `palette.json`: tonos y colores de texto para reproducir el prototipo.

En Godot, usar rutas `res://assets/ui/...`, mantener los textos como Label/Button y no rasterizarlos. Blanco sobre botones azul, verde y coral oscuros; chocolate sobre dorado y crema. Los estados de tarjeta tienen su propio color oscuro de texto. Conservar etiquetas o iconos para que el color no sea la única señal. Los SVG de fondo deben escalarse conservando esquinas (por ejemplo, StyleBoxTexture con márgenes ajustados). Revisar contraste, tamaños táctiles y estados en dispositivos reales. El texto, las interacciones y el tema de Godot aún no se han integrado.

Gráficos aportados por el proyecto: `assets/mapa/`, `assets/arca/` y `assets/branding/` (logo con los dos niños exploradores). No se les asigna licencia de terceros. Los gráficos de prueba de `assets/lab/` y el tema existente permanecen intactos.
