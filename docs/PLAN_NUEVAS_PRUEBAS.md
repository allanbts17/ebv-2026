# Plan de Nuevas Pruebas Divertidas · El Cofre de los Tesoros

> Documento de trabajo para diseñar, priorizar e implementar nuevas mecánicas jugables que reemplacen o complementen los formatos más estáticos del juego actual.

> **Cambios posteriores (2026-12-24).** Este plan conserva el diseño original. Hoy la «Linterna o Lupa mágica» se llama «Busca en la oscuridad», la excavación usa un solo terreno de arena en vez de montículos y el Inspector con sello termina solo. Las reglas vigentes están en el GDD.

## Principios comunes para todas las pruebas

- **Misma arquitectura:** cada prueba nueva es un recurso `*ExerciseData` en `scripts/trivia/`, una vista que hereda de `TriviaExerciseView` en `scenes/trivia/` y una línea en `TriviaExerciseData.VIEW_SCENES`. Así conserva intactos `TriviaRound`, el mapa, los Sellos de Valor, los diálogos y el guardado.
- **Castigo justo y divertido (sin *Game Over* definitivo):** en las pruebas de acción, equivocarse tiene consecuencia real (por ejemplo, restar 1 acierto al contador, mínimo 0) para dar emoción y evitar que el niño toque o atrape todo al azar, pero siempre puede recuperarse sin reiniciar la pantalla ni quedar bloqueado.
- **Táctil primero (540×960 vertical y 1280×720 ancho):** controles con un solo dedo, zonas táctiles grandes (≥ 96 px) y sin requerir precisión milimétrica.
- **Soporte de pistas para pequeños:** en lugar de duplicar todo el contenido en dos dificultades, cada prueba puede ofrecer apoyos visuales o de ritmo en modo con pistas (destellos, velocidad menor o guía inicial) y ocultarlos en modo sin pistas.
- **Pruebas en el laboratorio primero:** cada formato se valida con ejemplos `lab_*.tres` en `scenes/lab/trivia_lab.tscn` antes de llevarlo a las zonas reales.

---

## Catálogo detallado de las 9 pruebas

### 1. Lluvia de objetos / Atrapa en la canasta
*Tipo: Acción suave · Esfuerzo: Bajo–Medio · Prioridad: Alta*

- **Cómo se juega:**
  - En la parte inferior del área de juego hay una **canasta** (o mochila/cofre) que se mueve solo en horizontal (`X`).
  - El niño arrastra el dedo por la pantalla (o toca hacia izquierda/derecha) y la canasta sigue la posición horizontal del dedo de forma suave. **Detalle clave:** el niño puede deslizar el dedo un poco debajo o a los lados para no tapar la canasta.
  - Desde la parte superior caen objetos o fichas con palabras/dibujos a velocidad tranquila (mezclando objetivos correctos y distractores).
  - Un contador arriba indica la meta (ej. «Atrapados: 3 de 5»).
- **Acierto, error y ritmo:**
  - Atrapar un objeto correcto suma +1 con efecto de rebote/brillo y sonido alegre.
  - Atrapar un distractor **resta 1 acierto** al contador (mínimo 0), hace rebotar la canasta en coral con aviso breve («¡Ese no! -1») y cuenta como error para habilitar «Ver ayuda». Así hay tensión real y el niño debe esquivar lo incorrecto.
  - Si un objeto correcto cae al suelo sin atraparse, simplemente vuelve a aparecer otro más adelante.
- **Ayuda / Modo con pistas:** Los objetos correctos bajan con un aura dorada suave y caen un poco más lento.
- **Datos del recurso (`.tres`):** `good_items` (textos o texturas), `bad_items`, `target_count` (ej. 5), `fall_speed`, `basket_texture` (opcional).
- **Implementación en Godot:** Un `Control` contenedor con `clip_contents = true`. Los objetos son `Control` ligeros que bajan en `_process(delta)` y se comprueba solapamiento simple con `Rect2.intersects()` (sin necesidad de física pesada ni `RigidBody2D`, ideal para Web/PWA).

---

### 2. Inspector con sello / Desliza Sí o No
*Tipo: Clasificación rápida · Esfuerzo: Bajo · Prioridad: Alta*

- **Cómo se juega:**
  - Aparece una **pila de 5 o 6 tarjetas** en el centro (una visible a la vez, grande y fácil de leer).
  - Debajo hay dos botones grandes tipo sello (o zonas izquierda/derecha para deslizar la tarjeta): por ejemplo, **«Dentro del Arca» / «Fuera del Arca»**, **«Sí / No»** o **«Agrada / No agrada»**.
  - El niño desliza la tarjeta hacia un lado o toca el sello correspondiente.
