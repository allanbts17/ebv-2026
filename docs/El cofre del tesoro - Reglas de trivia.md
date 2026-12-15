<PARSED TEXT FOR PAGE: 1 / 8>
EBV 2026 / EL COFRE DEL TESORO

El cofre del tesoro
Documento de diseño del juego (GDD)
Borrador en construcción · Godot · PWA y Android

Los niños son arqueólogos en una expedición para encontrar un tesoro. El mapa muestra
cinco niveles. Cada nivel explora un elemento relacionado con el Arca del Pacto y, al
completarlo, revela una pista para la búsqueda final.

Recorrido del jugador
Explorar el mapa → entrar a un nivel → completar los ejercicios de sus puntos → obtener una
pista → reunir las cinco pistas → encontrar y abrir el cofre.

Reglas comunes
   Cada nivel contiene puntos numerados en el mapa. Cada punto contiene varios ejercicios
    y puede alternar tipos de trivia. La interfaz muestra «Nivel», «Punto» y «Ejercicio», con el
    avance correspondiente.
   Las rondas de una sola respuesta se comprueban al tocar. Las que reúnen varias
    elecciones se comprueban con «Listo». Antes de confirmar, el niño puede corregir sus
    elecciones.
   Un acierto muestra una explicación breve y habilita «Continuar». Un error ofrece una
    pista y permite reintentar. Tras dos intentos fallidos se ofrece «Ver ayuda», que resuelve
    el siguiente paso o muestra la respuesta para que el niño la reproduzca.
   Un punto se completa al resolver todos sus ejercicios, incluso con ayuda. Se guarda el
    avance al completar cada ejercicio. Al completar todos los puntos del nivel, la pista pasa
    al cuaderno y se desbloquea el nivel siguiente. Los puntos completados se pueden repetir.
   Los retos usan botones grandes, una consigna breve y audio opcional. Seleccionar y
    colocar requiere dos toques. Se puede jugar sin límite de tiempo.

Datos para preparar una ronda
Anotar el nivel, el punto, el orden del ejercicio, el tipo de trivia, la consigna, la solución, una
pista de ayuda para el ejercicio, la explicación del acierto y los recursos visuales o de audio.

Base de contenido
Las cinco lecciones del Cuadro General de la EBV aportan el contenido de los niveles. En el
mapa y en los diálogos del juego se presentan como niveles de la expedición.




                                                                                           GDD / 1
<PARSED TEXT FOR PAGE: 2 / 8>
EBV 2026 / EL COFRE DEL TESORO
Explorar y elegir

1. Encuentra en la escena
Cómo se juega El niño toca elementos dentro de una ilustración. Los objetivos encontrados
quedan marcados y aparece un contador.

Regla de acierto Completa al encontrar todos los objetivos. Volver a tocar uno marcado
conserva el progreso. Una zona equivocada puede activar una pista visual.

Ejemplo En el Arca, toca los dos querubines. El contador avanza de 0 de 2 a 2 de 2.

2. Arma la escena
Cómo se juega Selecciona una pieza y toca una posición de la ilustración. Puede volver a
moverla o quitarla antes de pulsar «Listo».

Regla de acierto Todas las piezas requeridas deben ocupar lugares válidos. Si dos piezas son
intercambiables, se acepta cualquier colocación equivalente.

Ejemplo Pon la tapa sobre el Arca y un querubín en cada extremo.

3. Escoge la mejor opción
Cómo se juega Elige una de dos o tres tarjetas, con texto breve o dibujos.

Regla de acierto Hay una sola respuesta válida. Si la situación admite varias buenas
acciones, se ajusta la consigna para que quede claro qué debe elegir.

Ejemplo Tras dañar el dibujo de un amigo, elige la viñeta donde el niño pide perdón y ofrece
ayuda para repararlo.

4. ¿Quién es?
Cómo se juega Escucha o lee una pista y toca el retrato del personaje correspondiente.

Regla de acierto La pista identifica a un personaje entre los retratos disponibles. Cada
retrato lleva su nombre visible o narrado.

Ejemplo «Mi vara floreció». Elige entre Aarón, Moisés y Josué.




                                                                                       GDD / 2
<PARSED TEXT FOR PAGE: 3 / 8>
EBV 2026 / EL COFRE DEL TESORO
Relacionar, ordenar y completar

5. Pareo
Cómo se juega Toca una tarjeta de cada grupo. Las parejas correctas quedan unidas. Una
combinación equivocada se suelta y permite volver a elegir.

