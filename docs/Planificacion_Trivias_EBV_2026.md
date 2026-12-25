# EBV 2026 · El Cofre de los Tesoros — Planificación Unificada de Contenido

> **Documento maestro de contenido (actualizado con los 9 formatos nuevos y dificultad unificada).**
> - **Fuente bíblica y pedagógica:** `.sources/Manual_de_Maestro_El_Cofre_de_los_Tesoros_EBV.docx` (División Interamericana, 5 días = 5 niveles).
> - **Estructura unificada:** 5 niveles × 5 zonas desafío × 3 retos = **75 retos únicos** (ya no se duplican retos por dificultad).
> - **Variedad de juego:** **45 de los 75 retos (60 %)** usan los **9 formatos nuevos** (todos aparecen 1 vez en cada uno de los 5 niveles) y **30 retos (40 %)** conservan los mejores formatos clásicos con arte o reflexión.
> - **Desenlace:** Al completar cada nivel se obtiene un **Sello de Valor**. Los 5 sellos desbloquean la **Carta Sellada** con el mensaje final de Jesús.

---

## 1. Reglas comunes y sistema de dificultad simplificado

### Un solo banco de contenido (75 retos)
Todos los jugadores recorren los **mismos 75 retos** con las mismas preguntas, respuestas y explicaciones. El selector de dificultad no cambia los retos, sino **el nivel de apoyo y algunos parámetros del mismo formato**:

| Aspecto | Modo Fácil (con pistas · 5–9 años) | Modo Normal (sin pistas · 10–14 años) |
|---|---|---|
| **Pista escrita (`hint`)** | Se muestra al fallar | Se omite (solo mensaje breve de ánimo) |
| **Lectura en voz alta** | Automática al abrir el reto | Bajo demanda con el botón de audio |
| **Rompecabezas** | Piezas más grandes (**2×2** = 4 piezas, sin marca de agua) | Piezas más pequeñas (**3×3** = 9 piezas, sin marca de agua) |
| **Encuentra las diferencias** | **3 diferencias** (`*_facil_3.png`) | **5 diferencias** (`*_dificil_5.png`) |
| **Carta Sellada** | Muestra el símbolo tenue del sello en cada espacio | Muestra `?` sin símbolo guía |
| **Ayuda tras 2 errores** | Disponible en ambos modos («Ver ayuda») | Disponible en ambos modos («Ver ayuda») |

### Citas bíblicas
- Todo versículo entre comillas usa el texto exacto de la **Reina-Valera 1960**. Las paráfrasis van sin comillas, con su referencia.

### Reglas comunes de ronda
- **Acierto:** Muestra la `explanation` y habilita «Continuar».
- **Error:** Permite corregir sin *Game Over* definitivo. En **Atrapa en la canasta** y **Revienta burbujas**, equivocarse **resta 1 acierto** al contador (mínimo 0) para dar emoción y evitar toques al azar.
- **Tiempo:** Cada zona desafío tiene un reloj que suma el tiempo de sus retos. Si se agota, se repite la zona desafío con más tiempo. Ver «Tiempo y puntuación» en el GDD.

---

## 2. Catálogo de formatos usados (9 nuevos + 8 clásicos seleccionados)

### Formatos nuevos (todos presentes en los 5 niveles)
| Formato | Recurso Godot | Mecánica resumida |
|---|---|---|
| **Atrapa en la canasta** | `CatchExerciseData` | Mueve la canasta abajo para atrapar `good_items` y esquivar `bad_items` (`target_count` 4–5; error resta 1). |
| **Revienta burbujas** | `BubbleExerciseData` | Toca solo las burbujas que cumplen la consigna al subir (`target_count` 4–5; error resta 1). |
| **Inspector con sello** | `StampSortExerciseData` | Clasifica una pila de 5–6 tarjetas una a una estampando izquierda/derecha. |
| **Linterna mágica** | `LanternSearchExerciseData` | Escena a oscuras; mueve la lámpara con el dedo para iluminar y tocar los objetivos. |
| **Excavación de arena** | `ExcavationExerciseData` | Aparta la arena de 3 montículos con el dedo para revelar los objetos y tocar el correcto. |
| **Memorama** | `MemoryExerciseData` | Voltea 6 u 8 cartas (3 o 4 parejas) para unir conceptos o ilustraciones relacionadas. |
| **Candado antiguo** | `CombinationLockExerciseData` | Gira 3 ruedas de piedra/madera hasta alinear la combinación que abre el mecanismo. |
| **Flujo de agua** | `WaterPathExerciseData` | Gira losetas de canales (4×4) para llevar el agua desde el inicio arriba hasta la meta abajo. |
| **Rompecabezas** | `JigsawExerciseData` | Arma una ilustración recortada en código (2×2 en Fácil, 3×3 en Normal; sin marca de agua). |

### Formatos clásicos conservados
- **Arma la escena** (`SceneBuildExerciseData`): reto final (`P5-E3`) de los 5 niveles.
- **¿Qué harías tú?** (`WhatWouldYouDoExerciseData`): 1 dilema cotidiano por nivel.
- **Ordena la historia** (`StoryOrderExerciseData`): 1 secuencia bíblica por nivel (3–4 viñetas).
- **¿Quién o qué es?** (`WhoIsExerciseData`): 1 identificación con retrato/imagen por nivel.
- **Encuentra las diferencias** (`SpotDifferenceExerciseData`): en Niveles 1, 2 y 4 (usando las 3 tripletas `1152×864` ya existentes).
- **Cuenta y reparte** (`CountShareExerciseData`): en Nivel 3 (Tablas 4 y 6) y Nivel 5 (Maná 3 y 6).
- **Completa la frase** (`FillBlankExerciseData`) y **Ordena la palabra** (`WordOrderExerciseData`): usados con moderación para versículos y palabras clave.

---

## 3. Las cinco zonas y correspondencia con el Manual EBV 2026

| Nivel / Día | Zona del mapa | Elemento del Arca | Sello de Valor | Texto base | Símbolo |
|---|---|---|---|---|---|
| **1 · Día 1** | El Campamento Base | Los Querubines | **Reverencia** | Éxodo 25:18–22 | Dos alas |
| **2 · Día 2** | El Valle de las Aguas | El Propiciatorio | **Perdón** | Éxodo 25:21–22; Heb. 4:16 | Tapa dorada |
| **3 · Día 3** | La Cumbre de Piedra | Las Tablas de la Ley | **Amor y Respeto** | Éxodo 20:1–17; Juan 14:15 | Dos tablas |
| **4 · Día 4** | El Oasis Escondido | La Vara de Aarón | **Servicio** | Números 17:1–10 | Rama florida |
| **5 · Día 5** | El Santuario | El Maná | **Confianza** | Éxodo 16:4–32; Juan 6:35 | Canasta |

---

## Nivel 1 · El Campamento Base (Día 1)
*Tema: Los Querubines | Valor: Reverencia | Texto base: Éxodo 25:18–22 | Sello 1: Reverencia (Dos alas)*

### Zona Desafío 1 · El Santuario de Dios

#### `N1-P1-E1` · ¿Quién o qué es?
- `prompt`: Es la tienda sagrada que Dios pidió construir como imagen del cielo para habitar en medio de su pueblo. ¿Qué es?
- `solution`: Opciones (3 con imagen en `tarjetas/`): El Santuario (`lugar_santuario.png`) **[CORRECTA]** | Una casa común (`lugar_casa_comun.png`) | El Lugar Santísimo (`lugar_lugar_santisimo.png`).
- `hint`: Era todo el tabernáculo completo donde el pueblo se acercaba a adorar a Dios.
- `explanation`: ¡Muy bien! El Santuario era una imagen del Santuario celestial que mostraba cuánto desea Dios estar cerca de nosotros.

