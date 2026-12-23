# EBV 2026 · El Cofre de los Tesoros — Planificación Completa de Trivias

> **Documento maestro de contenido (formato Markdown optimizado para IAs y carga en Godot `.tres`).**

> - **Estructura:** 5 niveles × 5 puntos × 3 ejercicios = **75 ejercicios Fácil (5–9 años)** + **75 ejercicios Difícil (10–14 años)** = **150 ejercicios totales**.

> - **Desenlace:** Al completar cada nivel se obtiene un **Sello de Valor**. Los 5 sellos desbloquean una **Carta Sellada** que revela el mensaje final de Jesús.

> - **Estado:** 100 % completado (Niveles 1 al 5) y verificado contra repeticiones.

## 1. Reglas comunes y sistema de dificultades

### Reglas comunes
- **Acierto:** Muestra una explicación breve (`explanation`) y habilita «Continuar».
- **Error y pista opcional (`hint`):** Al equivocarse se permite reintentar. La pista es **opcional**: si mostrar una pista haría el ejercicio demasiado fácil o evidente, el campo `hint` queda vacío (`""`) y el panel de respuesta muestra únicamente un mensaje breve de ánimo (ej. «¡Casi! Inténtalo otra vez»).
- **Ayuda adicional:** Tras dos intentos fallidos se habilita «Ver ayuda», que resuelve el siguiente paso o muestra la respuesta para que el niño la reproduzca.
- **Sin límite de tiempo:** Todos los ejercicios se juegan sin cronómetro.
- **Audio:** Consignas con audio opcional. En **Fácil (5–9 años)** se recomienda reproducción automática al abrir; en **Difícil (10–14 años)**, bajo demanda con el botón de audio.
- **Progreso por dificultad:** Resolver con ayuda cuenta para el avance. El progreso se guarda **de forma independiente por dificultad** (`user://progreso_junior.json` y `user://progreso_senior.json`) para que niños de distinta edad puedan jugar en el mismo dispositivo sin sobrescribirse el avance. Los puntos completados se pueden repetir.
- **Flexibilidad:** Los 12 formatos pueden combinarse y repetirse según el contenido; no es obligatorio usar los 12 en cada nivel.

### Dos niveles de dificultad (`GameSettings.difficulty`)
| Clave | Nombre visible | Rango de edad | Criterios de diseño |
|---|---|---|---|
| `&"junior"` | Fácil (Pequeños Exploradores) | 5–9 años | Lectura mínima, apoyo visual en los formatos gráficos y lectura automática recomendada, 2 opciones en selección, 3 diferencias, palabras de 3–5 letras, 3 viñetas en historias, 1 canasta en conteo, audio automático sugerido. |
| `&"senior"` | Difícil (Grandes Arqueólogos) | 10–14 años | Mayor comprensión bíblica y aplicación reflexiva, 3 opciones (con distractores cercanos), 5 diferencias sutiles, palabras de 6–8 letras (`MAX_LETTERS := 8`), 4 viñetas en historias, 2 canastas o repartos compuestos, audio bajo demanda. |

## 2. Catálogo oficial de los 12 tipos de trivia

| # | Formato | Recurso Godot | Fácil (5–9 años) | Difícil (10–14 años) |
|---|---|---|---|---|
| 1 | Escoge la mejor opción | `ChoiceExerciseData` | 2 tarjetas (texto breve; imagen opcional donde aporte) | 3 tarjetas (incluye V/F o comprensión) |
| 2 | Pareo | `PairingExerciseData` | 3 parejas de texto corto y directo | 4 parejas concepto ↔ significado/situación |
| 3 | Ordena la palabra | `WordOrderExerciseData` | Palabras de 3–5 letras | Palabras de 6–8 letras (`MAX_LETTERS := 8`) |
| 4 | ¿Quién o qué es? *(Ampliado)* | `WhoIsExerciseData` | 2 retratos u objetos muy distintos | 3 retratos u objetos cercanos con pista bíblica |
| 5 | Ordena la historia | `StoryOrderExerciseData` | 3 viñetas claras | 4 viñetas con pasos intermedios |
| 6 | Encuentra en la escena | `SceneSearchExerciseData` | 1–2 objetivos visibles | 3–4 objetivos o detalles específicos |
| 7 | Arma la escena | `SceneBuildExerciseData` | 2–3 piezas sin distractores | 3–4 piezas, puede incluir 1 distractor |
| 8 | Elige todas las que encajan | `SelectAllExerciseData` | 4–6 tarjetas de texto corto; indica cuántas | 5–6 tarjetas con mayor análisis |
| 9 | Completa la frase | `FillBlankExerciseData` | 2 opciones cortas en lema simple | 3 opciones con distractores en versículo base |
| 10 | Cuenta y reparte | `CountShareExerciseData` | 1 canasta y cantidades bajas | 2 canastas o proporciones compuestas |
| 11 | ¿Qué harías tú? *(Nuevo)* | `WhatWouldYouDoExerciseData` *(o variante de `ChoiceExerciseData`)* | Situación cotidiana + 2 acciones ilustradas | Situación cotidiana + 3 acciones (incluye excusa común) |
| 12 | Encuentra las diferencias *(Nuevo)* | `SpotDifferenceExerciseData` *(basado en `SceneSearchExerciseData`)* | 2 imágenes con 3 diferencias grandes | 2 imágenes con 5 diferencias sutiles |

## 3. Las cinco zonas de la expedición y sus Sellos de Valor

Recorrido vertical de época bíblica (de abajo hacia arriba en el mapa general): **El Campamento Base → El Valle de las Aguas → La Cumbre de Piedra → El Oasis Escondido → El Santuario**. Al completar cada nivel, el explorador obtiene un **Sello de Valor** para su cuaderno. Al reunir los cinco sellos en **El Santuario**, desbloquea la **Carta Sellada** para descubrir el mensaje final.

| Nivel | Zona del mapa | Elemento del Arca | Sello de Valor | Texto base | Símbolo del sello |
|---|---|---|---|---|---|
| 1 | El Campamento Base | Los Querubines | **Reverencia** | Éxodo 25:18–22 | Dos alas |
| 2 | El Valle de las Aguas | El Propiciatorio | **Perdón** | Éxodo 25:21–22; Heb. 4:16 | Tapa dorada |
| 3 | La Cumbre de Piedra | Las Tablas de la Ley | **Amor y Respeto** | Éxodo 20:1–17; Juan 14:15 | Dos tablas |
| 4 | El Oasis Escondido | La Vara de Aarón | **Servicio** | Números 17:1–10 | Rama florida |
| 5 | El Santuario | El Maná | **Confianza** | Éxodo 16:4–32; Juan 6:35 | Canasta |

## 4. Control anti-repetición

- **Palabras únicas en «Ordena la palabra» (10, todas ≤ 8 letras):** `ARCA`, `TEMPLO` (N1) | `PAZ`, `PERDÓN` (N2) | `AMOR`, `RESPETO` (N3) | `AARÓN`, `SERVIR` (N4) | `MANÁ`, `CONFIAR` (N5).


---

## Nivel 1 · El Campamento Base
*Tema: Los Querubines | Valor: Reverencia | Texto base: Éxodo 25:18–22 | Recompensa: Sello 1 — Reverencia (Dos alas)*


### Punto 1 · El Santuario de Dios

#### `N1-P1-E1` · ¿Quién o qué es?

- **Fácil (5–9 años):**

  - `prompt`: Es la tienda especial donde Dios habitaba en medio de su pueblo. ¿Qué es?

  - `solution`: Opciones (2 con imagen): El Santuario [CORRECTA] | Una casa común.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Muy bien! Dios pidió construir el Santuario para estar cerca de su pueblo y enseñarles su amor.

- **Difícil (10–14 años):**

  - `prompt`: Soy el lugar más sagrado detrás de la gran cortina, donde se guardaba el Cofre del Tesoro. ¿Qué soy?

  - `solution`: Opciones (3 con imagen): El Atrio | El Lugar Santo | El Lugar Santísimo [CORRECTA].

  - `hint`: Solo el Sumo Sacerdote podía entrar allí una vez al año.

  - `explanation`: ¡Exacto! En el Lugar Santísimo estaba el Arca del Pacto, símbolo de la presencia de Dios.

#### `N1-P1-E2` · Ordena la historia

- **Fácil (5–9 años):**

  - `prompt`: Ordena el recorrido para entrar al Santuario, desde afuera hasta adentro.

  - `solution`: 3 viñetas: 1. El Atrio (patio) → 2. El Lugar Santo → 3. El Lugar Santísimo.

  - `hint`: Primero se entra por el patio abierto y al final está el lugar detrás de la cortina.

  - `explanation`: ¡Excelente! Cada parte del Santuario mostraba cómo acercarnos a Dios.

- **Difícil (10–14 años):**

  - `prompt`: Ordena los objetos que encontraba el sacerdote al avanzar desde la entrada hasta el Arca.

  - `solution`: 4 viñetas: 1. Altar de los sacrificios → 2. Fuente o lavacro → 3. Candelabro y mesa de los panes → 4. Arca del Pacto.

  - `hint`: En el patio primero estaba el altar y luego el agua para lavarse.

  - `explanation`: ¡Muy bien! Todo el recorrido apuntaba al perdón y a la presencia de Dios en el Lugar Santísimo.

#### `N1-P1-E3` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Por qué pidió Dios construir el Santuario?

  - `solution`: Opciones (2; imagen opcional): Para habitar cerca de su pueblo [CORRECTA] | Para guardar juguetes.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! El Santuario era una imagen del cielo que mostraba el deseo de Dios de estar cerca.

- **Difícil (10–14 años):**

  - `prompt`: ¿De qué era una copia o imagen el Santuario que construyó el pueblo de Israel?

  - `solution`: Opciones (3): Del palacio de Egipto | Del Santuario que está en el cielo [CORRECTA] | De una fortaleza del desierto.

  - `hint`: Piensa en el lugar donde Dios vive rodeado de ángeles, paz y amor.

  - `explanation`: ¡Acertaste! El Santuario terrenal era una figura del Santuario celestial donde Jesús intercede por nosotros.


### Punto 2 · La preparación de Aarón

#### `N1-P2-E1` · ¿Quién o qué es?

- **Fácil (5–9 años):**

  - `prompt`: Fui el primer Sumo Sacerdote que entró al Lugar Santísimo. ¿Quién soy?

  - `solution`: Opciones (2 con retrato): Aarón [CORRECTA] | Un explorador.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Aarón fue el Sumo Sacerdote que servía en el Santuario y nos cuenta estas historias.

- **Difícil (10–14 años):**

  - `prompt`: Cubría la cabeza del Sumo Sacerdote para recordar que sus pensamientos debían ser puros y consagrados a Dios. ¿Qué soy?

  - `solution`: Opciones (3 con imagen): La túnica de lino | El cinturón de lino | La mitra [CORRECTA].

  - `hint`: Es la prenda blanca que Aarón se colocaba al final sobre su cabeza.

  - `explanation`: ¡Muy bien! La mitra recordaba que la mente y los pensamientos también pertenecen a Dios.

#### `N1-P2-E2` · Pareo