Regla de acierto La ronda termina cuando se forman todas las parejas. Cada tarjeta tiene
una pareja inequívoca.

Ejemplo Une alas extendidas con querubines, tapa del Arca con propiciatorio y diez
mandamientos con tablas.

6. Ordena la historia
Cómo se juega Toca tres o cuatro viñetas para ponerlas en una fila. Se pueden retirar o
cambiar antes de pulsar «Listo».

Regla de acierto La fila debe seguir la secuencia de la historia. Si hay un error, se señala la
primera posición que conviene revisar.

Ejemplo Colocan las varas, pasa la noche y encuentran la vara de Aarón florecida.

7. Ordena la palabra
Cómo se juega Toca las letras para llenar las casillas. Toca una casilla ocupada para devolver
su letra a la bandeja.

Regla de acierto Al pulsar «Listo», la secuencia debe coincidir con la palabra. Las letras
repetidas son intercambiables y las tildes se muestran en las fichas.

Ejemplo Ve la ilustración del maná y ordena las fichas M, A, N y Á para formar MANÁ.

8. Completa la frase
Cómo se juega Lee o escucha una frase corta y toca una de dos o tres palabras para llenar el
espacio.

Regla de acierto La palabra debe completar el sentido y coincidir con la enseñanza. Al
acertar, se muestra la frase entera.

Ejemplo «Yo soy el pan de ___». Elige entre vida, trigo y miel.




                                                                                        GDD / 3
<PARSED TEXT FOR PAGE: 4 / 8>
EBV 2026 / EL COFRE DEL TESORO
Seleccionar y contar

9. Elige todas las que encajan
Cómo se juega Marca o desmarca tarjetas y pulsa «Listo» cuando termines. La consigna
puede indicar cuántas elegir.

Regla de acierto La selección debe incluir todos los elementos válidos. Si faltan o sobran
tarjetas, la pista indica qué revisar.

Ejemplo Marca los brotes, las flores y las almendras que aparecieron en la vara de Aarón.

10. Cuenta y reparte
Cómo se juega Toca fichas para añadir porciones a una canasta. El contador muestra
cuántas llevas y puedes devolver fichas antes de pulsar «Listo».

Regla de acierto Cada canasta debe quedar con la cantidad que pide el reto. Si hay un error,
la pista indica si falta o sobra.

Ejemplo En la escena del desierto, una porción diaria se representa con dos fichas. Para el
sexto día, recoge cuatro.

Mapa de la expedición
El mapa tiene estética de exploración arqueológica y sirve para recorrer los cinco niveles en
busca del tesoro. Cada nivel aparece como una zona de exploración y sus puntos son paradas
que abren series de ejercicios.

La vista general muestra el recorrido entre zonas y la vista de zona muestra sus puntos. El
diseño se detalla en «Diseño visual del mapa».

Como punto de partida, cada nivel puede tener cinco puntos con tres ejercicios por punto. Si
se usa ese reparto en todo el juego, son 25 puntos y 75 ejercicios. Los formatos de abajo se
pueden combinar y repetir dentro de un mismo punto.

Nivel 1 · Los querubines. Encuentra en la escena, arma el Arca y escoge una acción que
muestre reverencia.

Nivel 2 · El propiciatorio. Identifica la tapa, haz un pareo y escoge cómo pedir perdón y
reparar un daño.

Nivel 3 · Las tablas de la Ley. Completa frases, empareja mandamientos con situaciones
y escoge cómo actuar.

Nivel 4 · La vara de Aarón. Identifica a Aarón, ordena la historia y marca lo que
apareció en la vara.

Nivel 5 · El maná. Ordena MANÁ, cuenta la porción diaria, recoge el doble y completa
una frase.
                                                                                       GDD / 4
<PARSED TEXT FOR PAGE: 5 / 8>
EBV 2026 / EL COFRE DEL TESORO




                                 GDD / 5
<PARSED TEXT FOR PAGE: 6 / 8>
EBV 2026 / EL COFRE DEL TESORO
Las cinco pistas y el tesoro
Propuesta de búsqueda final. Cada pista contiene un fragmento de un mapa ilustrado. El
fragmento lleva el símbolo del elemento estudiado para que el niño lo reconozca en su
cuaderno. Cada nivel entrega un fragmento una sola vez.

Ejemplo de un punto
Nivel 4, punto 2. Primero identifica a Aarón entre tres retratos. Después ordena las viñetas de
las varas. Por último, marca las flores y los frutos que aparecen en la ilustración. Al
completar los tres ejercicios se marca el punto. La pista se revela cuando completa el último
punto del nivel.