#### `N1-P1-E2` · Candado antiguo
- `prompt`: Alinea las 3 ruedas en orden para abrir el recorrido del Santuario desde afuera hasta adentro.
- `solution`: 3 ruedas:
  - Rueda 1: **[El Atrio]** | El Lugar Santo | El Desierto
  - Rueda 2: El Atrio | **[El Lugar Santo]** | La Entrada
  - Rueda 3: El Altar | El Lavacro | **[El Lugar Santísimo]**
- `hint`: Primero se entra por el patio abierto (Atrio) y al final está el lugar detrás de la gran cortina.
- `explanation`: ¡Candado abierto! Cada parte del Santuario mostraba cómo Dios nos limpia y nos acerca a Su presencia.

#### `N1-P1-E3` · Flujo de agua
- `prompt`: Antes de entrar al Santuario, Aarón debía lavarse con agua limpia. Gira los canales para llevar el agua hasta el lavacro.
- `solution`: Cuadrícula 4×4 (`start_column = 0`, `goal_column = 3`, camino continuo con curvas y rectas, rotaciones iniciales sin resolver).
- `hint`: Sigue el agua azul desde arriba y gira la siguiente loseta hasta conectar con la salida de abajo.
- `explanation`: ¡Agua limpia en el lavacro! Lavarse manos y pies recordaba que nos acercamos a Dios con respeto y pureza.

### Zona Desafío 2 · La preparación de Aarón

#### `N1-P2-E1` · Excavación de arena
- `prompt`: Aparta la arena para descubrir y tocar la prenda blanca que Aarón ponía en su cabeza para recordar pensamientos puros.
- `solution`: 3 montículos con imagen (`tarjetas/`): La mitra (`objeto_mitra.png`) **[CORRECTA]** | La túnica de lino (`objeto_tunica_lino.png`) | El cinturón de lino (`objeto_cinturon_lino.png`).
- `hint`: Es el gorro blanco que cubría la cabeza del Sumo Sacerdote.
- `explanation`: ¡Excelente hallazgo! La mitra recordaba a Aarón que sus pensamientos también pertenecían a Dios.

#### `N1-P2-E2` · Memorama
- `prompt`: Voltea las cartas y une cada prenda sencilla de Aarón con su significado espiritual.
- `solution`: 3 parejas (`first_images` opcionales de `tarjetas/`):
  - Túnica blanca (`objeto_tunica_lino.png`) ↔ Bondad y humildad
  - Cinturón de lino (`objeto_cinturon_lino.png`) ↔ Firmeza y obediencia
  - Mitra blanca (`objeto_mitra.png`) ↔ Pensamientos puros
- `hint`: La túnica blanca refleja humildad, el cinturón firmeza y la mitra pureza mental.
- `explanation`: ¡Gran memoria! Aarón entraba con ropas sencillas porque representaba a Jesús, nuestro verdadero Sumo Sacerdote.

#### `N1-P2-E3` · Ordena la historia
- `prompt`: Ordena cómo se preparaba el Sumo Sacerdote Aarón para entrar al Lugar Santísimo en el Día de la Expiación.
- `solution`: 3 viñetas: 1. Se quita sus ropas de gala con joyas → 2. Se lava manos y pies con agua limpia → 3. Se viste de lino blanco y entra con humildad.
- `hint`: Antes de vestirse de blanco debía quitarse las joyas y lavarse con agua.
- `explanation`: ¡Correcto! Para Dios lo más importante no es mostrar poder, sino tener un corazón humilde.

### Zona Desafío 3 · Los Querubines sobre el Arca

#### `N1-P3-E1` · Linterna mágica
- `prompt`: El Lugar Santísimo está en silencio y penumbra. Mueve la lámpara para alumbrar y tocar los 2 querubines de oro y el Propiciatorio.
- `solution`: 3 objetivos sobre `assets/arca/arca-ilustracion.webp` (`light_radius = 0.18`): Querubín izquierdo, Querubín derecho y Propiciatorio (tapa dorada).
- `hint`: Mueve la luz hacia la parte superior del cofre dorado para ver las alas extendidas.
- `explanation`: ¡Los encontraste! Los querubines miraban hacia la gloria de Dios en el centro, enseñándonos a fijar nuestra mirada en Él.

#### `N1-P3-E2` · Encuentra las diferencias
- `prompt`: Observa con atención y toca las diferencias en la ilustración del ángel que adora a Dios.
- `solution`: `dif_angel_original.png` vs. `dif_angel_facil_3.png` (3 en Fácil: cuello, mangas, anillos de trompeta) / `dif_angel_dificil_5.png` (5 en Normal: suma listón a la espalda y espiral de viento).
- `hint`: Revisa con calma la túnica del ángel, su trompeta y lo que hay detrás de él.
- `explanation`: ¡Buen ojo de explorador! En el cielo los ángeles adoran a Dios diciendo: «¡Santo, Santo, Santo!» (Isaías 6:3).

#### `N1-P3-E3` · Rompecabezas
- `prompt`: Arma la ilustración del ángel que anuncia la santidad de Dios.
- `solution`: `dif_angel_original.png` — Fácil: **2×2** (4 piezas grandes) | Normal: **3×3** (9 piezas). Sin marca de agua.
- `hint`: Empieza ubicando las esquinas del cielo y las alas del ángel.
- `explanation`: ¡Hermoso trabajo! Así como los ángeles adoran en el cielo, cada acto de reverencia entrena nuestro corazón para estar con Dios.

### Zona Desafío 4 · Reverencia en acción

#### `N1-P4-E1` · Atrapa en la canasta
- `prompt`: ¡Desafío «Mirar al Centro»! Atrapa 5 actitudes de reverencia y esquiva las distracciones.
- `solution`: `target_count = 5`, `speed = 165`.
  - `good_items`: Orar en silencio | Escuchar la Biblia | Cuidar el templo | Cantar con amor | Mirar a Jesús
  - `bad_items`: Jugar celular | Gritar en culto | Cuchichear | Correr adentro | Reír en oración
- `hint`: Atrapa las actitudes tranquilas y respetuosas; si atrapas una distracción pierdes un acierto.
- `explanation`: ¡Excelente concentración! La reverencia no es solo callar afuera, sino enfocar el corazón en Dios.

#### `N1-P4-E2` · Revienta burbujas
- `prompt`: Revienta 4 burbujas con cosas sagradas que debemos cuidar y respetar (¡evita las distracciones!).
- `solution`: `target_count = 4`, `speed = 155`.
  - `good_items`: La Biblia | La oración | Nuestro cuerpo | La iglesia | Nuestra mente
  - `bad_items`: Chismes | Ruido | Burlas | Distracciones
- `hint`: Toca solo lo que nos acerca a Dios o donde Él quiere morar.
- `explanation`: ¡Muy bien! Cuando cuidamos lo sagrado con amor, nuestro corazón se convierte en un pequeño santuario.

#### `N1-P4-E3` · ¿Qué harías tú?
- `prompt`: Empieza la oración en la iglesia, pero un amigo te hace gestos para que te rías y te muestra un juego en su celular. ¿Qué harías tú?
- `solution`: Opciones (3): Cierro mis ojos, guardo silencio y enfoco mi atención en Dios **[CORRECTA]** | Me río bajito mientras finjo que oro | Me pongo a ver el juego en su celular.
- `hint`: Recuerda lo que hacen los querubines: mantienen su mirada en Dios sin distraerse.
- `explanation`: ¡Gran decisión! Guardar silencio y orar con respeto es una forma hermosa de adorar al Señor.

