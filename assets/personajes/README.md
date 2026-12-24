# Expresiones de Sofía y Mateo

Deja aquí un dibujo por expresión, con el nombre exacto de la tabla y extensión `.webp` o `.png`, con fondo transparente. El juego los encuentra solo por el nombre. Mientras falte uno, se usa su figura base vectorial animada de diálogo. Estas bases adaptadas fueron aprobadas por Allan el 24-12-2026; los originales de portada no cambian.

- **Cuerpo entero (recomendado):** mismo lienzo y encuadre que `assets/personajes/sofia/base.webp` (Sofía, 316 × 720) y `assets/personajes/mateo/base.webp` (Mateo, 356 × 720), de unos 720 px de alto o el doble, para que no cambien de tamaño al cambiar de expresión. En pantalla se ven de la cabeza a la cadera.
- **Busto:** también sirve; se muestra entero, apoyado en la ventana. Conviene que todas las de un personaje sean del mismo tipo.
- Un dibujo de expresión no parpadea ni respira; las bases de diálogo respiran y gesticulan con el rig. El parpadeo está pendiente de nuevos parches alineados con el arte vectorial; no reutilizar los de branding. Consultar `DESIGN.md`.

| Archivo (sin extensión) | Líneas que lo usan |
|---|---|
| `sofia/alegre` | intro_juego 1, n1_fin 2, n3_inicio 2, n4_inicio 1, n5_inicio 2, final_juego 3 |
| `sofia/asombro` | n2_inicio 1, n3_fin 2 |
| `sofia/carino` | n2_fin 1, n4_fin 1, final_juego 1 |
| `sofia/celebrando` | n5_fin 1 |
| `sofia/curiosidad` | intro_juego 3 |
| `sofia/risa` | n1_inicio 2 |
| `mateo/alegre` | intro_juego 2, n2_fin 2, final_juego 4 |
| `mateo/asombro` | n5_inicio 1 |
| `mateo/cansancio` | n3_inicio 1 |
| `mateo/carino` | n4_inicio 2, final_juego 2 |
| `mateo/celebrando` | n1_fin 1, n3_fin 1, n4_fin 2, n5_fin 2 |
| `mateo/risa` | n1_inicio 1, n2_inicio 2 |

La expresión de cada línea se cambia en `data/dialogos/<escena>.tres`, campo `expression`.