- **Acierto y error:**
  - Si acierta, se estampa un sello visual sobre la tarjeta, sale volando hacia ese lado con un `Tween` y aparece la siguiente.
  - Si falla, la tarjeta rebota al centro con marca roja/coral y pista breve para intentarlo de nuevo.
  - Termina al clasificar toda la pila.
- **Ayuda / Modo con pistas:** Resalta en dorado el sello correcto para la tarjeta actual.
- **Datos del recurso (`.tres`):** `left_label`, `right_label`, `cards` (texto e imagen opcional) y `card_sides` (izquierda o derecha).
- **Reutilización:** Aprovecha las 36 tarjetas ya ilustradas en `assets/trivias/tarjetas/` y reemplaza muy bien varios retos de *Elige todas las que encajan* y *Escoge*.

---

### 3. Linterna o Lupa mágica
*Tipo: Exploración táctil · Esfuerzo: Bajo · Prioridad: Alta*

- **Cómo se juega:**
  - Se muestra una ilustración (ej. el interior del Santuario o un campamento) cubierta por una capa oscura o penumbra.
  - Al tocar y arrastrar el dedo, se mueve un **círculo de luz** (la lámpara o lupa de Sofía) que revela lo que hay debajo.
  - Cuando el niño ilumina uno de los objetos escondidos de la consigna, lo toca para marcarlo (o lo mantiene iluminado 0,6 s para descubrirlo automáticamente).
- **Acierto y error:**
  - Igual que *Encuentra en la escena*: contador de hallazgos («Encontrados: 1 de 3»). Al encontrar el último, se ilumina toda la escena completa como recompensa visual.
  - Tocar fuera de los objetivos cuenta como error y muestra la pista.
- **Ayuda / Modo con pistas:** Aparece un pequeño destello o brillo tenue a través de la oscuridad sobre el próximo objetivo.
- **Datos del recurso (`.tres`):** Extiende `SceneSearchExerciseData` añadiendo solo `light_radius` y `darkness_opacity`.
- **Implementación en Godot:** Reutiliza `SceneSearchExerciseView` y las 8 escenas 4:3 de `assets/trivias/escenas/` sin dibujar arte nuevo; solo añade un `ColorRect` encima con un `ShaderMaterial` de 15 líneas que recorta un círculo suave alrededor del puntero.

---

### 4. Raspa y descubre / Excavación de arena
*Tipo: Descubrimiento + elección · Esfuerzo: Medio · Prioridad: Media*

- **Cómo se juega (para que SÍ sea un juego y no solo limpiar una imagen):**
  Tiene dos variantes posibles (con la misma base técnica):
  - **Variante A — Excavación de 3 montículos (recomendada):** La consigna pide encontrar algo específico (ej. «Desentierra el objeto que Dios mandó guardar dentro del Arca»). En pantalla hay 3 montículos de arena cubriendo 3 objetos distintos. El niño pasa el dedo para raspar y limpiar la arena de los montículos, descubre qué hay debajo de cada uno y **toca el correcto** para responder.
  - **Variante B — Reliquia oculta:** Un solo dibujo o tabla está enterrado bajo arena; al limpiar al menos ~75 % de la arena se revela la imagen y aparecen 2–3 tarjetas debajo para identificar qué es o qué enseña.
- **Acierto y error:**
  - Limpiar la arena nunca es un error (da placer táctil con partículas de polvo).
  - La evaluación ocurre al elegir el objeto desenterrado o la respuesta final.
- **Ayuda / Modo con pistas:** Un brillo suave señala qué montículo conviene raspar o elegir.
- **Implementación en Godot:** En lugar de máscaras pesadas, cada montículo usa una rejilla pequeña (ej. 6×6) de parches de arena superpuestos; al pasar el dedo por encima se desvanecen con escala + transparencia (`Tween`) y pequeñas partículas. Muy rápido y 100 % compatible con Web y celulares modestos.

---

### 5. Memorama conceptual
*Tipo: Memoria visual y asociación · Esfuerzo: Bajo · Prioridad: Alta*