### Zona Desafío 5 · El tesoro de El Campamento Base

#### `N1-P5-E1` · Inspector con sello
- `prompt`: Clasifica cada tarjeta estampando si «Muestra reverencia» o «Distrae del culto».
- `solution`: `left_label = "Muestra reverencia"`, `right_label = "Distrae del culto"`. 6 tarjetas:
  - Entrar al templo con calma → Izquierda
  - Cuidar y abrir la Biblia con respeto → Izquierda
  - Escuchar la historia con atención → Izquierda
  - Hablar y reír durante la oración → Derecha
  - Usar videojuegos en medio del culto → Derecha
  - Correr entre las bancas → Derecha
- `hint`: Piensa si cada acción ayuda a escuchar la voz de Dios o genera ruido y distracción.
- `explanation`: ¡Sello aprobado! Donde hay reverencia, allí habita Dios.

#### `N1-P5-E2` · Completa la frase
- `prompt`: Completa el lema del Día 1: «Donde hay ___, allí habita Dios».
- `solution`: Opciones (3): reverencia **[CORRECTA]** | ruido | distracción.
- `hint`: Es el valor que nos enseñaron los querubines sobre el Arca.
- `explanation`: ¡Exacto! Ese es nuestro lema. Y la Biblia nos invita: «Estad quietos, y conoced que yo soy Dios» (Salmos 46:10).

#### `N1-P5-E3` · Arma la escena (Reto final del Nivel 1)
- `prompt`: Arma el Arca del Pacto colocando la tapa dorada y los dos querubines enfrentados (deja fuera el objeto que no va sobre el Arca).
- `solution`: Base `arca-base.webp` + 3 piezas válidas (`arca-tapa.webp`, `querubin-izquierdo.webp`, `querubin-derecho.webp`) + 1 distractor (`pieza_candelabro.png`).
- `hint`: Sobre la caja solo van el Propiciatorio y los dos querubines mirando hacia el centro.
- `explanation`: ¡Misión cumplida! Armaste el Arca con los querubines y ganaste el **Sello de Reverencia** en El Campamento Base.

---

## Nivel 2 · El Valle de las Aguas (Día 2)
*Tema: El Propiciatorio | Valor: Perdón | Texto base: Éxodo 25:21–22; Hebreos 4:16 | Sello 2: Perdón (Tapa dorada)*

### Zona Desafío 1 · La tapa de oro del Arca

#### `N2-P1-E1` · ¿Quién o qué es?
- `prompt`: Soy la tapa de oro que cubría el Arca del Pacto, el lugar donde Dios hablaba con su pueblo y mostraba Su perdón. ¿Qué soy?
- `solution`: Opciones (3 con imagen en `tarjetas/`): El Propiciatorio (`objeto_propiciatorio.png`) **[CORRECTA]** | Una mesa común (`objeto_mesa_comun.png`) | El Día de la Expiación (`lugar_dia_expiacion.png`).
- `hint`: Era la cubierta dorada que estaba justo entre los dos querubines.
- `explanation`: ¡Exacto! En el Propiciatorio se abrazaban la justicia y la misericordia de Dios.

#### `N2-P1-E2` · Encuentra las diferencias
- `prompt`: Encuentra las diferencias en la escena del Sumo Sacerdote junto al Arca del Pacto.
- `solution`: `dif_sacerdote_arca_original.png` vs. `dif_sacerdote_arca_facil_3.png` (3 en Fácil: faja, borla cortina derecha, flecos alfombra) / `dif_sacerdote_arca_dificil_5.png` (5 en Normal: suma cola del turbante y borla cortina izquierda).
- `hint`: Fíjate bien en el vestuario del sacerdote, las cortinas y el borde de la alfombra.
- `explanation`: ¡Gran vista de explorador! En el Día de la Expiación el sacerdote se acercaba con reverencia para rociar la sangre sobre el Propiciatorio.

#### `N2-P1-E3` · Linterna mágica
- `prompt`: Mueve la luz dentro del Lugar Santísimo para alumbrar y tocar el Propiciatorio y el resplandor de Dios entre los querubines.
- `solution`: 2 objetivos sobre `escena_arca_iluminada.png` (`light_radius = 0.18`): la tapa dorada (Propiciatorio) y la luz brillante en el centro.
- `hint`: Apunta la luz justo a la tapa del Arca y al espacio entre las alas.
- `explanation`: ¡Los descubriste! Dios prometió encontrarse con su pueblo y hablarle desde el Propiciatorio (Éxodo 25:22).

### Zona Desafío 2 · El Día del Perdón

#### `N2-P2-E1` · Ordena la historia
- `prompt`: Ordena lo que sucedía en el Día de la Expiación, el gran día del perdón.
- `solution`: 4 viñetas: 1. El pecado separa al ser humano de Dios → 2. Un cordero sin mancha toma el lugar del culpable → 3. El sacerdote rocía la sangre sobre el Propiciatorio → 4. Dios perdona y abre un camino para volver a Él.
- `hint`: Empieza por el problema del pecado y termina con el perdón y la restauración.
- `explanation`: ¡Excelente! Aquel sacrificio anunciaba a Jesús, quien entregó su propia vida una sola vez y para siempre por nosotros.

#### `N2-P2-E2` · Memorama
- `prompt`: Voltea las cartas y relaciona cada símbolo del Día del Perdón con su significado.
- `solution`: 4 parejas:
  - Propiciatorio ↔ Tapa de oro donde Dios perdona
  - Expiación ↔ Día anual del perdón
  - Cordero sin mancha ↔ Alguien inocente toma nuestro lugar
  - Levitas ↔ Ayudantes que cuidaban el templo
- `hint`: Recuerda que la Expiación ocurría una vez al año y los levitas servían en el Santuario.
- `explanation`: ¡Perfecto! Cada símbolo del Santuario apuntaba al amor redentor de Jesús.

#### `N2-P2-E3` · Flujo de agua
- `prompt`: El rencor bloquea el cauce del valle. Gira los canales para que el agua limpia del perdón llegue desde el manantial hasta el final.
- `solution`: Cuadrícula 4×4 (`start_column = 1`, `goal_column = 2`, camino con curvas, rectas y 1–2 rocas obstáculo).
- `hint`: Conecta el agua desde la entrada superior rodeando las piedras hasta llegar abajo.
- `explanation`: ¡El agua limpia ya corre! Cuando pedimos y ofrecemos perdón, dejamos fluir la paz de Dios en nuestro corazón.

### Zona Desafío 3 · Jesús, nuestro Intercesor

#### `N2-P3-E1` · Excavación de arena
- `prompt`: En clase comparamos a Jesús con un objeto que protege nuestros ojos del brillo del sol para acercarnos a Dios sin miedo. ¡Desentiérralo!
- `solution`: 3 montículos con imagen (`tarjetas/`): Las Gafas del Perdón (`objeto_gafas_perdon.png`) **[CORRECTA]** | La brújula (`objeto_brujula.png`) | La lupa (`objeto_lupa.png`).
- `hint`: Es el accesorio que se coloca delante de los ojos para ver la luz sin dañarse.
- `explanation`: ¡Muy bien! Así como las gafas protegen del sol, Jesús es nuestro Intercesor que nos presenta confiadamente ante el Padre.

#### `N2-P3-E2` · Atrapa en la canasta
- `prompt`: ¡Regalos del Propiciatorio! Atrapa 5 regalos verdaderos que Dios nos da en Jesús y esquiva lo que no viene de Él.
- `solution`: `target_count = 5`, `speed = 170`.
  - `good_items`: Paz | Perdón | Amor | Misericordia | Gracia | Nueva vida
  - `bad_items`: Enojo | Castigo | Miedo | Rechazo | Rencor