Búsqueda final
1. Con los cinco fragmentos, se abre la búsqueda desde el cuaderno. El niño toca una pieza y
   luego el espacio donde cree que encaja. Puede recolocarla.
2. Cada fragmento completa un tramo del camino. Al unirlos, el recorrido llega a un lugar
   reconocible del mapa, por ejemplo, debajo de un arco de piedra.
3. El niño toca ese lugar y descubre el cofre. Al abrirlo, aparece el mensaje final ilustrado y
   puede escucharlo o volver a verlo desde el cuaderno.

Contenido del cofre
Ejemplo de mensaje final. «Recuerda lo que descubriste. Puedes mostrar respeto, pedir
perdón, amar, servir y dar gracias». El equipo de la EBV puede elegir ese mensaje, un
versículo o una enseñanza breve para el cierre.




                                                                                          GDD / 6
<PARSED TEXT FOR PAGE: 7 / 8>
EBV 2026 / EL COFRE DEL TESORO


Diseño visual del mapa

Vista general
Mapa ilustrado en 2D y en vertical, visto desde arriba como una hoja del cuaderno de campo.
Un sendero oscuro serpentea desde el campamento, al pie de la hoja, hasta las cinco zonas
numeradas. El terreno combina arena, piedra y arcilla. Cada zona tiene una silueta y un
símbolo reconocibles en una pantalla pequeña.

Tocar una zona disponible abre una vista ampliada de sus puntos. «Mapa» devuelve a la vista
general y «Cuaderno» abre la colección de pistas. Las zonas futuras muestran su símbolo y
un candado. Al completar una zona, aparece una marca de pista encontrada.

Las cinco zonas
1 · Patio de las Alas. Querubines. El sendero atraviesa un patio de arena entre muros bajos y
llega a un relieve de dos alas enfrentadas. El símbolo son dos alas.

2 · Galería de la Tapa. Propiciatorio. Un corredor de piedra cálida lleva a una mesa de
excavación con una ilustración de la tapa del Arca. El símbolo es una tapa dorada.

3 · Terraza de las Tablas. Tablas de la Ley. Los puntos se reparten entre dos plataformas
escalonadas. Dos losas se destacan al fondo. El símbolo son dos tablas.

4 · Sendero de los Brotes. Vara de Aarón. Un paso entre rocas claras conduce a una
ilustración de la vara con flores y almendras. El símbolo es una rama florida.

5 · Dunas del Maná. Maná. Unas huellas en la arena llevan a una parada con canastas entre
las dunas. El símbolo es una canasta.

Las zonas son escenarios de la expedición inspirados en los cinco temas. Las ilustraciones del
Arca y los relatos aparecen en los ejercicios correspondientes.




                                                                                     GDD / 7
<PARSED TEXT FOR PAGE: 8 / 8>
EBV 2026 / EL COFRE DEL TESORO


Puntos y estados del recorrido
Cada punto aparece como una estaca de exploración con un número grande. Las estacas se
alternan a ambos lados del sendero y se leen en orden desde la entrada de la zona. La vista
muestra el avance, por ejemplo, «2 de 5 puntos completados». Cada estaca abre la serie de
ejercicios de ese punto.

Bloqueado. Estaca con candado. Al tocarla aparece «Completa el punto anterior».

Disponible. Estaca con contorno destacado. Al tocarla empieza el primer ejercicio.

En curso. Estaca con indicador de avance. Al tocarla continúa desde el siguiente ejercicio
pendiente.

Completado. Estaca con marca de verificación. Al tocarla se puede repetir la serie.

Cada estado combina un ícono y una etiqueta. La estaca entera funciona como botón táctil y
los puntos tienen espacio suficiente entre sí.

Revelación de la pista
Al completar el último punto de la zona, se revela una pista con el símbolo del nivel y se
guarda en el cuaderno. El mapa principal muestra el avance de la expedición. El lugar del
tesoro se revela en la búsqueda final, después de reunir las cinco pistas.

Decisiones de diseño abiertas
   Cantidad de puntos de cada nivel y cantidad de ejercicios por punto.
   Combinación de trivias y dificultad de cada punto.
   Forma de las cinco pistas y funcionamiento de la búsqueda final. El mapa en fragmentos
    es la propuesta actual.
   Mensaje, versículo o enseñanza que se revela al abrir el cofre.




                                                                                       GDD / 8