- **Cómo se juega:**
  - Cuadrícula de **6 cartas (3×2)** o **8 cartas (4×2)** boca abajo.
  - El niño toca dos cartas para voltearlas (animación de giro con `scale.x`).
  - Las parejas pueden ser **idénticas** (imagen ↔ imagen) o **conceptuales** (ej. *Moisés ↔ Tablas*, *Aarón ↔ Vara*, o *Símbolo ↔ Valor*).
- **Acierto y error:**
  - Si hacen pareja, quedan boca arriba con borde verde y brillo.
  - Si no coinciden, se muestran 0,9 s para memorizarlas y se voltean de nuevo.
  - Termina al descubrir todas las parejas.
- **Ayuda / Modo con pistas:** Al iniciar la ronda se voltean todas 2 segundos para dar un vistazo rápido, o «Ver ayuda» ilumina brevemente las dos cartas de una pareja pendiente.
- **Datos del recurso (`.tres`):** Lista de pares `(item_a, item_b)` con texto y/o textura opcional. Reutiliza `assets/trivias/tarjetas/`.

---

### 6. Candado antiguo / Ruedas de combinación
*Tipo: Lógica y mecanismo táctil · Esfuerzo: Bajo · Prioridad: Media*

- **Cómo se juega:**
  - Se muestra un mecanismo antiguo de piedra/madera con **3 o 4 tambores giratorios** (cada tambor tiene 3 o 4 símbolos, palabras o números).
  - El niño toca las flechas ▲/▼ o desliza cada rueda arriba/abajo para alinear la combinación correcta (ej. el orden del recorrido del Santuario, una cita bíblica corta o 3 palabras clave).
  - Al pulsar «Listo» (o el botón del cerrojo), comprueba la combinación.
- **Acierto y error:**
  - Si falla, las ruedas correctas se iluminan en verde y quedan fijas; las incorrectas vibran con marca coral.
  - Al acertar, el candado se abre con animación y sonido metálico/madera.
- **Ayuda / Modo con pistas:** Gira o señala la siguiente rueda que falta alinear.
- **Datos del recurso (`.tres`):** `wheels` (lista de opciones por rueda) y `solution_indices` (índice correcto de cada rueda).

---

### 7. Conecta el camino / Flujo de agua
*Tipo: Puzzle espacial · Esfuerzo: Medio · Prioridad: Media*

- **Cómo se juega:**
  - Una cuadrícula compacta de **4×4 losetas** con un punto de **Inicio** (ej. manantial o entrada) y una **Meta** (ej. oasis o el Arca).
  - Cada loseta tiene un tramo de camino o canal (recto, curva o cruce en T).
  - El niño toca una loseta para **rotarla 90°** con animación suave hasta formar un camino continuo desde el inicio hasta la meta.
- **Acierto y error:**
  - El camino conectado desde el inicio se ilumina en tiempo real (agua azul o luz dorada), dando retroalimentación visual inmediata sin necesidad de texto.
  - Al llegar el flujo a la meta, la prueba se completa automáticamente con celebración.
- **Ayuda / Modo con pistas:** Destaca y gira/señala una loseta del camino solución que aún está mal orientada.
- **Aplicación espiritual en las zonas:**
  - **Zona 2 (El Valle de las Aguas — Perdón):** el rencor o las piedras bloquean el cauce; girar los canales abre el paso para que el «agua limpia» del perdón llegue del manantial al corazón/valle.
  - **Zona 4 (El Oasis Escondido — Servicio):** llevar agua fresca desde el pozo hasta un árbol seco o una comunidad del oasis para que florezca (como la Vara de Aarón).
  - **Zona 1 o 5 (El Santuario — Reverencia / Confianza):** conectar el camino o la luz desde el Atrio hasta el Lugar Santísimo pasando por los pasos correctos.
- **Datos del recurso (`.tres`):** `grid_size` (4×4), tipos de loseta, rotaciones iniciales y casillas fijas de inicio/meta. Fácil de validar con búsqueda en anchura (BFS) en pruebas automáticas.

---

### 8. Revienta burbujas / Toca lo que sube
*Tipo: Reflejos y reconocimiento · Esfuerzo: Bajo–Medio · Prioridad: Media*

- **Cómo se juega:**
  - Desde abajo suben burbujas, chispas o globos flotando despacio con palabras cortas o iconos dentro.
  - El niño toca solo las que cumplen la consigna (ej. «Toca las palabras que muestran confianza» o «Revienta las buenas actitudes») hasta llegar a la meta (ej. 4 o 5 aciertos).