- `hint`: Atrapa solo los sentimientos de paz y amor que Dios regala al perdonarnos.
- `explanation`: ¡Excelente! En Jesús recibimos paz, perdón y una nueva oportunidad, nunca miedo ni rechazo.

#### `N2-P3-E3` · Revienta burbujas
- `prompt`: Revienta 4 burbujas con verdades sobre el perdón de Dios (¡cuidado con las ideas falsas!).
- `solution`: `target_count = 4`, `speed = 160`.
  - `good_items`: Es un regalo | Jesús ya pagó | Dios nos ama | Nueva oportunidad | Cubre con gracia
  - `bad_items`: Se compra con oro | Borra la Ley | Solo para perfectos | Dios se aleja
- `hint`: El perdón es un regalo que Jesús ya pagó en la cruz; Dios no borra Su Ley, la cubre con misericordia.
- `explanation`: ¡Muy bien! El perdón no se compra ni se gana por ser perfectos: es un don de Dios por medio de Jesús.

### Zona Desafío 4 · El Tribunal de Misericordia

#### `N2-P4-E1` · ¿Qué harías tú?
- `prompt`: Sin querer dañaste el cuaderno de un compañero o tomaste algo sin permiso y ahora te sientes culpable. ¿Qué harías tú?
- `solution`: Opciones (3): Pido perdón a Dios y a mi amigo, y ayudo a repararlo o devolverlo **[CORRECTA]** | Lo escondo para que nadie se dé cuenta | Culpo a otro compañero.
- `hint`: Reconocer el error con sinceridad abre el camino a la paz y la restauración.
- `explanation`: ¡Valiente decisión! Pedir perdón con sinceridad y reparar el daño refleja el corazón de Jesús.

#### `N2-P4-E2` · Inspector con sello
- `prompt`: En el «Tribunal de Misericordia», sella si cada frase es «Verdad de Jesús» o «Idea equivocada».
- `solution`: `left_label = "Verdad de Jesús"`, `right_label = "Idea equivocada"`. 6 tarjetas:
  - Jesús ya pagó por nuestros errores en la cruz → Izquierda
  - Cuando nos arrepentimos, Dios nos recibe con amor → Izquierda
  - Jesús es nuestro Mediador ante el Padre → Izquierda
  - El perdón significa que hacer lo malo no importa → Derecha
  - Si fallamos, Dios nos abandona para siempre → Derecha
  - Todavía necesitamos sacrificar animales hoy → Derecha
- `hint`: Recuerda la conclusión del Tribunal: el perdón no dice «no pasó nada», sino «alguien ya pagó por ti».
- `explanation`: ¡Excelente juicio! Gracias a Jesús podemos acercarnos confiadamente al trono de la gracia (Hebreos 4:16).

#### `N2-P4-E3` · Candado antiguo
- `prompt`: Alinea las 3 ruedas para completar la gran verdad del Tribunal de Misericordia.
- `solution`: 3 ruedas («Jesús nuestro `[Mediador]` ya `[pagó]` para darnos `[perdón]`»):
  - Rueda 1: Guardia | **[Mediador]** | Acusador
  - Rueda 2: olvidó | **[pagó]** | dudó
  - Rueda 3: miedo | castigo | **[perdón]**
- `hint`: Piensa en el título de Jesús cuando aboga por nosotros y en lo que hizo en la cruz.
- `explanation`: ¡Candado abierto! El perdón no dice «no pasó nada», sino «alguien ya pagó por ti», y ese alguien es Jesús.

### Zona Desafío 5 · El tesoro de El Valle de las Aguas

#### `N2-P5-E1` · Ordena la palabra
- `prompt`: Ordena las letras para formar el gran valor que descubrimos en el Propiciatorio.
- `solution`: Palabra (6 letras): `PERDÓN`
- `hint`: Empieza con P y lleva tilde en la O.
- `explanation`: ¡Lo lograste! El Propiciatorio es el símbolo eterno del perdón y la misericordia de Dios.

#### `N2-P5-E2` · Rompecabezas
- `prompt`: Arma la escena del Arca y descubre los objetos que estaban alrededor de ella.
- `solution`: `escena_arca_mal_acomodada.png` — Fácil: **2×2** (4 piezas grandes) | Normal: **3×3** (9 piezas). Sin marca de agua.
- `hint`: Ubica primero la caja dorada del Arca en el centro.
- `explanation`: ¡Armado! Recuerda que el candelabro iba en el Lugar Santo, mientras que las Tablas, la Vara y el Maná iban dentro del Arca.

#### `N2-P5-E3` · Arma la escena (Reto final del Nivel 2)
- `prompt`: Completa el Propiciatorio colocando el borde dorado, los dos querubines y el resplandor de Dios (deja fuera el objeto que no pertenece).
- `solution`: Base `base_propiciatorio.png` + 4 piezas válidas (`pieza_borde_dorado.png`, `querubin-izquierdo.webp`, `querubin-derecho.webp`, `pieza_resplandor_divino.png`) + 1 distractor (`pieza_vasija_barro.png`).
- `hint`: La luz de Dios brillaba justo en el centro, entre las alas de los querubines.
- `explanation`: ¡Misión cumplida! Descubriste el Propiciatorio y ganaste el **Sello de Perdón** en El Valle de las Aguas.

---

## Nivel 3 · La Cumbre de Piedra (Día 3)
*Tema: Las Tablas de la Ley | Valor: Amor y Respeto | Texto base: Éxodo 20:1–17; Juan 14:15 | Sello 3: Amor y Respeto (Dos tablas)*

### Zona Desafío 1 · El Monte Sinaí

#### `N3-P1-E1` · Excavación de arena
- `prompt`: Aparta la arena para desenterrar el monte sagrado que se cubrió de nube, fuego y trompeta cuando Dios entregó su Ley.
- `solution`: 3 montículos con imagen (`tarjetas/`): El Monte Sinaí (`lugar_monte_sinai.png`) **[CORRECTA]** | El Monte Carmelo (`lugar_monte_carmelo.png`) | El Monte de los Olivos (`lugar_monte_olivos.png`).
- `hint`: Su nombre aparece en Éxodo 19 cuando el pueblo acampó al pie de la montaña.
- `explanation`: ¡Lo desenterraste! En el Monte Sinaí Dios mostró su majestad para que su pueblo respetara y amara Su Ley eterna.

#### `N3-P1-E2` · Ordena la historia
- `prompt`: Ordena lo que sucedió cuando Dios entregó los Diez Mandamientos en el Monte Sinaí.
- `solution`: 4 viñetas: 1. El pueblo se prepara por dos días y Moisés pone una barrera → 2. Nube espesa, fuego y trompeta cubren el monte → 3. Todo queda en silencio y Dios habla desde la nube → 4. Moisés recibe las dos Tablas escritas por el dedo de Dios.
- `hint`: Primero el pueblo debía prepararse; al final Moisés recibió las tablas de piedra.
- `explanation`: ¡Muy bien! Dios escribió los Diez Mandamientos con su propio dedo porque su Ley de amor no cambia.

#### `N3-P1-E3` · Linterna mágica
- `prompt`: Entre la nube oscura del Monte Sinaí, mueve la luz para alumbrar y tocar: la nube espesa, el fuego y la barrera al pie del monte.
- `solution`: 3 objetivos sobre `escena_monte_sinai.png` (`light_radius = 0.18`): nube espesa en la cima, fuego/relámpago y barrera en la base.
- `hint`: Explora desde la cumbre del monte hasta la base donde esperaba el pueblo.
- `explanation`: ¡Excelente exploración! Todo el monte reveló la santidad y grandeza del Legislador del universo.

