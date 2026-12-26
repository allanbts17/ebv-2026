# EBV 2026 · Recursos de interfaz

Las reglas de color, contraste, tipografía y componentes están en [`DESIGN.md`](../../DESIGN.md), secciones 3 a 5; la procedencia y las medidas, en [`recursos-visuales.md`](../../docs/design/recursos-visuales.md).

- `buttons/`: fondos SVG sin texto (gold, blue, green, coral, neutral).
- `cards/`: normal, selected, correct, wrong y help, separados de texto e iconos.
- `markers/`: medallones de desafío disponible, completado y bloqueado; incluye el SVG fuente.
- `dynamics/`: estrellas y marco del reloj de arena.
- `rewards/`: seis objetos PNG transparentes de 512 × 512; alternativas SVG históricas para estrella y cofre.
- `icons/`: controles y estados, SVG.
- `fonts/` y `licenses/`: fuentes locales, licencias y procedencia.
- `palette.json`: tonos y colores de texto.

En Godot, usa rutas `res://assets/ui/...` y mantén los textos como `Label` o `Button`. Los fondos SVG se escalan conservando las esquinas (`StyleBoxTexture` con márgenes).

`assets/mapa/`, `assets/arca/` y `assets/branding/` son gráficos aportados por el proyecto, sin licencia de terceros. Los de `assets/lab/` son de prueba y se conservan.