- **Acierto y error:**
  - Tocar una burbuja correcta la revienta con efecto *pop* y suma al contador.
  - Tocar una incorrecta la hace rebotar en coral, **resta 1 acierto** al contador (mínimo 0) con aviso «¡Esa no! -1» y cuenta como error para habilitar «Ver ayuda». Así se evita tocar todo al azar.
  - Si una correcta sale por arriba sin tocarla, vuelve a aparecer más adelante.
- **Ayuda / Modo con pistas:** Las burbujas correctas suben más lento y con borde dorado brillante.
- **Datos del recurso (`.tres`):** `good_items`, `bad_items`, `target_count`, `float_speed`.

---

### 9. Rompecabezas de imagen *(Imagen dividida en piezas)*
*Tipo: Construcción visual · Esfuerzo: Bajo–Medio · Prioridad: Alta*

- **Cómo se juega:**
  - Una ilustración completa (por ejemplo, el Arca, las Tablas de la Ley o una escena de la zona) se divide automáticamente en una cuadrícula de **2×2 (4 piezas)**, **3×2 (6 piezas)** o **3×3 (9 piezas)**.
  - Arriba se muestra el marco del tablero y abajo la bandeja con las piezas mezcladas.
  - El niño arma la imagen tocando una pieza y luego la casilla donde va (o arrastrándola con encaje magnético). Si coloca una pieza en un espacio ocupado, se intercambian.
- **Acierto y error:**
  - Cualquier pieza se puede colocar en cualquier casilla, sin aviso de error, y cambiarla de lugar.
  - Con el tablero lleno se pulsa «Listo». Si está bien, desaparecen las líneas de división, la ilustración brilla y aparece la explicación educativa. Si no, las piezas correctas quedan fijas, las equivocadas se marcan y se siguen moviendo; cada comprobación fallida cuenta para «Ver ayuda». *(Ajuste de Allan tras probarlo.)*
- **Adaptación por dificultad (sin marca de agua de pista):**
  - El tablero siempre es liso, sin imagen fantasma de fondo. En modo fácil simplemente se divide en **menos piezas más grandes** (ej. 2×2 = 4 piezas o 3×2 = 6 piezas), y en modo difícil en **más piezas más pequeñas** (ej. 3×3 = 9 piezas).
  - Si el niño falla dos veces, «Ver ayuda» sigue pudiendo señalar la siguiente pieza y su casilla.
- **Datos del recurso (`.tres`):** `puzzle_image` (`Texture2D`), `columns` (2–3), `rows` (2–3).
- **Implementación en Godot:** Cero arte extra — el código recorta automáticamente cualquier imagen existente (`assets/trivias/escenas/` o `assets/arca/`) usando `AtlasTexture` según `columns × rows`, sin necesidad de cortar archivos a mano.

---

### Bonus opcionales (puro arcade de descanso)
Para evaluar más adelante si se quiere un respiro de pura destreza en alguna zona:
- **Apilador de piedras (*Stack* mini):** Un bloque oscila horizontalmente arriba; tocar en el momento justo para apilar 6 piedras y formar un altar/torre.
- **Pesca con gancho (*Gold Miner* mini):** Un gancho oscila como péndulo; tocar para lanzarlo y recoger 3 objetos enterrados evitando piedras pesadas.

---

## Orden sugerido de implementación (en el laboratorio)

Para ver resultados divertidos rápido y validar en el celular antes de hacer cambios masivos:

1. **Fase A — Alto impacto y bajo esfuerzo (reutilizan arte actual):**
   - **Inspector con sello / Swipe**
   - **Linterna / Lupa mágica**
   - **Memorama conceptual**
   - **Rompecabezas de imagen**
2. **Fase B — Acción y sensación de juguete:**
   - **Lluvia de objetos (Atrapa en la canasta)**
   - **Candado de ruedas**
3. **Fase C — Puzzles y tacto especial:**
   - **Raspa y descubre (Excavación de 3 montículos)**
   - **Conecta el camino / Flujo de agua**
   - **Revienta burbujas**

---

## Decisiones pendientes antes de empezar a programar
- [x] ~~Elegir las 2 o 3 primeras pruebas~~: las 9 están en el laboratorio desde el 2026-12-24, sección «Pruebas nuevas». Falta probarlas y pulirlas; de la excavación solo está la variante A.
- [x] ~~Confirmar si la **dificultad** pasa a ser «Con pistas / Sin pistas»~~: sí, como modos Fácil y Normal sobre un banco de 75 retos, integrado en las zonas el 2026-12-24.