### Zona Desafío 2 · Dos tablas, diez tesoros

#### `N3-P2-E1` · Cuenta y reparte
- `prompt`: Reparte los Diez Mandamientos en las dos tablas: coloca 4 en la Tabla 1 (amor a Dios) y 6 en la Tabla 2 (amor al prójimo).
- `solution`: 2 canastas/tablas: Tabla 1 = **4 fichas** | Tabla 2 = **6 fichas**.
- `hint`: En total suman 10: los primeros cuatro nos enseñan a amar a Dios y los últimos seis a amar a los demás.
- `explanation`: ¡Perfecto! Cuatro mandamientos guían nuestra relación con Dios y seis nuestra relación con el prójimo.

#### `N3-P2-E2` · Revienta burbujas
- `prompt`: Revienta 4 burbujas que pertenecen a la Primera Tabla (cómo amar y respetar a Dios).
- `solution`: `target_count = 4`, `speed = 160`.
  - `good_items`: Solo un Dios | No a imágenes | Respetar su nombre | Guardar el sábado
  - `bad_items`: Honrar padres | No robar | No mentir | No envidiar
- `hint`: Busca los cuatro mandamientos que tratan directamente de nuestra adoración a Dios.
- `explanation`: ¡Muy bien! Los primeros cuatro mandamientos protegen nuestra relación de amor con Dios.

#### `N3-P2-E3` · ¿Quién o qué es?
- `prompt`: Subí al Monte Sinaí y recibí en mis manos las dos Tablas de piedra escritas por el dedo de Dios. ¿Quién soy?
- `solution`: Opciones (3 con retrato en `tarjetas/`): Moisés (`retrato_moises.png`) **[CORRECTA]** | Aarón (`retrato_aaron.png`) | Un pastor común (`retrato_pastor.png`).
- `hint`: Fue el líder que guió al pueblo de Israel desde Egipto hasta el Monte Sinaí.
- `explanation`: ¡Exacto! Moisés recibió las Tablas para recordar que la palabra «Mandamiento» en hebreo significa «orden de alguien importante».

### Zona Desafío 3 · Mandamientos en acción

#### `N3-P3-E1` · Memorama
- `prompt`: Voltea las cartas y une cada acción cotidiana con el mandamiento que enseña.
- `solution`: 4 parejas:
  - Ayudar a papá y mamá ↔ Honra a tus padres
  - Devolver algo encontrado ↔ No hurtarás
  - Decir siempre la verdad ↔ No mentirás
  - Agradecer sin envidiar ↔ No codiciarás
- `hint`: Devolver lo que no es tuyo es respetar lo ajeno; agradecer evita la envidia.
- `explanation`: ¡Genial! Los mandamientos son un cerco de amor protector que nos guía en casa, en la escuela y en la iglesia.

#### `N3-P3-E2` · Inspector con sello
- `prompt`: ¡Semáforo de decisiones! Sella cada situación con «Luz verde · Obedece» o «Luz roja · No obedece».
- `solution`: `left_label = "Luz verde · Obedece"`, `right_label = "Luz roja · No obedece"`. 6 tarjetas (de *Mandamientos en Acción*, pág. 31 del manual):
  - Devolver un lápiz que encontraste en el salón → Izquierda
  - Dejar tu juego para ayudar a mamá con alegría → Izquierda
  - Elegir actividades que honren a Dios en sábado → Izquierda
  - Decir una mentira para cubrir a un amigo → Derecha
  - Usar el nombre de Dios como broma → Derecha
  - Tocar una figura buscando «tener suerte» → Derecha
- `hint`: Recuerda: obedecer es vivir con amor y respeto hacia Dios y hacia los demás.
- `explanation`: ¡Excelente semáforo! Así como las reglas en los deportes protegen la vida, la Ley de Dios nos ayuda a vivir en paz.

#### `N3-P3-E3` · ¿Qué harías tú?
- `prompt`: Un amigo te pide que le digas una mentira a la maestra para cubrir un error que él cometió. ¿Qué harías tú?
- `solution`: Opciones (3): Digo la verdad con respeto y animo a mi amigo a ser sincero **[CORRECTA]** | Digo la mentira para que no se enoje conmigo | Invento una historia exagerada para distraerla.
- `hint`: El 9.º mandamiento nos invita a hablar la verdad con amor.
- `explanation`: ¡Valiente elección! Decir la verdad con respeto honra a Dios y protege la amistad verdadera.

### Zona Desafío 4 · Vivir la Ley con amor

#### `N3-P4-E1` · Atrapa en la canasta
- `prompt`: Atrapa 5 acciones que reflejan la Ley de amor de Dios y esquiva las actitudes que lastiman.
- `solution`: `target_count = 5`, `speed = 170`.
  - `good_items`: Decir verdad | Honrar padres | Guardar sábado | Devolver lo ajeno | Responder con calma | Agradecer
  - `bad_items`: Robar algo | Envidiar | Gritar enojado | Mentir | Hacer chismes
- `hint`: Atrapa solo las acciones que cuidan a Dios y al prójimo; las malas restan un acierto.
- `explanation`: ¡Muy bien! «La Ley de Dios es amor en acción. Yo quiero vivirla cada día».

#### `N3-P4-E2` · Flujo de agua
- `prompt`: Las reglas de Dios son un camino seguro que protege la vida. Gira las losetas para que el agua baje desde la cumbre hasta el campamento.
- `solution`: Cuadrícula 4×4 (`start_column = 2`, `goal_column = 0`, camino continuo rodeando rocas).
- `hint`: Empieza desde la entrada de arriba y gira cada pieza hasta que la corriente llegue abajo.
- `explanation`: ¡Camino abierto! Obedecer a Dios no nos quita la alegría: nos protege y nos llena de paz.

#### `N3-P4-E3` · Rompecabezas
- `prompt`: Arma la escena del salón donde los niños ponen los mandamientos en acción ayudando y devolviendo lo ajeno.
- `solution`: `escena_salon_mandamientos.png` — Fácil: **2×2** (4 piezas grandes) | Normal: **3×3** (9 piezas). Sin marca de agua.
- `hint`: Fíjate en las mesas y los libros para unir las piezas del salón.
- `explanation`: ¡Excelente! Cuando devolvemos lo que no es nuestro y ayudamos con alegría, cumplimos la Ley de amor.

### Zona Desafío 5 · El tesoro de La Cumbre de Piedra

#### `N3-P5-E1` · Candado antiguo
- `prompt`: Alinea las 3 ruedas para abrir la frase de Jesús en Juan 14:15 y recordar por qué obedecemos.
- `solution`: 3 ruedas («Si me `[amáis]`, `[guardad]` mis `[mandamientos]`», Reina-Valera 1960):
  - Rueda 1: teméis | **[amáis]** | olvidáis
  - Rueda 2: romped | **[guardad]** | esconded
  - Rueda 3: juguetes | **[mandamientos]** | adornos
- `hint`: Jesús habla de amarlo y de obedecer lo que Dios nos pide.
- `explanation`: ¡Candado abierto! Obedecer a Dios es nuestra manera de decirle: «Te amo, Padre».

#### `N3-P5-E2` · Ordena la palabra
- `prompt`: Ordena las letras para formar uno de los dos valores principales que nos enseñan las Tablas de la Ley.
- `solution`: Palabra (7 letras): `RESPETO`
- `hint`: Empieza con R y termina con O; va siempre junto al amor.
- `explanation`: ¡Lo lograste! Los Diez Mandamientos nos enseñan a vivir en amor y respeto eternos.