- **Fácil (5–9 años):**

  - `prompt`: Une cada objeto con lo que hacía Aarón para prepararse.

  - `solution`: 3 parejas: Vasija con agua ↔ Lavarse manos y pies | Túnica blanca ↔ Mostrar humildad | Mitra blanca ↔ Pensamientos puros.

  - `hint`: El agua sirve para limpiar, y la mitra va en la cabeza.

  - `explanation`: ¡Genial! Aarón se preparaba con cuidado porque iba a entrar a la presencia de Dios.

- **Difícil (10–14 años):**

  - `prompt`: Une cada prenda o gesto de Aarón con su significado espiritual.

  - `solution`: 4 parejas: Túnica blanca de lino ↔ Bondad y humildad | Cinturón de lino ↔ Firmeza y obediencia | Mitra blanca ↔ Pensamientos puros | Ropas sencillas sin joyas ↔ Representar a Jesús con humildad.

  - `hint`: El cinturón sostiene con firmeza; la túnica blanca refleja humildad.

  - `explanation`: ¡Excelente! Para Dios lo más importante es un corazón humilde y consagrado.

#### `N1-P2-E3` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Cuántas veces al año entraba el Sumo Sacerdote al Lugar Santísimo?

  - `solution`: Opciones (2): Solo una vez al año [CORRECTA] | Todos los días.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Entraba solo una vez al año, en el Día de la Expiación.

- **Difícil (10–14 años):**

  - `prompt`: ¿A quién representaba el Sumo Sacerdote Aarón con su servicio en el Lugar Santísimo?

  - `solution`: Opciones (3): Al rey de Israel | A Jesús, nuestro verdadero Sumo Sacerdote [CORRECTA] | A los ángeles del cielo.

  - `hint`: Es el único que dio su propia vida para ofrecernos perdón y salvación.

  - `explanation`: ¡Exacto! El servicio de Aarón era una señal que apuntaba a Jesús y su sacrificio por nosotros.


### Punto 3 · Los Querubines sobre el Arca

#### `N1-P3-E1` · Encuentra en la escena

- **Fácil (5–9 años):**

  - `prompt`: Toca los 2 querubines de oro sobre el Arca del Pacto.

  - `solution`: 2 objetivos sobre arca-ilustracion.webp: Querubín izquierdo y querubín derecho.

  - `hint`: Mira arriba de la tapa dorada del cofre: son los dos ángeles con alas extendidas.

  - `explanation`: ¡Los encontraste! Los querubines eran símbolos de los ángeles que rodean el trono de Dios.

- **Difícil (10–14 años):**

  - `prompt`: Encuentra en la ilustración del Arca: los 2 querubines, el Propiciatorio y los varales para cargarla.

  - `solution`: 4 objetivos sobre arca-ilustracion.webp: Querubín izquierdo, querubín derecho, Propiciatorio (tapa) y varales laterales.

  - `hint`: Los varales son las barras largas a los lados, y el Propiciatorio es la tapa entre los ángeles.

  - `explanation`: ¡Muy bien! Cada detalle del Arca estaba diseñado con propósito y reverencia.

#### `N1-P3-E2` · Encuentra las diferencias

- **Fácil (5–9 años):**

  - `prompt`: Encuentra las 3 diferencias en la ilustración del ángel.

  - `solution`: 3 diferencias grandes (inspirado en cuadernillo pág. 77): cuello de la túnica, franjas de las mangas y anillos de la trompeta.

  - `hint`: Observa con calma la ropa del ángel y su trompeta.

  - `explanation`: ¡Buen ojo de explorador! Así como prestaste atención a cada detalle, los ángeles adoran a Dios con atención.

- **Difícil (10–14 años):**

  - `prompt`: Encuentra las 5 diferencias entre las dos ilustraciones del ángel.

  - `solution`: 5 diferencias sutiles (cuadernillo pág. 77): cuello de la túnica, franjas de las mangas, anillos de la trompeta, listón a la espalda y viento junto a las nubes de la izquierda.

  - `hint`: Revisa la ropa del ángel, su trompeta, lo que ondea a su espalda y el viento entre las nubes.

  - `explanation`: ¡Increíble! En el cielo los ángeles adoran a Dios diciendo: ¡Santo, Santo, Santo!

#### `N1-P3-E3` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Hacia dónde miraban los rostros de los querubines?

  - `solution`: Opciones (2; imagen opcional): Hacia el centro, donde brillaba la gloria de Dios [CORRECTA] | Hacia afuera, mirando al pueblo.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Ellos fijaban su mirada en Dios y nos enseñan a no distraernos al adorar.

- **Difícil (10–14 años):**

  - `prompt`: Los querubines no pronunciaban palabras, pero su silencio era adoración. ¿Qué nos enseña esto?

  - `solution`: Opciones (3): Que nunca debemos cantar en la iglesia | Que la reverencia también se expresa con actitudes, silencio y respeto [CORRECTA] | Que solo los ángeles pueden adorar a Dios.

  - `hint`: Piensa en cómo mostramos respeto al orar o escuchar la Palabra de Dios.

  - `explanation`: ¡Muy bien! La reverencia no es solo hablar, sino honrar a Dios con el corazón, la postura y el respeto.


### Punto 4 · Reverencia en acción

#### `N1-P4-E1` · Elige todas las que encajan

- **Fácil (5–9 años):**

  - `prompt`: Elige las 2 acciones que muestran reverencia en la iglesia.

  - `solution`: 4 tarjetas: Orar en silencio [CORRECTA] | Escuchar la Biblia con atención [CORRECTA] | Jugar con el celular | Gritar y correr en el templo.

  - `hint`: Busca las dos acciones tranquilas y respetuosas hacia Dios.

  - `explanation`: ¡Excelente! Cuando oras con respeto y escuchas con atención, muestras reverencia.

- **Difícil (10–14 años):**

  - `prompt`: Selecciona todo lo que debemos cuidar porque es sagrado o nos acerca a Dios.

  - `solution`: 6 tarjetas: Nuestro cuerpo y nuestra mente [CORRECTA] | El momento de la oración [CORRECTA] | La lectura de la Biblia [CORRECTA] | La casa de Dios [CORRECTA] | Las distracciones del celular | Los cuchicheos y risas en el culto.

  - `hint`: Recuerda que Dios quiere morar en ti y que los momentos de culto son preciosos para Él.

  - `explanation`: ¡Muy bien! Cuando cuidamos lo sagrado con amor, nuestro corazón se convierte en un pequeño santuario.

#### `N1-P4-E2` · ¿Qué harías tú?

- **Fácil (5–9 años):**

  - `prompt`: Empieza la oración en la iglesia, pero un amigo te hace gestos para que te rías. ¿Qué harías tú?

  - `solution`: Opciones (2 con imagen): Cierro mis ojos, guardo silencio y oro con respeto [CORRECTA] | Me río fuerte y empiezo a jugar con él.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Gran decisión! Guardar silencio y orar con respeto es una forma hermosa de adorar a Dios.

- **Difícil (10–14 años):**

  - `prompt`: Mientras lees la Biblia o escuchas la historia en la iglesia, te llegan mensajes y videojuegos al celular. ¿Qué harías tú?

  - `solution`: Opciones (3): Pongo el celular en silencio y enfoco mi atención en Dios [CORRECTA] | Lo reviso a escondidas mientras finjo que escucho | Le muestro el juego a quien está a mi lado.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Excelente! La reverencia es callar las distracciones afuera y adentro para escuchar la voz de Dios.

#### `N1-P4-E3` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa lo que cantan los ángeles en el cielo (Isaías 6:3): «Santo, Santo, ___».

  - `solution`: Opciones (2): Santo [CORRECTA] | Fuerte.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Cada vez que somos reverentes aquí, entrenamos nuestro corazón para adorar en el cielo.

- **Difícil (10–14 años):**

  - `prompt`: Completa el versículo de reverencia: «Estad ___, y conoced que Yo soy Dios».

  - `solution`: Opciones (3): quietos [CORRECTA] | rápidos | distraídos.

  - `hint`: Habla de guardar calma y silencio delante del Señor.

  - `explanation`: ¡Correcto! En la calma y la reverencia podemos escuchar mejor la voz de Dios.


### Punto 5 · El tesoro de El Campamento Base

#### `N1-P5-E1` · Ordena la palabra

- **Fácil (5–9 años):**

  - `prompt`: Ordena las letras para formar el nombre del Cofre del Tesoro.

  - `solution`: Palabra (4 letras): ARCA

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Lo lograste! El Arca del Pacto guardaba los tesoros más preciosos de Dios.

- **Difícil (10–14 años):**

  - `prompt`: Ordena las letras para formar el lugar sagrado donde el pueblo adoraba con reverencia.

  - `solution`: Palabra (6 letras, ≤ 8): TEMPLO

  - `hint`: Empieza con T y es la casa de adoración a Dios.

  - `explanation`: ¡Excelente! En el templo mostramos reverencia porque estamos en la presencia de Dios.

#### `N1-P5-E2` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa el lema del día: «Donde hay reverencia, allí habita ___».

  - `solution`: Opciones (2): Dios [CORRECTA] | el ruido.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Exacto! Donde hay reverencia, allí habita Dios.

- **Difícil (10–14 años):**

  - `prompt`: Completa el lema del día: «Donde hay ___, allí habita Dios».

  - `solution`: Opciones (3): reverencia [CORRECTA] | prisa | distracción.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Muy bien! La reverencia convierte nuestro corazón en un pequeño santuario para el Señor.

#### `N1-P5-E3` · Arma la escena (Reto final del Nivel 1)

- **Fácil (5–9 años):**

  - `prompt`: Coloca la tapa y los dos querubines sobre la base del Arca del Pacto.

  - `solution`: 3 piezas sobre arca-base.webp: arca-tapa.webp, querubin-izquierdo.webp, querubin-derecho.webp.

  - `hint`: Primero pon la tapa dorada arriba de la caja y luego un querubín en cada extremo.

  - `explanation`: ¡Maravilloso! Ya armaste el Arca con los querubines y ganaste el Sello de Reverencia en El Campamento Base.

- **Difícil (10–14 años):**

  - `prompt`: Arma el Arca del Pacto colocando solo las piezas que pertenecen a su parte externa.

  - `solution`: 4 piezas (3 válidas + 1 distractor, ej. candelabro): arca-tapa.webp, querubin-izquierdo.webp, querubin-derecho.webp.

  - `hint`: Recuerda que sobre la caja solo van el Propiciatorio y los dos querubines mirando hacia el centro.

  - `explanation`: ¡Misión cumplida! Completaste El Campamento Base y guardaste el Sello de Reverencia en tu cuaderno.


---

## Nivel 2 · El Valle de las Aguas
*Tema: El Propiciatorio | Valor: Perdón | Texto base: Éxodo 25:21–22; Hebreos 4:16 | Recompensa: Sello 2 — Perdón (Tapa dorada)*


### Punto 1 · La tapa de oro del Arca

#### `N2-P1-E1` · ¿Quién o qué es?

