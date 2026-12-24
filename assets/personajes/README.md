# Expresiones de Emma y Lucca

Deja aquí un dibujo por expresión, con el nombre exacto de la tabla y extensión `.webp` o `.png`, con fondo transparente. El juego los encuentra solo por el nombre. Mientras falte uno, se usa la figura animada de la portada.

- **Cuerpo entero (recomendado):** mismo lienzo y encuadre que `assets/branding/exploradora-nina-base.webp` (Emma) y `explorador-nino-base.webp` (Lucca), de unos 720 px de alto o el doble, para que no cambien de tamaño al cambiar de expresión. En pantalla se ven de la cabeza a la cadera.
- **Busto:** también sirve; se muestra entero, apoyado en la ventana. Conviene que todas las de un personaje sean del mismo tipo.
- Un dibujo de expresión no parpadea ni respira; la figura base sí.

| Archivo (sin extensión) | Líneas que lo usan |
|---|---|
| `emma/alegre` | intro_juego 1, n1_fin 2, n3_inicio 2, n4_inicio 1, n5_inicio 2, final_juego 3 |
| `emma/asombro` | n2_inicio 1, n3_fin 2 |
| `emma/carino` | n2_fin 1, n4_fin 1, final_juego 1 |
| `emma/celebrando` | n5_fin 1 |
| `emma/curiosidad` | intro_juego 3 |
| `emma/risa` | n1_inicio 2 |
| `lucca/alegre` | intro_juego 2, n2_fin 2, final_juego 4 |
| `lucca/asombro` | n5_inicio 1 |
| `lucca/cansancio` | n3_inicio 1 |
| `lucca/carino` | n4_inicio 2, final_juego 2 |
| `lucca/celebrando` | n1_fin 1, n3_fin 1, n4_fin 2, n5_fin 2 |
| `lucca/risa` | n1_inicio 1, n2_inicio 2 |

La expresión de cada línea se cambia en `data/dialogos/<escena>.tres`, campo `expression`.