#### `N3-P5-E3` · Arma la escena (Reto final del Nivel 3)
- `prompt`: Coloca las dos Tablas de la Ley en orden dentro del Arca abierta y deja fuera el objeto que no pertenece.
- `solution`: Base `base_arca_abierta.png` + 2 piezas válidas (`pieza_tabla_1.png` I–IV izquierda, `pieza_tabla_2.png` V–X derecha) + 1 distractor (`pieza_figura_barro.png`).
- `hint`: Dentro del cofre solo van las dos tablas de piedra con los Diez Mandamientos.
- `explanation`: ¡Misión cumplida! Guardaste las Tablas de la Ley y ganaste el **Sello de Amor y Respeto** en La Cumbre de Piedra.

---

## Nivel 4 · El Oasis Escondido (Día 4)
*Tema: La Vara de Aarón | Valor: Servicio y Liderazgo | Texto base: Números 17:1–10 | Sello 4: Servicio (Rama florida)*

### Zona Desafío 1 · Las doce varas

#### `N4-P1-E1` · Excavación de arena
- `prompt`: Aparta la arena para descubrir y tocar el objeto seco que floreció con flores de almendro en una sola noche.
- `solution`: 3 montículos con imagen (`tarjetas/`): La vara de Aarón (`objeto_vara_aaron.png`) **[CORRECTA]** | Un varal del Arca (`objeto_varal_arca.png`) | Una rama de palmera (`objeto_rama_palmera.png`).
- `hint`: Llevaba escrito el nombre del líder de la tribu de Leví.
- `explanation`: ¡La desenterraste! Dios hizo florecer la vara de Aarón para confirmar su llamado al servicio fiel.

#### `N4-P1-E2` · ¿Quién o qué es?
- `prompt`: Mi nombre estaba escrito en la vara de la tribu de Leví, y aprendí que el verdadero líder no busca poder sino servir con humildad. ¿Quién soy?
- `solution`: Opciones (3 con retrato en `tarjetas/`): Aarón (`retrato_aaron.png`) **[CORRECTA]** | Un soldado (`retrato_soldado.png`) | Un rey terrenal (`retrato_rey_terrenal.png`).
- `hint`: Era el Sumo Sacerdote elegido por Dios para servir en el Tabernáculo.
- `explanation`: ¡Exacto! Dios no escoge a los más famosos ni fuertes, sino a quienes están dispuestos a servir con humildad.

#### `N4-P1-E3` · Ordena la historia
- `prompt`: Ordena los 4 momentos de la historia de la vara de Aarón (Números 17).
- `solution`: 4 viñetas: 1. El pueblo duda de quién debe servir → 2. Se colocan 12 varas secas frente al Arca → 3. Al amanecer la vara de Aarón brota, florece y da almendras → 4. Dios manda guardar la vara como señal en el Arca.
- `hint`: Empieza con las dudas del pueblo y termina con el lugar donde se guardó la vara.
- `explanation`: ¡Muy bien! Dios respondió a las dudas no con gritos, sino con un hermoso milagro de vida.

### Zona Desafío 2 · El milagro al amanecer

#### `N4-P2-E1` · Linterna mágica
- `prompt`: Es de madrugada dentro del Tabernáculo. Mueve la lámpara entre las varas secas para encontrar y tocar la única vara elegida por Dios.
- `solution`: 1 objetivo sobre `escena_doce_varas.png` (`light_radius = 0.16`): la vara con brotes y flores de almendro.
- `hint`: Busca con la luz la única rama que tiene hojas verdes y flores rosadas.
- `explanation`: ¡La encontraste! Solo la vara de Aarón reverdeció porque Dios bendice a quienes lo sirven con fidelidad.

#### `N4-P2-E2` · Candado antiguo
- `prompt`: Alinea las 3 ruedas con los 3 signos de vida que aparecieron en la vara de Aarón (Números 17:8).
- `solution`: 3 ruedas:
  - Rueda 1: **[Brotes verdes]** | Piedras | Arena
  - Rueda 2: Espinas | **[Flores de almendro]** | Ramas secas
  - Rueda 3: Uvas | Higos | **[Almendras maduras]**
- `hint`: Una planta viva primero echa brotes, luego flores y finalmente su fruto seco.
- `explanation`: ¡Candado abierto! En una sola noche la rama seca dio brotes, flores y almendras maduras.

#### `N4-P2-E3` · Revienta burbujas
- `prompt`: Revienta 4 burbujas con maravillas reales de vida que Dios creó (la vara y la naturaleza del Día 4).
- `solution`: `target_count = 4`, `speed = 160`.
  - `good_items`: Flores de almendro | Almendras | Saguaro del desierto | Orquídeas | Lotos en el agua
  - `bad_items`: Monedas de oro | Flores de papel | Corona de metal | Estrellas plásticas
- `hint`: Recuerda las plantas resistentes de la clase (saguaros, orquídeas, lotos) y los frutos de la vara.
- `explanation`: ¡Excelente! El poder de Dios hace que incluso lo que parecía seco vuelva a vivir.

### Zona Desafío 3 · Observa cada detalle

#### `N4-P3-E1` · Encuentra las diferencias
- `prompt`: Observa con cuidado y toca las diferencias en la ilustración de la vara florecida de Aarón.
- `solution`: `dif_vara_original.png` vs. `dif_vara_facil_3.png` (3 en Fácil: brote junto a la flor, hojas de arriba, almendra inferior izquierda) / `dif_vara_dificil_5.png` (5 en Normal: capullos superior e inferior, nudo central, hoja superior, almendra izquierda).
- `hint`: Compara los brotes junto a la flor, el tallo central, las hojas y las almendras.
- `explanation`: ¡Gran ojo de explorador! Así como viste cada detalle, Dios ve y valora cada gesto de servicio.

#### `N4-P3-E2` · Rompecabezas
- `prompt`: Arma la ilustración de la vara de Aarón florecida al amanecer.
- `solution`: `escena_vara_signos_vida.png` — Fácil: **2×2** (4 piezas grandes) | Normal: **3×3** (9 piezas). Sin marca de agua.
- `hint`: Une primero el tallo principal y la luz del amanecer detrás.
- `explanation`: ¡Hermoso resultado! Cuando respondemos al llamado de Dios, nuestra vida florece.

#### `N4-P3-E3` · Flujo de agua
- `prompt`: Servir a otros es llevar vida donde hace falta. Gira los canales para llevar agua fresca desde el pozo del oasis hasta la planta seca.
- `solution`: Cuadrícula 4×4 (`start_column = 0`, `goal_column = 2`, camino continuo rodeando rocas del desierto).
- `hint`: Haz girar las piezas para que el agua azul baje desde el pozo sin chocar con las rocas.
- `explanation`: ¡El oasis floreció! Cada vez que ayudas a alguien con amor, llevas agua fresca a su vida.

### Zona Desafío 4 · ¡Florece en tu llamado!

#### `N4-P4-E1` · Atrapa en la canasta
- `prompt`: ¡Lluvia de llamado! Atrapa 5 hojas y flores con formas de servir a Dios hoy y esquiva las actitudes egoístas.
- `solution`: `target_count = 5`, `speed = 170`.
  - `good_items`: Ayudar en casa | Orar por enfermos | Abrazar al triste | Explicar tareas | Compartir Biblia | Obedecer alegre
  - `bad_items`: Mandar sin ayudar | Burlarse | Presumir | Ignorar al triste | Quejarse
- `hint`: Atrapa solo las acciones que bendicen a otros sin buscar protagonismo.
- `explanation`: ¡Tu vida florece! Servimos a Dios cada día con nuestras manos, palabras y corazón.