- **Fácil (5–9 años):**

  - `prompt`: Soy la tapa de oro sobre el Arca donde Dios hablaba y mostraba su perdón. ¿Qué soy?

  - `solution`: Opciones (2 con imagen): El Propiciatorio [CORRECTA] | Una mesa común.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Exacto! El Propiciatorio era la cubierta dorada del Arca, el lugar donde Dios se encontraba con su pueblo para perdonar.

- **Difícil (10–14 años):**

  - `prompt`: Soy el día más solemne del año en que el Sumo Sacerdote entraba al Lugar Santísimo para pedir perdón por el pueblo. ¿Qué soy?

  - `solution`: Opciones (3 con imagen): El Día de la Expiación [CORRECTA] | El Día de la Cosecha | El Día de las Trompetas.

  - `hint`: También se le conocía como el gran día del perdón.

  - `explanation`: ¡Muy bien! En el Día de la Expiación, el Sumo Sacerdote entraba ante el Propiciatorio representando el perdón de Dios.

#### `N2-P1-E2` · Encuentra las diferencias

- **Fácil (5–9 años):**

  - `prompt`: Encuentra las 3 diferencias en la escena del sacerdote junto al Arca.

  - `solution`: 3 diferencias grandes (inspirado en cuadernillo pág. 79): faja del sacerdote, borla de la cortina derecha y flecos de la alfombra.

  - `hint`: Fíjate bien en la ropa del sacerdote, en la cortina y en el borde de la alfombra.

  - `explanation`: ¡Gran vista de explorador! El sacerdote se acercaba al Arca con mucho cuidado y respeto.

- **Difícil (10–14 años):**

  - `prompt`: Encuentra las 5 diferencias entre las dos escenas del sacerdote y el Arca.

  - `solution`: 5 diferencias sutiles (cuadernillo pág. 79): cola del turbante, faja del sacerdote, borla de la cortina derecha, borla de la cortina izquierda y flecos de la alfombra.

  - `hint`: Revisa el turbante y la cintura del sacerdote, las dos cortinas y el borde de la alfombra.

  - `explanation`: ¡Excelente atención! Cada detalle del Santuario nos recuerda cuánto cuida Dios nuestra relación con Él.

#### `N2-P1-E3` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa la promesa de Dios (Éxodo 25:22): «Allí me presentaré y te hablaré desde el ___».

  - `solution`: Opciones (2): Propiciatorio [CORRECTA] | camino.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Desde el Propiciatorio Dios hablaba con su pueblo con amor y misericordia.

- **Difícil (10–14 años):**

  - `prompt`: Completa Éxodo 25:22: «Allí me presentaré y te hablaré desde el Propiciatorio, entre los dos ___ que están en el arca».

  - `solution`: Opciones (3): querubines [CORRECTA] | sacerdotes | altares.

  - `hint`: Son los dos seres dorados con alas extendidas sobre la tapa.

  - `explanation`: ¡Exacto! Entre los dos querubines, sobre el Propiciatorio, brillaba la presencia perdonadora de Dios.


### Punto 2 · El Día del Perdón

#### `N2-P2-E1` · Ordena la historia

- **Fácil (5–9 años):**

  - `prompt`: Ordena lo que hacía el Sumo Sacerdote Aarón en el Día del Perdón.

  - `solution`: 3 viñetas: 1. Se lava y ora pidiendo limpieza → 2. Lleva la sangre del cordero sin mancha → 3. Rocía la sangre sobre el Propiciatorio.

  - `hint`: Primero debía limpiarse y orar antes de acercarse al Propiciatorio.

  - `explanation`: ¡Muy bien! Cada gota sobre el Propiciatorio recordaba que Dios quiere perdonar.

- **Difícil (10–14 años):**

  - `prompt`: Ordena la secuencia que explica el significado del Día de la Expiación.

  - `solution`: 4 viñetas: 1. El pecado separa al ser humano de Dios → 2. Un cordero sin mancha toma el lugar del culpable → 3. El sacerdote rocía la sangre sobre el Propiciatorio → 4. Dios perdona y abre un camino para volver a Él.

  - `hint`: Empieza por el problema que separa al hombre de Dios y termina con la restauración.

  - `explanation`: ¡Excelente! El sacrificio mostraba que el pecado es serio, pero el amor de Dios abre el camino de regreso.

#### `N2-P2-E2` · Pareo

- **Fácil (5–9 años):**

  - `prompt`: Une cada palabra del Santuario con su significado.

  - `solution`: 3 parejas: Propiciatorio ↔ Tapa del Arca | Sangre del cordero ↔ Símbolo del perdón | Levitas ↔ Ayudantes del templo.

  - `hint`: El Propiciatorio cubría el Arca, y los levitas ayudaban a cuidar el templo.

  - `explanation`: ¡Genial! Ya conoces el significado de los símbolos más importantes del Día del Perdón.

- **Difícil (10–14 años):**

  - `prompt`: Relaciona cada término bíblico con su explicación correcta.

  - `solution`: 4 parejas (cuadernillo pág. 79): Propiciatorio ↔ Cubierta del Arca donde Dios perdona | Expiación ↔ Día en que el Sumo Sacerdote entraba al Lugar Santísimo | Sangre ↔ Señal de que alguien inocente tomó el lugar del culpable | Levitas ↔ Ayudantes del templo que cuidaban lo de Dios.

  - `hint`: Recuerda que la Expiación era el día especial una vez al año.

  - `explanation`: ¡Perfecto! Cada símbolo del Santuario apuntaba al plan de salvación de Jesús.

#### `N2-P2-E3` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Por qué hoy ya no ofrecemos animales en el Santuario para pedir perdón?

  - `solution`: Opciones (2; imagen opcional): Porque Jesús dio su propia vida por nosotros [CORRECTA] | Porque ya no existen ovejas.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Jesús, el Hijo de Dios, entregó su vida una sola vez y para siempre por nosotros.

- **Difícil (10–14 años):**

  - `prompt`: ¿Qué nos enseña el hecho de que el Propiciatorio cubría las Tablas de la Ley dentro del Arca?

  - `solution`: Opciones (3): Que Dios borró su Ley para siempre | Que Dios no borra su Ley, sino que cubre nuestros pecados con misericordia [CORRECTA] | Que obedecer ya no es importante.

  - `hint`: Piensa en cómo la justicia y la misericordia se abrazan en el Propiciatorio.

  - `explanation`: ¡Acertaste! Dios no dice que hacer lo malo esté bien, pero nos cubre con su gracia y nos ayuda a ser transformados.


### Punto 3 · Jesús, nuestro Intercesor

#### `N2-P3-E1` · ¿Quién o qué es?

- **Fácil (5–9 años):**

  - `prompt`: Dio su vida por nosotros en la cruz y hoy es nuestro mejor amigo y Sumo Sacerdote en el cielo. ¿Quién es?

  - `solution`: Opciones (2 con retrato): Jesús [CORRECTA] | Un rey terrenal.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Jesús intercede por nosotros ante el Padre y siempre nos espera con los brazos abiertos.

- **Difícil (10–14 años):**

  - `prompt`: En nuestra clase sirvieron para recordar que, así como protegen nuestros ojos del brillo del sol, Jesús intercede para acercarnos a Dios sin miedo. ¿Qué somos?

  - `solution`: Opciones (3 con imagen): Las Gafas del Perdón [CORRECTA] | La brújula del mapa | La lupa de exploración.

  - `hint`: Es un accesorio que se coloca delante de los ojos para poder ver la luz sin dañarse.

  - `explanation`: ¡Muy bien! Jesús es el único intercesor que nos presenta confiadamente delante del Padre.

#### `N2-P3-E2` · Elige todas las que encajan

- **Fácil (5–9 años):**

  - `prompt`: Elige los 3 regalos verdaderos que Dios nos ofrece en el Propiciatorio.

  - `solution`: 6 tarjetas (cuadernillo pág. 77): Paz [CORRECTA] | Perdón [CORRECTA] | Amor [CORRECTA] | Enojo | Castigo | Miedo.

  - `hint`: Descarta los sentimientos que nos asustan o lastiman; busca los regalos de Dios.

  - `explanation`: ¡Excelente! En Jesús recibimos paz, perdón y amor, nunca miedo ni rechazo.

- **Difícil (10–14 años):**

  - `prompt`: Selecciona las 3 afirmaciones verdaderas sobre el perdón de Dios.

  - `solution`: 5 tarjetas: Es un regalo que Jesús ya pagó [CORRECTA] | Dios nos da una nueva oportunidad cuando fallamos [CORRECTA] | Nos permite acercarnos a Dios con confianza [CORRECTA] | Solo lo ganamos si nunca cometemos errores | Significa que hacer lo malo no importa.

  - `hint`: Recuerda que el perdón es un regalo de gracia, no algo que ganamos por ser perfectos.

  - `explanation`: ¡Muy bien! El perdón es gratuito para nosotros porque Jesús ya pagó el precio con su vida.

#### `N2-P3-E3` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Cómo recibimos el perdón de Dios?

  - `solution`: Opciones (2; imagen opcional): Como un regalo, pidiéndolo con sinceridad a Jesús [CORRECTA] | Comprándolo con monedas de oro.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Exacto! No lo compramos ni lo ganamos: Dios nos lo regala porque nos ama.

- **Difícil (10–14 años):**

  - `prompt`: En la analogía de Las Gafas del Perdón, ¿por qué se compara la presencia de Dios con el sol?

  - `solution`: Opciones (3): Porque está demasiado lejos para escucharnos | Porque es tan santa y brillante que necesitamos a Jesús como intercesor para acercarnos [CORRECTA] | Porque solo podemos orar cuando es de día.

  - `hint`: Recuerda por qué no podemos mirar al sol directamente sin protección.

  - `explanation`: ¡Brillante! A través de Jesús podemos disfrutar de la presencia, el amor y el perdón de Dios sin temor.


### Punto 4 · El Tribunal de Misericordia

#### `N2-P4-E1` · ¿Qué harías tú?

- **Fácil (5–9 años):**

  - `prompt`: Sin querer dañaste el dibujo favorito de un amigo. ¿Qué harías tú?

  - `solution`: Opciones (2 con imagen): Le pido perdón con sinceridad y le ayudo a repararlo [CORRECTA] | Lo escondo y digo que no fui yo.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Hermosa decisión! Pedir perdón y ayudar a reparar el daño refleja el amor de Jesús.

- **Difícil (10–14 años):**

  - `prompt`: Tomaste algo sin permiso en el salón y ahora te sientes culpable. ¿Qué harías tú?

  - `solution`: Opciones (3): Pido perdón a Dios y a mi compañero, y devuelvo lo que tomé [CORRECTA] | Lo devuelvo a escondidas sin decir nada | Me lo quedo porque nadie se dio cuenta.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Valiente elección! Reconocer el error, pedir perdón y devolverlo trae paz verdadera al corazón.

#### `N2-P4-E2` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: En el Tribunal de Misericordia, cuando alguien se arrepiente de un error, ¿qué dice Jesús?

  - `solution`: Opciones (2; imagen opcional): «Yo ya pagué por ese error, perdónalo» [CORRECTA] | «Que se arregle solo».

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Jesús defiende a quien se arrepiente porque ya pagó por nuestros pecados.