#### `N4-P4-E2` · ¿Qué harías tú?
- `prompt`: Un compañero más pequeño está triste porque no entiende su tarea y otros se ríen de él. ¿Qué harías tú?
- `solution`: Opciones (3): Me acerco con cariño y le explico con paciencia y respeto **[CORRECTA]** | Me quedo callado para no meterme en problemas | Me río con los demás para encajar.
- `hint`: Piensa en cómo actuaría Jesús, nuestro mayor ejemplo de líder que sirve.
- `explanation`: ¡Gran liderazgo! Un verdadero líder al estilo de Jesús defiende, anima y ayuda a crecer.

#### `N4-P4-E3` · Memorama
- `prompt`: Voltea las cartas y une cada lugar con una forma concreta de servir allí.
- `solution`: 3 parejas:
  - En casa ↔ Ayudar a ordenar y obedecer
  - En la escuela ↔ Explicar con paciencia a un amigo
  - En la iglesia ↔ Cantar y ayudar con alegría
- `hint`: Relaciona cada actividad diaria con el lugar donde sucede.
- `explanation`: ¡Genial! En cualquier lugar donde estés puedes florecer sirviendo como la vara de Aarón.

### Zona Desafío 5 · El tesoro de El Oasis Escondido

#### `N4-P5-E1` · Inspector con sello
- `prompt`: Sella cada tarjeta indicando si refleja «Servicio humilde» o «Buscar solo poder».
- `solution`: `left_label = "Servicio humilde"`, `right_label = "Buscar solo poder"`. 6 tarjetas:
  - Ayudar aunque nadie te esté mirando → Izquierda
  - Orar cuando el servicio es difícil → Izquierda
  - Escuchar y animar a un compañero triste → Izquierda
  - Dar órdenes sin mover un dedo → Derecha
  - Ayudar solo si te dan un premio → Derecha
  - Presumir para que todos te aplaudan → Derecha
- `hint`: Recuerda la oración de Aarón: «Señor, no quiero poder... quiero servir».
- `explanation`: ¡Excelente discernimiento! Jesús es nuestro líder y nos enseñó a servir con humildad.

#### `N4-P5-E2` · Ordena la palabra
- `prompt`: Ordena las letras para formar la acción principal a la que Dios nos llama.
- `solution`: Palabra (6 letras): `SERVIR`
- `hint`: Empieza con S y termina con R.
- `explanation`: ¡Exacto! Dios no busca a los más fuertes ni famosos, sino a los dispuestos a servir.

#### `N4-P5-E3` · Arma la escena (Reto final del Nivel 4)
- `prompt`: Haz florecer la vara seca de Aarón colocando las hojas verdes, las flores de almendro y las almendras (deja fuera el adorno que no pertenece).
- `solution`: Base `base_vara_seca.png` + 3 piezas válidas (`pieza_hojas_verdes.png`, `pieza_flores_almendro.png`, `pieza_almendras.png`) + 1 distractor (`pieza_corona_oro.png`).
- `hint`: Coloca solo los tres elementos naturales de Números 17:8 a lo largo del tallo seco.
- `explanation`: ¡Misión cumplida! La vara cobró vida y ganaste el **Sello de Servicio** en El Oasis Escondido.

---

## Nivel 5 · El Santuario (Día 5)
*Tema: El Maná | Valor: Confianza y Gratitud | Texto base: Éxodo 16:4–32; Juan 6:35 | Sello 5: Confianza (Canasta)*

### Zona Desafío 1 · El Pan del Cielo

#### `N5-P1-E1` · Excavación de arena
- `prompt`: Aparta la arena del desierto para desenterrar el alimento blanco y dulce con sabor a miel que cayó del cielo durante 40 años.
- `solution`: 3 montículos con imagen (`tarjetas/`): El Maná (`objeto_mana.png`) **[CORRECTA]** | Una piedra del desierto (`objeto_piedra_desierto.png`) | Tortas de cebada (`objeto_tortas_cebada.png`).
- `hint`: Parecían hojuelas blancas y redondas como escarcha sobre el suelo.
- `explanation`: ¡Lo encontraste! El salmista lo llamó «trigo de los cielos» (Salmos 78:24).

#### `N5-P1-E2` · Atrapa en la canasta
- `prompt`: ¡La Lluvia del Cielo! Mueve tu canasta para atrapar 5 hojuelas de maná y promesas de Dios (¡esquiva las quejas y el desperdicio!).
- `solution`: `target_count = 5`, `speed = 175`.
  - `good_items`: Hojuela de maná | Pan del cielo | Gratitud | Confianza | Promesa fiel
  - `bad_items`: Quejarse | Desperdiciar | Acumular de más | Dudar de Dios
- `hint`: Recoge el maná fresco y la gratitud; evita las actitudes que desconfían de Dios.
- `explanation`: ¡Excelente cosecha! Cada mañana durante 40 años Dios recordó a su pueblo que nunca los dejaría sin alimento.

#### `N5-P1-E3` · Linterna mágica
- `prompt`: Aún está amaneciendo en el desierto. Mueve la luz sobre el suelo para alumbrar y tocar las 2 hojuelas doradas de maná con promesas brillantes.
- `solution`: 2 objetivos sobre `escena_mana_promesas.png` (`light_radius = 0.17`): las dos hojuelas doradas con destello.
- `hint`: Recorre la parte baja de la escena iluminando entre las hojuelas blancas.
- `explanation`: ¡Las hallaste! Había que salir temprano antes de que el sol derritiera el maná, buscando a Dios cada mañana.

### Zona Desafío 2 · Las reglas del Maná

#### `N5-P2-E1` · Cuenta y reparte
- `prompt`: En «La Lluvia del Cielo», coloca 3 hojuelas en la canasta de un día normal (lunes a jueves) y 6 hojuelas (doble porción) en la canasta del viernes.
- `solution`: 2 canastas: Día normal = **3 fichas** | Viernes = **6 fichas**.
- `hint`: El viernes caía el doble para que el sábado pudieran descansar sin recoger maná.
- `explanation`: ¡Perfecto! Cada semana Dios hacía un triple milagro para enseñarles a confiar y guardar el sábado.

#### `N5-P2-E2` · Inspector con sello
- `prompt`: Revisa las reglas bíblicas del maná (Éxodo 16) y sella si cada frase es «Regla real» o «Falso».
- `solution`: `left_label = "Regla real"`, `right_label = "Falso"`. 6 tarjetas:
  - Si lo guardaban de lunes a martes se dañaba → Izquierda
  - Si lo dejaban al salir el sol se derretía → Izquierda
  - El viernes recogían doble y no se dañaba el sábado → Izquierda
  - El sábado caía el triple de maná → Derecha
  - Se podía guardar un mes entero en cajas → Derecha
  - Solo cayó durante una semana → Derecha
- `hint`: Dios daba lo exacto para cada día y preparaba doble porción el viernes para el descanso sabático.
- `explanation`: ¡Excelente! El alimento espiritual de ayer no sustituye el de hoy: necesitamos buscar a Dios cada mañana.

#### `N5-P2-E3` · Ordena la historia
- `prompt`: Ordena el camino del maná desde el desierto hasta la promesa eterna de Jesús.
- `solution`: 4 viñetas: 1. Dios envía maná cada mañana por 40 años → 2. Se guarda una vasija de maná dentro del Arca → 3. Jesús declara: «Yo soy el Pan de Vida» → 4. En el cielo nos dará del «maná escondido» (Ap. 2:17).
- `hint`: Empieza con Israel en el desierto y termina con la promesa del cielo nuevo.
- `explanation`: ¡Maravilloso! Jesús siempre ha sido y será nuestro sustento eterno.