- **Difícil (10–14 años):**

  - `prompt`: En la dinámica de El Tribunal de Misericordia, ¿qué papel cumple Jesús entre el Juez (Dios) y quien cometió una falta?

  - `solution`: Opciones (3): El Mediador que ya pagó por el error y aboga por quien se arrepiente [CORRECTA] | El testigo que señala todas las faltas | El guardia que impide entrar.

  - `hint`: Recuerda el título que recibe Jesús cuando intercede por nosotros ante el Padre.

  - `explanation`: ¡Exacto! Jesús es nuestro Mediador; gracias a Él podemos acercarnos confiadamente al trono de la gracia (Hebreos 4:16).

#### `N2-P4-E3` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa la enseñanza del día: «Cuando le digo a Jesús 'Perdóname', Él me cubre con su ___».

  - `solution`: Opciones (2): amor [CORRECTA] | enojo.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Dios sonríe cuando volvemos a Él y nos cubre con su amor.

- **Difícil (10–14 años):**

  - `prompt`: Completa la conclusión del Tribunal de Misericordia: «El perdón no dice 'no pasó nada', sino 'alguien ya ___ por ti'».

  - `solution`: Opciones (3): pagó [CORRECTA] | olvidó | dudó.

  - `hint`: Piensa en el sacrificio real que Jesús hizo en la cruz en nuestro lugar.

  - `explanation`: ¡Muy bien! El perdón no ignora el pecado, sino que nos restaura porque Jesús ya pagó por nosotros.


### Punto 5 · El tesoro de El Valle de las Aguas

#### `N2-P5-E1` · Ordena la palabra

- **Fácil (5–9 años):**

  - `prompt`: Ordena las letras para formar uno de los regalos que Dios nos da al perdonarnos.

  - `solution`: Palabra (3 letras): PAZ

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Lo lograste! Cuando recibimos el perdón de Jesús, nuestro corazón se llena de paz.

- **Difícil (10–14 años):**

  - `prompt`: Ordena las letras para formar el valor principal que descubrimos en el Propiciatorio.

  - `solution`: Palabra (6 letras, ≤ 8): PERDÓN

  - `hint`: Empieza con P y lleva tilde en la O.

  - `explanation`: ¡Excelente! El Propiciatorio es el símbolo eterno del perdón y la misericordia de Dios.

#### `N2-P5-E2` · Encuentra en la escena

- **Fácil (5–9 años):**

  - `prompt`: Toca el Propiciatorio (la tapa dorada) y la luz brillante de Dios entre los querubines.

  - `solution`: 2 objetivos sobre la ilustración del Arca iluminada: la tapa dorada y el resplandor central.

  - `hint`: Busca la cubierta de oro y el brillo justo en medio de las alas.

  - `explanation`: ¡Los encontraste! En medio de los querubines brillaba la presencia llena de gracia de Dios.

- **Difícil (10–14 años):**

  - `prompt`: En esta escena «Mal acomodada», toca los 3 objetos que NO deberían estar afuera del Arca.

  - `solution`: 3 objetivos (inspirado en cuadernillo pág. 79): la vasija de maná en el suelo, la vara apoyada afuera y el candelabro junto al Arca.

  - `hint`: Fíjate en los objetos que rodean la base y los costados del Arca.

  - `explanation`: ¡Muy bien! El candelabro iba en el Lugar Santo, mientras que la vara y el maná se guardaban dentro del Arca.

#### `N2-P5-E3` · Arma la escena (Reto final del Nivel 2)

- **Fácil (5–9 años):**

  - `prompt`: Arma el Propiciatorio colocando el borde dorado en la tapa y los dos querubines enfrentados.

  - `solution`: 3 piezas sobre la tapa del Arca: tira decorativa dorada, querubín izquierdo y querubín derecho.

  - `hint`: Coloca primero el borde dorado y luego un querubín a cada lado mirando hacia el centro.

  - `explanation`: ¡Maravilloso! Completaste El Valle de las Aguas y ganaste el Sello de Perdón para tu cuaderno.

- **Difícil (10–14 años):**

  - `prompt`: Completa el Propiciatorio colocando solo las 4 piezas correctas y dejando fuera la que no pertenece.

  - `solution`: 5 piezas (4 válidas + 1 distractor, ej. vasija de barro): borde decorativo, querubín izquierdo, querubín derecho y resplandor de la presencia divina.

  - `hint`: Recuerda que la luz de Dios brillaba justo en el centro, entre las alas de los querubines.

  - `explanation`: ¡Misión cumplida! Descubriste el Propiciatorio, obtuviste el Sello de Perdón y desbloqueaste el camino hacia La Cumbre de Piedra.


---

## Nivel 3 · La Cumbre de Piedra
*Tema: Las Tablas de la Ley | Valor: Amor y Respeto | Texto base: Éxodo 20:1–17; Juan 14:15 | Recompensa: Sello 3 — Amor y Respeto (Dos tablas)*


### Punto 1 · El Monte Sinaí

#### `N3-P1-E1` · ¿Quién o qué es?

- **Fácil (5–9 años):**

  - `prompt`: Subí al Monte Sinaí y recibí de Dios las dos Tablas de la Ley. ¿Quién soy?

  - `solution`: Opciones (2 con retrato): Moisés [CORRECTA] | Un pastor de ovejas cualquiera.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Muy bien! Moisés subió al Monte Sinaí y recibió las Tablas escritas por el propio dedo de Dios.

- **Difícil (10–14 años):**

  - `prompt`: Soy el monte sagrado que se cubrió de nube espesa, relámpagos y fuego cuando Dios proclamó sus Diez Mandamientos. ¿Qué soy?

  - `solution`: Opciones (3 con imagen): El Monte Sinaí [CORRECTA] | El Monte de los Olivos | El Monte Carmelo.

  - `hint`: Su nombre aparece en Éxodo 19 cuando el pueblo acampó al pie de la montaña.

  - `explanation`: ¡Exacto! En el Monte Sinaí Dios preparó una escena de gran majestad para mostrar que su Ley es santa y eterna.

#### `N3-P1-E2` · Ordena la historia

- **Fácil (5–9 años):**

  - `prompt`: Ordena lo que pasó en el Monte Sinaí cuando Dios entregó su Ley.

  - `solution`: 3 viñetas: 1. El pueblo lava sus ropas y se prepara → 2. Nube, truenos y trompeta cubren el monte → 3. Moisés recibe las dos Tablas de la Ley.

  - `hint`: Primero el pueblo debía prepararse antes de que Dios descendiera al monte.

  - `explanation`: ¡Excelente! Dios quiso que ese día fuera inolvidable para que su pueblo amara y respetara su Ley.

- **Difícil (10–14 años):**

  - `prompt`: Ordena cronológicamente los acontecimientos de la entrega de los Diez Mandamientos.

  - `solution`: 4 viñetas: 1. El pueblo se prepara por dos días y Moisés pone una barrera → 2. Al tercer día el monte humea con nube, fuego y trompeta → 3. Todo queda en silencio y Dios habla desde la nube → 4. Moisés recibe las Tablas de piedra escritas por Dios.

  - `hint`: Antes de que Dios hablara con voz clara, los truenos y la trompeta cesaron.

  - `explanation`: ¡Muy bien! Dios reveló así la santidad, importancia y permanencia de su Ley de amor.

#### `N3-P1-E3` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Por qué nos dio Dios los Diez Mandamientos?

  - `solution`: Opciones (2; imagen opcional): Porque nos ama y quiere protegernos [CORRECTA] | Para asustarnos y quitarnos la alegría.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Los mandamientos son un cerco de amor protector que nos ayuda a vivir felices y en paz.

- **Difícil (10–14 años):**

  - `prompt`: En la clase aprendimos que en hebreo la palabra «Mandamiento» significa...

  - `solution`: Opciones (3): Orden de alguien importante [CORRECTA] | Regla temporal del desierto | Consejo opcional.

  - `hint`: Piensa en quién escribió las tablas con su propio dedo: el Rey del Cielo.

  - `explanation`: ¡Acertaste! Son las instrucciones del Rey del Cielo que reflejan su carácter de amor.


### Punto 2 · Dos tablas, diez tesoros

#### `N3-P2-E1` · Cuenta y reparte

- **Fácil (5–9 años):**

  - `prompt`: Los Diez Mandamientos se dividen en dos tablas. Coloca los 4 mandamientos de amor a Dios en la primera tabla.

  - `solution`: 1 tabla/canasta: añadir exactamente 4 fichas de mandamientos.

  - `hint`: Cuenta del 1 al 4: los cuatro primeros nos enseñan cómo amar y respetar a Dios.

  - `explanation`: ¡Genial! Los primeros 4 mandamientos nos enseñan a poner a Dios primero, adorarlo solo a Él, respetar su nombre y guardar el sábado.

- **Difícil (10–14 años):**

  - `prompt`: Reparte los Diez Mandamientos en las dos tablas: los de amor a Dios en la Tabla 1 y los de amor al prójimo en la Tabla 2.

  - `solution`: 2 tablas/canastas: Tabla 1 = 4 fichas (amor a Dios) y Tabla 2 = 6 fichas (amor al prójimo).

  - `hint`: Recuerda que en total suman 10: cuatro van en la primera tabla y el resto en la segunda.

  - `explanation`: ¡Perfecto! Cuatro mandamientos guían nuestra relación con Dios y seis nuestra relación con los demás.

#### `N3-P2-E2` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Cómo ayudaron las reglas en el fútbol y en las carreras de autos?

  - `solution`: Opciones (2; imagen opcional): Para jugar limpio, con respeto y seguridad [CORRECTA] | Para que nadie pudiera jugar.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Así como las reglas en los deportes nos protegen, la Ley de Dios es un cerco protector para nuestra vida.

- **Difícil (10–14 años):**

  - `prompt`: En las carreras de autos, ¿qué indica la regla de la bandera blanca que mencionamos en clase?

  - `solution`: Opciones (3): «¡No adelantes!» para cuidar la vida de todos [CORRECTA] | «¡Acelera al máximo!» para ganar rápido | «¡Detén el motor!» porque terminó la carrera.

  - `hint`: Es una regla de respeto y seguridad que a veces cuesta seguir por querer ganar a toda costa.

  - `explanation`: ¡Excelente! Respetar las reglas de Dios siempre cuida nuestra vida y la de quienes nos rodean.

#### `N3-P2-E3` · Elige todas las que encajan

- **Fácil (5–9 años):**

  - `prompt`: Elige las 2 acciones que honran el 4.º mandamiento (santificar el día sábado).

  - `solution`: 4 tarjetas: Orar, cantar y aprender de Jesús [CORRECTA] | Visitar y ayudar a un enfermo [CORRECTA] | Hacer tareas del colegio | Ir de compras al centro comercial.

  - `hint`: Busca las dos actividades especiales para compartir con Dios y hacer el bien.

  - `explanation`: ¡Muy bien! El sábado es un día especial para estar con Dios, descansar y ayudar a otros.

- **Difícil (10–14 años):**

  - `prompt`: Selecciona los 3 mandamientos que pertenecen a la Primera Tabla (cómo amar y respetar a Dios).

  - `solution`: 6 tarjetas: No tendrás otros dioses [CORRECTA] | No te harás imágenes [CORRECTA] | Acuérdate de santificar el sábado [CORRECTA] | Honra a tu padre y a tu madre | No hurtarás | No codiciarás.

  - `hint`: Piensa en los mandamientos que tratan directamente de nuestra adoración a Dios.

  - `explanation`: ¡Excelente! Los primeros cuatro mandamientos protegen nuestra relación de amor con Dios.


### Punto 3 · Mandamientos en acción

#### `N3-P3-E1` · Pareo

- **Fácil (5–9 años):**

  - `prompt`: Une cada acción con el mandamiento que enseña.

  - `solution`: 3 parejas: Obedecer y ayudar a papá y mamá ↔ Honra a tus padres | Devolver algo encontrado ↔ No hurtarás | Decir siempre la verdad ↔ No mentirás.

  - `hint`: Devolver lo que no es tuyo tiene que ver con respetar lo ajeno.

  - `explanation`: ¡Genial! Obedecer los mandamientos es la mejor manera de mostrar amor cada día.

- **Difícil (10–14 años):**

  - `prompt`: Relaciona cada situación cotidiana (tabla de Mandamientos en acción) con el mandamiento que aplica.

  - `solution`: 4 parejas: Tu amigo te pide mentir para cubrirlo ↔ No levantarás falso testimonio | Alguien te hace enojar y quieres gritarle ↔ No matarás (respeto a la vida) | Sientes envidia por el juguete de otro ↔ No codiciarás | Alguien usa el nombre de Dios como broma ↔ No tomarás el nombre de Dios en vano.

  - `hint`: Respetar la vida también incluye cuidar nuestras palabras y responder con calma.

  - `explanation`: ¡Perfecto! Cada mandamiento nos guía en decisiones concretas de la casa, la escuela y la iglesia.

#### `N3-P3-E2` · ¿Qué harías tú?

- **Fácil (5–9 años):**

  - `prompt`: Estás jugando a tu juego favorito y tu mamá te pide ayuda para recoger la mesa. ¿Qué harías tú?

  - `solution`: Opciones (2 con imagen): Dejo el juego y ayudo a mi mamá con alegría [CORRECTA] | Me enojo y sigo jugando sin hacerle caso.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Gran decisión! Ayudar con alegría y respeto es una forma hermosa de honrar a tus padres.

- **Difícil (10–14 años):**

  - `prompt`: Un amigo te pide que digas una mentira a la maestra para cubrir un error que él cometió. ¿Qué harías tú?

  - `solution`: Opciones (3): Digo la verdad con respeto y animo a mi amigo a ser sincero [CORRECTA] | Digo la mentira para que no se enoje conmigo | Invento una historia exagerada para distraer a la maestra.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Valiente elección! Decir la verdad con respeto y amor honra a Dios y protege la amistad verdadera.

#### `N3-P3-E3` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: Semáforo de decisiones: «Ves una figura que todos tocan para 'tener suerte' y decides recordar que solo Dios tiene poder». ¿Luz verde o luz roja?

  - `solution`: Opciones (2 con imagen de semáforo): Luz verde — Obedece a Dios [CORRECTA] | Luz roja — No obedece.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Luz verde! Adoramos a Dios con el corazón, no a objetos ni figuras.

- **Difícil (10–14 años):**

  - `prompt`: Verdadero o Falso (cuadernillo pág. 80): «Robar está mal... excepto si es algo pequeño o que tú necesitas».

  - `solution`: Opciones (2): Falso [CORRECTA] | Verdadero.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto, es Falso! Respetar lo que no es nuestro aplica siempre, sin importar el tamaño.


### Punto 4 · Vivir la Ley con amor

#### `N3-P4-E1` · ¿Qué harías tú?

- **Fácil (5–9 años):**

  - `prompt`: Encuentras un lápiz muy bonito en el salón que no es tuyo. ¿Qué harías tú?

  - `solution`: Opciones (2 con imagen): Lo devuelvo o se lo entrego a la maestra [CORRECTA] | Lo guardo en mi mochila rápido.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Muy bien! Devolver lo que encuentras demuestra respeto por lo ajeno y amor a Dios.

- **Difícil (10–14 años):**

  - `prompt`: Es sábado por la tarde y unos compañeros te invitan a ver una película secular que no honra a Dios. ¿Qué harías tú?

  - `solution`: Opciones (3): Agradezco la invitación y elijo actividades que honren a Dios en sábado [CORRECTA] | Voy solo un ratito para que no se burlen de mí | La veo en silencio pensando que así no importa.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Excelente decisión! El sábado es un regalo especial para disfrutar con Dios y hacer el bien.

#### `N3-P4-E2` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa la frase de Jesús (Juan 14:15): «Si me amáis, guardad mis ___».

  - `solution`: Opciones (2): mandamientos [CORRECTA] | juguetes.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Exacto! Obedecer a Dios es nuestra manera de decirle: «Te amo, Padre».

- **Difícil (10–14 años):**

  - `prompt`: Completa la reflexión final del Día 3: «La Ley de Dios es amor ___, quiero obedecerla y guardarla en mi corazón».

  - `solution`: Opciones (3): protector [CORRECTA] | imposible | antiguo.

  - `hint`: Recuerda la imagen del cerco que nos cuida para vivir felices y en paz.

  - `explanation`: ¡Muy bien! La Ley de Dios nos protege y refleja el carácter lleno de amor del Creador.

#### `N3-P4-E3` · Encuentra en la escena

- **Fácil (5–9 años):**

  - `prompt`: En esta escena del salón, toca las 2 acciones donde los niños están cumpliendo los mandamientos.

  - `solution`: 2 objetivos en ilustración de salón: niño devolviendo un objeto a su compañero y niña ayudando a recoger libros.

  - `hint`: Busca a los niños que están ayudando con alegría y respetando lo ajeno.

  - `explanation`: ¡Los encontraste! Cuando actuamos con amor y respeto, ponemos los mandamientos en acción.

- **Difícil (10–14 años):**

  - `prompt`: En esta escena del Monte Sinaí, encuentra los 3 elementos que anunció la Biblia: la nube espesa, el fuego y la barrera al pie del monte.

  - `solution`: 3 objetivos en ilustración del Monte Sinaí: nube espesa en la cima, fuego/relámpago y barrera de piedras/estacas en la base.

  - `hint`: Observa desde la cima del monte hasta la base donde esperaba el pueblo.

  - `explanation`: ¡Excelente observación! Todo el monte mostró la majestad y santidad del Legislador.


### Punto 5 · El tesoro de La Cumbre de Piedra

#### `N3-P5-E1` · Ordena la palabra

- **Fácil (5–9 años):**

  - `prompt`: Ordena las letras para formar la razón por la que obedecemos a Dios.

  - `solution`: Palabra (4 letras): AMOR

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Lo lograste! Obedecer es vivir con amor hacia Dios y hacia nuestro prójimo.

- **Difícil (10–14 años):**

  - `prompt`: Ordena las letras para formar el segundo valor que nos enseñan las Tablas de la Ley.

  - `solution`: Palabra (7 letras, ≤ 8): RESPETO

  - `hint`: Empieza con R y termina con O; va siempre junto al amor.

  - `explanation`: ¡Excelente! Los Diez Mandamientos nos enseñan a vivir con amor y respeto.

#### `N3-P5-E2` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Con qué escribió Dios los Diez Mandamientos en las tablas de piedra?

  - `solution`: Opciones (2; imagen opcional): Con su propio dedo [CORRECTA] | Con un lápiz de madera.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Dios escribió su Ley con su propio dedo porque su palabra es eterna.

- **Difícil (10–14 años):**

  - `prompt`: ¿Por qué los Diez Mandamientos siguen vigentes hoy para toda la humanidad?

  - `solution`: Opciones (3): Porque reflejan el carácter eterno de amor de Dios y nos ayudan a vivir mejor [CORRECTA] | Porque solo eran para el pueblo de Israel en el desierto | Porque cambian cada año según las costumbres.

  - `hint`: Recuerda el canto tema: «que su ley es eterna, no puede cambiar».

  - `explanation`: ¡Exacto! La Ley de Dios es eterna porque el amor de Dios nunca cambia.

#### `N3-P5-E3` · Arma la escena (Reto final del Nivel 3)

- **Fácil (5–9 años):**

  - `prompt`: Coloca las dos Tablas de la Ley dentro del Arca del Pacto.

  - `solution`: 2 piezas dentro del cofre abierto: Tabla 1 (mandamientos I–IV) y Tabla 2 (mandamientos V–X).

  - `hint`: Pon la tabla de los cuatro primeros mandamientos a la izquierda y la de los seis restantes a la derecha.

  - `explanation`: ¡Maravilloso! Guardaste las Tablas de la Ley en el Arca y ganaste el Sello de Amor y Respeto en La Cumbre de Piedra.

- **Difícil (10–14 años):**

  - `prompt`: Coloca las dos Tablas de la Ley en orden dentro del Arca y deja fuera la pieza que no corresponde.

  - `solution`: 3 piezas (2 válidas + 1 distractor, ej. ídolo/figura de barro): Tabla I–IV a la izquierda, Tabla V–X a la derecha.

  - `hint`: Dentro del cofre solo deben entrar las dos tablas de piedra con los Diez Mandamientos.

  - `explanation`: ¡Misión cumplida! Completaste La Cumbre de Piedra y obtuviste el Sello de Amor y Respeto para tu cuaderno.


---

## Nivel 4 · El Oasis Escondido
*Tema: La Vara de Aarón | Valor: Servicio y Liderazgo | Texto base: Números 17:1–10 | Recompensa: Sello 4 — Servicio (Rama florida)*


### Punto 1 · Las doce varas

#### `N4-P1-E1` · ¿Quién o qué es?

- **Fácil (5–9 años):**

  - `prompt`: Mi nombre estaba escrito en la vara seca que floreció con flores de almendro. ¿Quién soy?

  - `solution`: Opciones (2 con retrato): Aarón [CORRECTA] | Un soldado.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Exacto! Dios hizo florecer la vara de Aarón para confirmar su llamado a servir.

- **Difícil (10–14 años):**

  - `prompt`: Fui colocada seca y sin vida frente al Arca del Testimonio y al amanecer broté con flores y frutos maduros. ¿Qué soy?

  - `solution`: Opciones (3 con imagen): La vara de Aarón [CORRECTA] | Un varal del Arca | Una rama de palmera del oasis.

  - `hint`: Llevaba escrito el nombre del líder de la tribu de Leví.

  - `explanation`: ¡Muy bien! La vara de Aarón demostró que Dios da vida y hace florecer a quienes sirven con humildad.

#### `N4-P1-E2` · Cuenta y reparte

- **Fácil (5–9 años):**

  - `prompt`: Dios pidió una vara por cada tribu. Completa la canasta colocando 6 varas para representar a la mitad de las tribus.

  - `solution`: 1 recipiente: añadir exactamente 6 varas.

  - `hint`: Cuenta despacio hasta llegar a 6 y luego pulsa Listo.

  - `explanation`: ¡Muy bien contado! En total, todas las tribus de Israel entregaron sus varas delante de Dios.