### Zona Desafío 3 · Jesús, el Pan de Vida

#### `N5-P3-E1` · ¿Quién o qué es?
- `prompt`: Según Mateo 4:4, no solo vivimos de pan físico, sino de este libro sagrado donde escuchamos la voz de Dios cada día. ¿Qué soy?
- `solution`: Opciones (3 con imagen en `tarjetas/`): La Biblia (`objeto_biblia.png`) **[CORRECTA]** | Una mochila (`objeto_mochila.png`) | Una lámpara de aceite (`objeto_lampara_aceite.png`).
- `hint`: Es la Palabra de Dios que alimenta nuestra alma todos los días.
- `explanation`: ¡Exacto! Así como el cuerpo necesita comida diaria, nuestra alma necesita a Jesús y Su Palabra cada día.

#### `N5-P3-E2` · Candado antiguo
- `prompt`: Alinea las 3 ruedas para abrir la gran promesa de Jesús en Juan 6:35.
- `solution`: 3 ruedas («Yo soy el `[pan]` de `[vida]`; el que a mí viene, nunca tendrá `[hambre]`», Reina-Valera 1960):
  - Rueda 1: **[pan]** | oro | camino
  - Rueda 2: piedra | **[vida]** | arena
  - Rueda 3: sueño | frío | **[hambre]**
- `hint`: Jesús se comparó con el pan que da vida eterna y satisface el corazón.
- `explanation`: ¡Candado abierto! Jesús es el Pan de Vida que nunca se acaba.

#### `N5-P3-E3` · Revienta burbujas
- `prompt`: Revienta 4 burbujas con enseñanzas verdaderas que nos deja el maná.
- `solution`: `target_count = 4`, `speed = 165`.
  - `good_items`: Dios siempre provee | Buscarlo cada día | Agradecer la comida | Compartir con otros | Descansar en sábado
  - `bad_items`: Desperdiciar comida | Vivir sin orar | Guardar rencor | Quejarse siempre
- `hint`: Toca las enseñanzas de confianza diaria, gratitud y generosidad.
- `explanation`: ¡Muy bien! Dios nos da lo necesario cada día para que vivamos agradecidos y compartamos con otros.

### Zona Desafío 4 · Confianza y gratitud cada día

#### `N5-P4-E1` · ¿Qué harías tú?
- `prompt`: En la escuela notas que un compañero no trajo merienda y tiene hambre, y tú tienes comida suficiente. ¿Qué harías tú?
- `solution`: Opciones (3): Comparto con alegría parte de mi merienda agradeciendo lo que Dios me dio **[CORRECTA]** | Me escondo para comer solo sin que me vea | Tiro lo que me sobra a la basura.
- `hint`: Recibir las bendiciones de Dios con gratitud nos impulsa a no desperdiciar y a compartir.
- `explanation`: ¡Hermoso gesto! Compartir lo que recibimos demuestra confianza en que Dios siempre provee.

#### `N5-P4-E2` · Rompecabezas
- `prompt`: Arma la escena del campamento al amanecer recogiendo el maná fresco.
- `solution`: `escena_campamento_mana.png` — Fácil: **2×2** (4 piezas grandes) | Normal: **3×3** (9 piezas). Sin marca de agua.
- `hint`: Busca el sol naciente en la parte superior y la canasta abajo.
- `explanation`: ¡Excelente! Cada mañana es una nueva oportunidad para dar gracias y confiar en Dios.

#### `N5-P4-E3` · Flujo de agua
- `prompt`: Dios cuida de su pueblo en medio del desierto. Gira los canales para llevar agua viva hasta el campamento.
- `solution`: Cuadrícula 4×4 (`start_column = 3`, `goal_column = 1`, camino continuo rodeando rocas).
- `hint`: Comienza por la entrada de agua arriba a la derecha y llévala hasta la salida inferior.
- `explanation`: ¡Provisión completa! Confiar en Dios cada día es nuestro tesoro más grande.

### Zona Desafío 5 · El tesoro de El Santuario

#### `N5-P5-E1` · Completa la frase
- `prompt`: Completa el lema final del Día 5: «Confiar en Dios es mi ___ más grande».
- `solution`: Opciones (3): tesoro **[CORRECTA]** | miedo | secreto.
- `hint`: Es la palabra del título de toda nuestra expedición.
- `explanation`: ¡Sí! «Confiar en Dios es mi tesoro más grande».

#### `N5-P5-E2` · Memorama
- `prompt`: ¡Repaso maestro de la expedición! Voltea las cartas y une cada tesoro del Arca con el valor que nos enseña.
- `solution`: 4 parejas:
  - Querubines ↔ Reverencia
  - Propiciatorio ↔ Perdón
  - Tablas de la Ley ↔ Amor y respeto
  - Maná ↔ Confianza y gratitud
- `hint`: Recuerda tu viaje desde El Campamento Base hasta El Santuario.
- `explanation`: ¡Dominio total! Reuniste la sabiduría de los tesoros del Arca del Pacto.

#### `N5-P5-E3` · Arma la escena (Reto final del Nivel 5 y cierre del Arca)
- `prompt`: Completa el interior del Arca del Pacto colocando los 3 tesoros sagrados (Tablas de la Ley, Vara florecida y Vasija de Maná) y deja fuera el distractor.
- `solution`: Base `base_arca_abierta.png` + 3 piezas válidas (`pieza_tablas_juntas.png`, `pieza_vara_florecida.png`, `pieza_vasija_mana_llena.png`) + 1 distractor (`pieza_candelabro.png`).
- `hint`: Dentro del cofre sagrado solo se guardaban las Tablas, la Vara de Aarón y la Vasija de Maná.
- `explanation`: ¡Misión cumplida, Explorador! Reuniste los 5 Sellos de Valor en tu cuaderno. ¡Es hora de abrir la Carta Sellada y descubrir el mensaje final!

---

## 4. Desenlace unificado: La Carta Sellada

Al reunir los **5 Sellos de Valor** en el cuaderno y completar **El Santuario**, se desbloquea la **Carta Sellada**.

### Mecánica
- Muestra **5 frases incompletas** sobre el carácter de Jesús y **5 espacios sellados**.
- En **Modo Fácil**, cada espacio muestra el contorno tenue del símbolo del sello como pista visual; en **Modo Normal**, muestra `?` sin símbolo guía.
- Al colocar los 5 sellos, la carta se despliega y revela el mensaje final (con lectura en voz alta opcional).

### Las 5 frases unificadas
1. «Jesús es santo y digno de adoración; ante Su presencia guardamos **[Reverencia]**.» *(Dos alas)*
2. «Dio su vida en la cruz para cubrir nuestros errores con **[Perdón]**.» *(Tapa dorada)*
3. «Escribió su Ley eterna para guiarnos en **[Amor y Respeto]**.» *(Dos tablas)*
4. «No vino para mandar, sino para darnos ejemplo de humildad y **[Servicio]**.» *(Rama florida)*
5. «Es el Pan de Vida que nos sostiene cada día; en Él ponemos nuestra **[Confianza]**.» *(Canasta)*

### Mensaje final revelado por la Carta
> «¡Misión cumplida, explorador! Estos cinco valores juntos revelan el carácter de Jesús y su promesa de amor para ti. El mayor tesoro del universo no es oro ni plata: es Jesús caminando contigo hoy, haciendo de tu corazón un pequeño santuario, y preparándote un hogar eterno en el cielo. "¡Bienaventurados los que oyen la palabra de Dios y la guardan!" (Lucas 11:28).»