- **Difícil (10–14 años):**

  - `prompt`: Reúne las 12 varas de las tribus de Israel: coloca 11 varas en el soporte común y 1 vara (la de Leví con el nombre de Aarón) en el lugar central.

  - `solution`: 2 recipientes: Soporte común = 11 varas; Lugar central = 1 vara.

  - `hint`: En total eran 12 tribus: 11 en un lado y la tribu de Leví aparte.

  - `explanation`: ¡Excelente! Las doce varas pasaron la noche frente al Arca del Testimonio esperando la respuesta de Dios.

#### `N4-P1-E3` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Cómo decidió Dios responder a las dudas y quejas del pueblo sobre el liderazgo de Aarón?

  - `solution`: Opciones (2; imagen opcional): Con un milagro hermoso de flores y frutos [CORRECTA] | Con gritos y peleas.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Dios siempre enseña con amor y mostró su elección con un milagro de vida.

- **Difícil (10–14 años):**

  - `prompt`: ¿A qué tribu pertenecía la vara en la que Moisés escribió el nombre de Aarón?

  - `solution`: Opciones (3): La tribu de Leví [CORRECTA] | La tribu de Judá | La tribu de Benjamín.

  - `hint`: Era la tribu apartada por Dios para cuidar y servir en el Tabernáculo.

  - `explanation`: ¡Correcto! La tribu de Leví fue escogida para servir fielmente en el Santuario.


### Punto 2 · El milagro al amanecer

#### `N4-P2-E1` · Ordena la historia

- **Fácil (5–9 años):**

  - `prompt`: Ordena la historia de la vara de Aarón.

  - `solution`: 3 viñetas: 1. Moisés coloca las 12 varas frente al Arca → 2. Pasa la noche en el Tabernáculo → 3. Al amanecer la vara de Aarón florece y da almendras.

  - `hint`: Primero se colocan las varas secas y al final ocurre el milagro al amanecer.

  - `explanation`: ¡Excelente! Una rama muerta cobró vida en una sola noche por el poder de Dios.

- **Difícil (10–14 años):**

  - `prompt`: Ordena los 4 momentos clave de la historia de Números 17.

  - `solution`: 4 viñetas: 1. El pueblo discute y duda de quién debe servir → 2. Se ponen las 12 varas secas frente al Arca → 3. Al día siguiente la vara de Aarón brota, florece y da almendras → 4. Dios manda guardar la vara dentro del Arca como señal.

  - `hint`: Empieza con el problema del pueblo y termina con el lugar donde se guardó la vara.

  - `explanation`: ¡Muy bien! La vara florecida quedó en el Arca como recuerdo eterno de que Dios honra el servicio fiel.

#### `N4-P2-E2` · Encuentra en la escena

- **Fácil (5–9 años):**

  - `prompt`: Toca la única vara elegida por Dios entre las varas secas.

  - `solution`: 1 objetivo (cuadernillo pág. 78): la vara con brotes y flores de almendro entre varias ramas secas.

  - `hint`: Busca la vara que tiene vida, hojas verdes y flores.

  - `explanation`: ¡La encontraste! Solo la vara de Aarón reverdeció porque Dios lo había escogido.

- **Difícil (10–14 años):**

  - `prompt`: En la escena del Tabernáculo al amanecer, encuentra los 3 signos de vida en la vara de Aarón: brotes verdes, flores de almendro y frutos maduros.

  - `solution`: 3 objetivos sobre la ilustración de la vara florecida: brote verde, flor de almendro y fruto/almendra.

  - `hint`: Revisa desde la base hasta la punta de la rama para hallar los tres tipos de crecimiento.

  - `explanation`: ¡Acertaste! Según Números 17:8, brotó, produjo flores y dio almendras maduras en una noche.

#### `N4-P2-E3` · Elige todas las que encajan

- **Fácil (5–9 años):**

  - `prompt`: Marca las 3 cosas que aparecieron en la vara de Aarón.

  - `solution`: 5 tarjetas: Brotes verdes [CORRECTA] | Flores de almendro [CORRECTA] | Almendras [CORRECTA] | Monedas de oro | Estrellas de metal.

  - `hint`: Busca los tres elementos vivos de una planta.

  - `explanation`: ¡Genial! Brotes, flores y almendras mostraron que el poder de Dios da vida.

- **Difícil (10–14 años):**

  - `prompt`: Selecciona las 3 plantas reales de la creación de Dios que estudiamos en clase como ejemplo de su poder y resistencia.

  - `solution`: 5 tarjetas: Saguaros del desierto (soportan >50 °C) [CORRECTA] | Orquídeas (abiertas hasta 8 meses) [CORRECTA] | Lotos en el agua [CORRECTA] | Árboles de plástico | Flores de papel.

  - `hint`: Recuerda los ejemplos de naturaleza real de la sección Tesoros Eternos del Día 4.

  - `explanation`: ¡Excelente memoria! Dios sostiene la vida incluso en los lugares más difíciles.


### Punto 3 · Observa cada detalle

#### `N4-P3-E1` · Encuentra las diferencias

- **Fácil (5–9 años):**

  - `prompt`: Encuentra las 3 diferencias en el dibujo de la vara florecida.

  - `solution`: 3 diferencias grandes (inspirado en cuadernillo pág. 78): brote junto a la flor, hojas de arriba, y almendra con su hoja abajo a la izquierda.

  - `hint`: Mira con cuidado al lado de la flor, las hojas de arriba y las almendras de abajo.

  - `explanation`: ¡Excelente ojo! Así como observaste cada detalle de la vara, Dios ve cada gesto de servicio.

- **Difícil (10–14 años):**

  - `prompt`: Encuentra las 5 diferencias entre las dos ilustraciones de la vara de Aarón.

  - `solution`: 5 diferencias sutiles (cuadernillo pág. 78): capullo de arriba y capullo de abajo junto a la flor, nudo del tallo, hojas de arriba y almendra izquierda.

  - `hint`: Compara los capullos junto a la flor, el nudo del medio del tallo, las hojas y las almendras.

  - `explanation`: ¡Increíble! Dios hace florecer lo que parecía seco cuando lo ponemos en sus manos.

#### `N4-P3-E2` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿A quién escoge Dios para servirle?

  - `solution`: Opciones (2; imagen opcional): A quienes están dispuestos a ayudar con humildad [CORRECTA] | Solo a los más fuertes y rápidos.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Dios no busca a los más famosos ni fuertes, sino a los que tienen un corazón dispuesto.

- **Difícil (10–14 años):**

  - `prompt`: Aquella noche antes del milagro, ¿qué lección aprendió Aarón sobre el verdadero liderazgo?

  - `solution`: Opciones (3): Que servir no se trata de ser visto ni mandar, sino de estar dispuesto con humildad [CORRECTA] | Que el líder nunca debe pedir ayuda | Que el liderazgo es un derecho que se exige con fuerza.

  - `hint`: Recuerda la oración de Aarón: «No quiero poder... quiero servir».

  - `explanation`: ¡Exacto! Jesús es nuestro mayor ejemplo de líder que sirve con amor y humildad.

#### `N4-P3-E3` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa la promesa del día: «Dios no busca a los más fuertes, Él busca a los ___».

  - `solution`: Opciones (2): dispuestos [CORRECTA] | enojados.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Cuando decimos «Aquí estoy, Señor», Él hace florecer nuestra vida.

- **Difícil (10–14 años):**

  - `prompt`: Completa Números 17:8 (cuadernillo pág. 80): «...la vara de Aarón de la tribu de Leví había brotado, y había producido flores, y había dado ___».

  - `solution`: Opciones (3): almendras [CORRECTA] | uvas | higos.

  - `hint`: Es el fruto seco que crece en los árboles de almendro.

  - `explanation`: ¡Perfecto! En una sola noche la vara dio brotes, flores y almendras maduras.


### Punto 4 · ¡Florece en tu llamado!

#### `N4-P4-E1` · Elige todas las que encajan

- **Fácil (5–9 años):**

  - `prompt`: Elige las 2 formas en las que un niño puede florecer sirviendo hoy.

  - `solution`: 4 tarjetas: Ayudar a un hermanito a recoger juguetes [CORRECTA] | Abrazar a un amigo triste [CORRECTA] | Burlarse de quien se equivoca | Dejar todo desordenado.

  - `hint`: Busca las dos acciones amables que bendicen a otros.

  - `explanation`: ¡Muy bien! No solo servimos a Dios en el templo, sino con nuestras acciones todos los días.

- **Difícil (10–14 años):**

  - `prompt`: Selecciona las 4 acciones de «¡Florece en tu llamado!» que muestran servicio y liderazgo cristiano.

  - `solution`: 6 tarjetas: Explicar la tarea con paciencia a un compañero [CORRECTA] | Orar por alguien que está enfermo [CORRECTA] | Obedecer aunque nadie te esté mirando [CORRECTA] | Compartir la Biblia y animar a los tristes [CORRECTA] | Mandar a los demás sin ayudar | Ayudar solo si te dan un premio.

  - `hint`: Descarta las actitudes egoístas o que solo buscan protagonismo.

  - `explanation`: ¡Excelente! Cuando sirves con amor y sin buscar fama, tu vida florece como la vara de Aarón.

#### `N4-P4-E2` · ¿Qué harías tú?

- **Fácil (5–9 años):**

  - `prompt`: Ves a un compañero triste en el recreo porque nadie juega con él. ¿Qué harías tú?

  - `solution`: Opciones (2 con imagen): Me acerco, le doy un abrazo y lo invito a jugar [CORRECTA] | Lo ignoro y sigo corriendo.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Hermoso corazón de servicio! Animar a quien está triste hace florecer tu vida.

- **Difícil (10–14 años):**

  - `prompt`: Un compañero más pequeño no entiende su tarea y otros se ríen de él. ¿Qué harías tú?

  - `solution`: Opciones (3): Me siento con él y le explico con paciencia y respeto [CORRECTA] | Le hago toda la tarea rápido para quedar bien | Me quedo callado para no meterme en problemas.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Gran liderazgo! Un verdadero líder al estilo de Jesús defiende, enseña con paciencia y ayuda a crecer.

#### `N4-P4-E3` · Pareo

- **Fácil (5–9 años):**

  - `prompt`: Une cada lugar con una forma de servir allí.

  - `solution`: 3 parejas: En casa ↔ Ayudar a poner la mesa | En la escuela ↔ Explicar a un compañero | En la iglesia ↔ Cantar y repartir materiales.

  - `hint`: Piensa qué actividad ocurre en cada uno de los tres lugares.

  - `explanation`: ¡Genial! En cualquier lugar donde estés puedes ser un testigo del amor de Jesús.

- **Difícil (10–14 años):**

  - `prompt`: Une cada valor o frase con el ejemplo que lo representa mejor.

  - `solution`: 4 parejas: Servicio humilde ↔ Ayudar sin buscar protagonismo | Liderazgo cristiano ↔ Guiar siguiendo el ejemplo de Jesús | Dificultad en el servicio ↔ Oportunidad para orar y confiar en Dios | Fruto de la vara ↔ Dones y acciones que bendicen a otros.

  - `hint`: Recuerda que en el liderazgo cristiano seguimos el ejemplo de Jesús.

  - `explanation`: ¡Muy bien! Cuando respondemos al llamado de Dios, Él nos capacita para bendecir a otros.


### Punto 5 · El tesoro de El Oasis Escondido

#### `N4-P5-E1` · Ordena la palabra

- **Fácil (5–9 años):**

  - `prompt`: Ordena las letras (como en el cuadernillo) para formar el nombre del sacerdote cuya vara floreció.

  - `solution`: Palabra (5 letras): AARÓN

  - `hint`: Empieza con dos letras A seguidas.

  - `explanation`: ¡Lo lograste! Dios confirmó el servicio fiel de Aarón haciendo florecer su vara.

- **Difícil (10–14 años):**

  - `prompt`: Ordena las letras para formar la acción principal a la que Dios nos llama.

  - `solution`: Palabra (6 letras, ≤ 8): SERVIR

  - `hint`: Empieza con S y termina con R.

  - `explanation`: ¡Excelente! El verdadero llamado de Dios no busca mando, sino servir con amor.

#### `N4-P5-E2` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa la oración de Aarón: «Aquí estoy, Señor. No quiero poder... quiero ___».

  - `solution`: Opciones (2): servir [CORRECTA] | mandar.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Exacto! Servir a Dios y a los demás con alegría es un tesoro que Dios honra.

- **Difícil (10–14 años):**

  - `prompt`: Completa la afirmación de cierre: «Cuando respondemos al llamado de Dios, nuestra vida ___».

  - `solution`: Opciones (3): florece [CORRECTA] | se apaga | se esconde.

  - `hint`: Piensa en lo que sucedió milagrosamente con la rama seca de Aarón.

  - `explanation`: ¡Muy bien! Dios transforma lo que parece pequeño o seco en algo vivo y hermoso.

#### `N4-P5-E3` · Arma la escena (Reto final del Nivel 4)

- **Fácil (5–9 años):**

  - `prompt`: Haz florecer la vara seca de Aarón colocando las hojas verdes, las flores de almendro y las almendras.

  - `solution`: 3 piezas sobre la rama seca: hojas verdes, flores de almendro y frutos de almendra.

  - `hint`: Coloca los brotes, las flores y los frutos a lo largo del tallo seco.

  - `explanation`: ¡Maravilloso! La vara cobró vida y ganaste el Sello de Servicio en El Oasis Escondido.

- **Difícil (10–14 años):**

  - `prompt`: Decora la vara de Aarón colocando solo las piezas que aparecieron en el milagro.

  - `solution`: 4 piezas (3 válidas + 1 distractor, ej. corona de oro): hojas verdes, flores de almendro y almendras maduras sobre el tallo.

  - `hint`: Recuerda los tres elementos naturales de Números 17:8; descarta los adornos que no pertenecen.

  - `explanation`: ¡Misión cumplida! Completaste El Oasis Escondido, guardaste el Sello de Servicio y ya se abre el camino final hacia El Santuario.


---

## Nivel 5 · El Santuario
*Tema: El Maná | Valor: Confianza y Gratitud | Texto base: Éxodo 16:4–32; Juan 6:35 | Recompensa: Sello 5 — Confianza (Canasta)*


### Punto 1 · El Pan del Cielo

#### `N5-P1-E1` · ¿Quién o qué es?

- **Fácil (5–9 años):**

  - `prompt`: Caía del cielo cada mañana como hojuelas blancas dulces con sabor a miel. ¿Qué soy?

  - `solution`: Opciones (2 con imagen): El Maná [CORRECTA] | Una piedra del desierto.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Exacto! Dios alimentó a su pueblo en el desierto enviando el maná cada mañana.

- **Difícil (10–14 años):**

  - `prompt`: El salmista me llamó «trigo del cielo» y «pan de ángeles», y alimenté a Israel durante cuarenta años. ¿Qué soy?

  - `solution`: Opciones (3 con imagen): El Maná [CORRECTA] | Los panes de la proposición | Las tortas de cebada.

  - `hint`: Se recogía al amanecer sobre el suelo del desierto como escarcha blanca.

  - `explanation`: ¡Muy bien! Durante 40 años el maná recordó diariamente el cuidado infaltable de Dios.

#### `N5-P1-E2` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Qué envió Dios desde el cielo para alimentar a su pueblo en el desierto? (Cuadernillo pág. 78)

  - `solution`: Opciones (3 con imagen): Hojuelas de maná [CORRECTA] | Verduras | Frutas de mercado.

  - `hint`: Parecían hojuelas blancas pequeñas sobre la tierra.

  - `explanation`: ¡Correcto! El maná era una provisión milagrosa que Dios enviaba cada mañana.

- **Difícil (10–14 años):**

  - `prompt`: ¿Cuánto maná recogía cada persona diariamente según la medida bíblica que vimos en clase?

  - `solution`: Opciones (3): Un gomer (como una botella grande de agua llena), suficiente para todo el día [CORRECTA] | Diez canastas para guardar todo el mes | Solo una cucharada pequeña.

  - `hint`: Era la medida exacta para un día: ni de más ni de menos.

  - `explanation`: ¡Acertaste! Dios provee siempre lo necesario para cada día.

#### `N5-P1-E3` · Encuentra en la escena

- **Fácil (5–9 años):**

  - `prompt`: En la escena de «La Lluvia del Cielo», toca las 2 hojuelas de maná que esconden una promesa bíblica brillante.

  - `solution`: 2 objetivos en ilustración del desierto al amanecer: dos hojuelas doradas con destello.

  - `hint`: Busca entre las hojuelas blancas del suelo las dos que brillan con un mensaje.

  - `explanation`: ¡Las encontraste! Cada promesa de la Biblia nos recuerda que Dios nunca nos abandona.

- **Difícil (10–14 años):**

  - `prompt`: En el campamento al amanecer, encuentra 3 elementos de la historia del maná: el rocío/hojuelas en el suelo, la canasta de recolección y el sol naciente.

  - `solution`: 3 objetivos en ilustración del desierto: hojuelas sobre el suelo, canasta y sol saliendo en el horizonte.

  - `hint`: Recuerda que había que recoger el maná temprano antes de que el sol lo derritiera.

  - `explanation`: ¡Excelente! El pueblo debía levantarse temprano y confiar en la provisión fresca cada mañana.


### Punto 2 · Las reglas del Maná

#### `N5-P2-E1` · Cuenta y reparte

- **Fácil (5–9 años):**

  - `prompt`: En el juego «La Lluvia del Cielo», hoy es día normal: coloca exactamente 3 hojuelas de maná en tu canasta sin pasarte.

  - `solution`: 1 canasta: añadir exactamente 3 fichas de maná.

  - `hint`: Recuerda no acumular de más para que no se eche a perder.

  - `explanation`: ¡Perfecto! Recogiste justo lo necesario para el día confiando en Dios.

- **Difícil (10–14 años):**

  - `prompt`: Reparte las porciones de «La Lluvia del Cielo»: 3 hojuelas en la canasta de un día normal (lunes a jueves) y 6 hojuelas (doble porción) en la canasta del viernes.

  - `solution`: 2 canastas: Día normal = 3 fichas; Viernes = 6 fichas.

  - `hint`: El viernes caía el doble porque el sábado era día de descanso y no caía maná.

  - `explanation`: ¡Excelente! Así Dios enseñaba a prepararse con anticipación para el sábado.

#### `N5-P2-E2` · Pareo

- **Fácil (5–9 años):**

  - `prompt`: Une cada momento con lo que pasaba con el maná.

  - `solution`: 3 parejas: Lunes a jueves ↔ Caía una porción diaria | Viernes ↔ Caía el doble | Sábado ↔ No caía maná y descansaban.

  - `hint`: El día antes del sábado Dios enviaba doble porción.

  - `explanation`: ¡Muy bien! Cada semana Dios hacía un triple milagro para enseñarles a confiar y guardar el sábado.

- **Difícil (10–14 años):**

  - `prompt`: Enlaza cada regla bíblica del maná con su consecuencia (cuadernillo pág. 80).

  - `solution`: 4 parejas: Guardarlo de un día normal al siguiente (Éx. 16:20) ↔ Se dañaba y agusanaba | Dejarlo al salir el sol (Éx. 16:21) ↔ Se derretía | Recoger doble el sexto día (Éx. 16:22) ↔ Alcanzaba para el sábado sin dañarse | Salir a buscar el sábado (Éx. 16:26) ↔ No caía nada.

  - `hint`: Recuerda qué ocurría con el calor del sol y qué pasaba al desobedecer guardando de más.

  - `explanation`: ¡Perfecto! El maná era una lección viva de obediencia, confianza diaria y descanso sabático.

#### `N5-P2-E3` · Ordena la historia

- **Fácil (5–9 años):**

  - `prompt`: Ordena cómo vivía el pueblo la semana con el maná.

  - `solution`: 3 viñetas: 1. Recogen una porción cada mañana → 2. El viernes recogen doble porción → 3. El sábado descansan felices con Dios.

  - `hint`: El descanso del sábado va al final de la semana.

  - `explanation`: ¡Genial! Dios cuidaba de su pueblo todos los días, incluido el descanso del sábado.

- **Difícil (10–14 años):**

  - `prompt`: Ordena los 4 momentos de la provisión del maná desde el desierto hasta la promesa eterna.

  - `solution`: 4 viñetas: 1. Dios envía el maná cada mañana durante 40 años → 2. Un poco de maná se guarda en el Arca del Pacto → 3. Jesús declara: «Yo soy el Pan de Vida» → 4. En el cielo Jesús nos dará del «maná escondido» (Ap. 2:17).

  - `hint`: Empieza en el desierto con Moisés y termina con la promesa de Jesús para el cielo nuevo.

  - `explanation`: ¡Maravilloso! El maná nos recuerda que Jesús siempre ha sido y será nuestro sustento eterno.


### Punto 3 · Jesús, el Pan de Vida

#### `N5-P3-E1` · ¿Quién o qué es?

- **Fácil (5–9 años):**

  - `prompt`: Dije: «Yo soy el Pan de Vida. El que a mí viene, nunca tendrá hambre». ¿Quién soy?

  - `solution`: Opciones (2 con retrato): Jesús [CORRECTA] | Aarón.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Jesús es el Pan vivo que descendió del cielo para darnos vida eterna.

- **Difícil (10–14 años):**

  - `prompt`: Según Mateo 4:4, no solo vivimos de pan físico, sino de todo lo que alimenta nuestro corazón y nuestra alma. ¿Qué soy?

  - `solution`: Opciones (3 con imagen): La Palabra de Dios (la Biblia) [CORRECTA] | Una mochila de viaje | Una lámpara de aceite.

  - `hint`: Es el libro sagrado donde escuchamos la voz de Dios cada día.

  - `explanation`: ¡Exacto! Así como el cuerpo necesita comida diaria, nuestra alma necesita a Jesús y su Palabra cada día.

#### `N5-P3-E2` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa la promesa de Jesús (Juan 6:35): «Yo soy el ___ de Vida».

  - `solution`: Opciones (2): Pan [CORRECTA] | Agua.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Jesús es el alimento espiritual que nunca se acaba.

- **Difícil (10–14 años):**

  - `prompt`: Completa la promesa de Apocalipsis 2:17: «Al que venciere, le daré a comer del maná ___».

  - `solution`: Opciones (3): escondido [CORRECTA] | perdido | dorado.

  - `hint`: Es una promesa especial guardada por Dios para los que caminan fieles con Él.

  - `explanation`: ¡Muy bien! Un día estaremos con Jesús para siempre y disfrutaremos de su presencia eterna.

#### `N5-P3-E3` · Elige todas las que encajan

- **Fácil (5–9 años):**

  - `prompt`: Elige las 2 características verdaderas del maná.

  - `solution`: 4 tarjetas: Era blanco y dulce como hojuelas con miel [CORRECTA] | Caía cada mañana por 40 años [CORRECTA] | Caía los sábados por la tarde | Se guardaba un mes entero sin dañarse.

  - `hint`: Recuerda cómo sabía el maná y cuándo caía en el desierto.

  - `explanation`: ¡Muy bien! El maná era dulce, fresco cada mañana y un milagro constante de Dios.

- **Difícil (10–14 años):**

  - `prompt`: Selecciona las 3 enseñanzas espirituales que aprendimos del maná.

  - `solution`: 5 tarjetas: Dios siempre provee lo que necesitamos [CORRECTA] | Debemos buscar a Jesús cada día, no solo una vez [CORRECTA] | La gratitud nos lleva a no desperdiciar y compartir [CORRECTA] | Podemos guardar reservas espirituales sin volver a orar | No hace falta agradecer por la comida diaria.

  - `hint`: Recuerda por qué el maná de ayer no sustituía el de hoy.

  - `explanation`: ¡Excelente! Dios desea una relación diaria de confianza y gratitud con cada uno de nosotros.


### Punto 4 · Confianza y gratitud cada día

#### `N5-P4-E1` · ¿Qué harías tú?

- **Fácil (5–9 años):**

  - `prompt`: A la hora del almuerzo te sirven frutas y comida saludable que preparó tu familia. ¿Qué harías tú?

  - `solution`: Opciones (2 con imagen): Doy gracias a Dios y a mi familia, y no desperdicio la comida [CORRECTA] | Me quejo y la tiro a la basura.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Gran actitud! Agradecer y valorar los alimentos reconoce que son una bendición de Dios.

- **Difícil (10–14 años):**

  - `prompt`: En la escuela notas que un compañero no trajo merienda y tiene hambre, y tú tienes suficiente para compartir. ¿Qué harías tú?

  - `solution`: Opciones (3): Comparto con alegría parte de mi merienda agradeciendo lo que Dios me dio [CORRECTA] | Me escondo para comer solo sin que me vea | Le digo que debió traer su propia comida.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Hermoso gesto! Recibir las bendiciones de Dios con gratitud también nos impulsa a compartir con otros.

#### `N5-P4-E2` · Escoge la mejor opción

- **Fácil (5–9 años):**

  - `prompt`: ¿Por qué no debemos desperdiciar la comida que tenemos en casa?

  - `solution`: Opciones (2; imagen opcional): Porque es una bendición de Dios y muchas personas en el mundo pasan hambre [CORRECTA] | Porque la comida nunca se acaba.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Correcto! Cada fruta y cada plato es fruto del trabajo, de la tierra y de la bendición de Dios.

- **Difícil (10–14 años):**

  - `prompt`: ¿Por qué Dios mandó guardar un poco de maná dentro del Arca del Pacto?

  - `solution`: Opciones (3): Para recordar a todas las generaciones que dependemos de Dios para el cuerpo y el alma [CORRECTA] | Para tener comida guardada en caso de lluvia | Porque sobró demasiado el último día.

  - `hint`: Piensa en el propósito de los tres tesoros guardados dentro del Arca.

  - `explanation`: ¡Exacto! El maná en el Arca era un memorial eterno de la fidelidad y provisión de Dios.

#### `N5-P4-E3` · Completa la frase

- **Fácil (5–9 años):**

  - `prompt`: Completa el lema final del Día 5: «Confiar en Dios es mi ___ más grande».

  - `solution`: Opciones (2): tesoro [CORRECTA] | miedo.

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Sí! Confiar en Dios cada día es el tesoro más valioso que podemos guardar.

- **Difícil (10–14 años):**

  - `prompt`: Completa la enseñanza central de la EBV: «Dios siempre ___. Debemos recibirlo con gratitud y compartirlo con otros».

  - `solution`: Opciones (3): provee [CORRECTA] | olvida | duda.

  - `hint`: Habla de cómo Dios nos da todo lo que necesitamos cada día.

  - `explanation`: ¡Muy bien! Dios cuida, Dios provee y Dios nunca falla.


### Punto 5 · El tesoro de El Santuario

#### `N5-P5-E1` · Ordena la palabra

- **Fácil (5–9 años):**

  - `prompt`: Ordena las letras para formar el nombre del pan que cayó del cielo.

  - `solution`: Palabra (4 letras): MANÁ

  - `hint`: "" *(sin pista)*

  - `explanation`: ¡Lo lograste! El maná nos recuerda que Jesús es el Pan de Vida.

- **Difícil (10–14 años):**

  - `prompt`: Ordena las letras para formar la actitud diaria que Dios nos enseña con el maná.

  - `solution`: Palabra (7 letras, ≤ 8): CONFIAR

  - `hint`: Empieza con C y significa creer con seguridad en el cuidado de Dios.

  - `explanation`: ¡Excelente! Confiar en Dios cada día abre las puertas de la paz y la gratitud.

#### `N5-P5-E2` · Pareo

- **Fácil (5–9 años):**

  - `prompt`: Repaso final de la expedición: une los 3 tesoros con su valor.

  - `solution`: 3 parejas: Querubines ↔ Reverencia | Tablas de la Ley ↔ Amor y respeto | Maná ↔ Confianza y gratitud.

  - `hint`: Recuerda el viaje desde El Campamento Base hasta El Santuario.

  - `explanation`: ¡Increíble! Ya recuerdas los grandes tesoros de toda la expedición.

- **Difícil (10–14 años):**

  - `prompt`: Repaso maestro de la expedición: une cada tesoro del Arca con el valor principal que nos enseña.

  - `solution`: 4 parejas: Propiciatorio ↔ Perdón | Tablas de la Ley ↔ Amor y respeto | Vara de Aarón ↔ Servicio y liderazgo | Maná ↔ Confianza y gratitud.

  - `hint`: Piensa en lo que descubriste en cada zona del mapa.

  - `explanation`: ¡Dominio total! Reuniste la sabiduría de los cinco tesoros del Arca del Pacto.

#### `N5-P5-E3` · Arma la escena (Reto final del Nivel 5 y cierre del Arca)

- **Fácil (5–9 años):**

  - `prompt`: Llena la vasija con las hojuelas de maná y colócala dentro del Arca junto a las Tablas y la Vara.

  - `solution`: 3 piezas: círculo base de la taza, hojuelas de maná y colocación de la vasija dentro del Arca.

  - `hint`: Primero arma la vasija con las hojuelas y luego ponla dentro del cofre.

  - `explanation`: ¡Lo lograste! Completaste El Santuario y ganaste el quinto Sello (Confianza) para desbloquear la Carta Sellada.

- **Difícil (10–14 años):**

  - `prompt`: Completa el interior del Arca del Pacto colocando los 3 tesoros sagrados (Tablas de la Ley, Vara de Aarón y Vasija de Maná) y dejando fuera el objeto distractor.

  - `solution`: 4 piezas (3 válidas + 1 distractor, ej. candelabro o brújula): Tablas de la Ley, Vara de Aarón florecida y Vasija de Maná dentro del Arca.

  - `hint`: Recuerda los tres tesoros que Dios mandó guardar dentro del cofre sagrado.

  - `explanation`: ¡Misión cumplida, Gran Arqueólogo! Reuniste los 5 Sellos de Valor en tu cuaderno. ¡Es hora de desbloquear la Carta Sellada y descubrir el mensaje final!


---

## Desenlace: Los 5 Sellos de la Carta Promesa

Al reunir los **5 Sellos de Valor** en el cuaderno y completar **El Santuario**, se habilita la **Carta Sellada**. En lugar de abrir un cofre físico, el niño usa los cinco sellos como pistas para desbloquear la carta y revelar el mensaje final sobre Jesús y su amor.

### Mecánica de desbloqueo de la Carta Sellada
1. La Carta Sellada muestra **5 frases incompletas** sobre el carácter de Jesús y **5 espacios sellados**.
2. El jugador toca uno de sus **5 Sellos de Valor** (*Reverencia, Perdón, Amor y Respeto, Servicio, Confianza*) y luego toca el espacio donde encaja.
3. Si se equivoca, el sello regresa con suavidad y permite volver a intentar (con ayuda tras 2 errores).
4. Cada acierto ilumina la frase y rompe ese sello. Al completar los 5 sellos, la carta se despliega y revela el mensaje final (con opción de audio y consulta posterior desde el cuaderno).

### Las 5 frases para desbloquear la carta

#### Versión Fácil (5–9 años)
*(Cada espacio vacío muestra un contorno discreto del símbolo del sello como apoyo visual)*
1. «Jesús es santo y merece toda nuestra **[Reverencia]**.» *(Dos alas)*
2. «Jesús nos limpia y nos regala su **[Perdón]**.» *(Tapa dorada)*
3. «Jesús nos cuida con reglas de **[Amor y Respeto]**.» *(Dos tablas)*
4. «Jesús nos enseña a ayudar con **[Servicio]**.» *(Rama florida)*
5. «Jesús nunca nos falla; en Él ponemos nuestra **[Confianza]**.» *(Canasta)*

#### Versión Difícil (10–14 años)
*(Sin símbolo guía en los espacios, para que el jugador deduzca cada valor leyendo el retrato del carácter de Jesús)*
1. «Es santo y digno de adoración; ante Su presencia guardamos **[Reverencia]**.»
2. «Dio su propia vida en la cruz para cubrir nuestros errores con **[Perdón]**.»
3. «Escribió su Ley eterna para guiarnos en **[Amor y Respeto]**.»
4. «No vino para mandar, sino para darnos ejemplo de humildad y **[Servicio]**.»
5. «Es el Pan de Vida que nos sostiene cada día; por eso vivimos con gratitud y **[Confianza]**.»

### Mensaje final revelado por la Carta
- **Versión Fácil (5–9 años):**
  > «¡Desbloqueaste la Carta de la Promesa! Cada valor que descubriste te muestra cómo es Jesús. Él te dice hoy: "Mi mayor tesoro eres tú. Quiero caminar contigo cada día, vivir en tu corazón y prepararte un hogar hermoso en el cielo".»
- **Versión Difícil (10–14 años):**
  > «¡Misión cumplida, explorador! Estos cinco valores juntos revelan el carácter de Jesús y su promesa de amor para ti. El mayor tesoro del universo no es oro ni plata: es Jesús caminando contigo hoy, haciendo de tu corazón un pequeño santuario, y preparándote un hogar eterno en el cielo. "¡Bienaventurados los que oyen la palabra de Dios y la guardan!" (Lucas 11:28).»
