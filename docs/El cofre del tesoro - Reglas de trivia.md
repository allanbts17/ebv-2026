# El cofre del tesoro — Documento de diseño del juego (GDD)
**EBV 2026 · Godot 4 · PWA y Android**

Los niños son arqueólogos en una expedición de época bíblica inspirada en la EBV 2026 (*El Cofre de los Tesoros: Una promesa de amor para ti*). El mapa muestra cinco zonas que recorren distintos paisajes hasta culminar en **El Santuario**. Cada zona explora un elemento relacionado con el Arca del Pacto y, al completarla, entrega un **Sello de Valor** para el cuaderno de campo. Al reunir los cinco sellos, el jugador desbloquea una **Carta Sellada** que revela el mensaje final.

## Recorrido del jugador
Explorar el mapa → elegir modo (Fácil, 5–9 años, o Normal, 10–14 años) → entrar a una zona → completar los 5 desafíos (3 retos por desafío) → obtener un Sello de Valor → reunir los cinco sellos → desbloquear la **Carta Sellada** y descubrir el mensaje final.

## Reglas comunes
- **Estructura definitiva:** 5 zonas × 5 desafíos por zona × 3 retos por desafío = **15 retos por zona** y **75 en total**, los mismos para todos los jugadores. La interfaz muestra «Zona», «Desafío» y «Reto», con el avance correspondiente.
- **Dos modos por edad.** Comparten retos, respuestas y explicaciones; cambia el apoyo:
  - **Fácil (5–9 años, con pistas):** pista escrita al fallar, señales y ritmo más lento en los formatos dinámicos, rompecabezas de 2×2, 3 diferencias y símbolo guía en la Carta Sellada.
  - **Normal (10–14 años, sin pistas):** mensaje de ánimo en lugar de la pista, rompecabezas de 3×3, 5 diferencias y `?` en la Carta Sellada.
  - **En los dos modos:** la consigna se lee sola al abrir cada reto (si «Lectura en voz alta» está activa) y se puede repetir con el botón de audio.
  - «Ver ayuda» está disponible en los dos modos.
- **Comprobación:** Las rondas de una sola respuesta se comprueban al tocar. Las que reúnen varias elecciones se comprueban con «Listo». Antes de confirmar, el niño puede corregir sus elecciones.
- **Acierto, error y pista opcional:** Un acierto muestra una explicación breve y habilita «Continuar». Un error permite reintentar; la pista escrita (`hint`) solo se muestra en Fácil; en Normal aparece qué revisar o un mensaje breve de ánimo. Tras dos intentos fallidos se ofrece «Ver ayuda», que resuelve el siguiente paso o muestra la respuesta para que el niño la reproduzca.
- **Progreso por modo:** Un desafío se completa al resolver todos sus retos, incluso con ayuda. El avance se guarda **de forma separada para cada modo** (`progreso_junior.json` y `progreso_senior.json`). Al completar todos los desafíos de la zona, el **Sello de Valor** pasa al cuaderno y se desbloquea la zona siguiente. Los desafíos completados se pueden repetir.
- **Accesibilidad:** Botones grandes, consigna breve, audio opcional, interacción de dos toques para seleccionar y colocar, y opción de jugar sin tiempo.

## Tiempo y puntuación
- **Reloj por desafío:** suma el tiempo de sus retos según el formato y el modo; Fácil siempre da más que Normal. Se ve como reloj de arena con los segundos que quedan y avisa en los últimos 15.
- **Cuándo empieza:** en cada reto, al terminar la lectura automática de la consigna o cuando el niño toca el reto para jugar, lo que ocurra primero. Sin lectura en voz alta, solo empieza con ese toque.
- **Cuándo se detiene:** en la pausa y mientras se lee la explicación del acierto.
- **Tiempo agotado:** se repite el desafío desde el primer reto, con un 25 % más de tiempo cada vez. Un desafío ya completado no se pierde.
- **Puntos por reto:** 100 sin errores, 70 con un error, 50 con dos o más y 30 con «Ver ayuda». Sin errores ni ayuda se suma un premio por rapidez de hasta 50.
- **Sin trucos:** «Reiniciar» no borra los errores, y salir del desafío conserva el tiempo y los errores.
- **Estrellas por desafío:** dependen de los errores sumados de sus tres retos, no de los puntos ni de la rapidez. 3 con un error como máximo y sin «Ver ayuda»; 2 con hasta tres errores y «Ver ayuda» en un solo reto como máximo; 1 al completarlo de cualquier otra forma.
- **Mejor resultado:** se guardan los mejores puntos y las mejores estrellas de cada desafío, separados por modo. Repetir solo puede mejorarlos.
- **Rangos:** Ayudante de campo (0), Explorador (1500), Descubridor (3000), Arqueólogo (4500) y Gran Arqueólogo (6500 y las 75 estrellas: si falta una, se queda en Arqueólogo). El máximo es 11 250, o 7500 sin tiempo.
- **«Jugar sin tiempo»:** en «Opciones». Quita el reloj y el premio por rapidez.
- **No bloquea nada:** las zonas, los sellos y la Carta Sellada no dependen del puntaje.

## Datos para preparar una ronda
Zona, desafío, orden del reto, tipo de reto, consigna, solución, pista opcional (`hint`), explicación del acierto y recursos visuales o de audio. El banco completo de los 75 retos y los textos exactos de la Carta Sellada viven en `docs/Planificacion_Trivias_EBV_2026.md`.

---

## Los formatos de los retos

Las zonas usan 9 formatos dinámicos (del 13 al 21), una vez cada uno por zona, y 8 de los clásicos. «Encuentra en la escena», «Escoge la mejor opción», «Pareo» y «Elige todas las que encajan» siguen disponibles en el juego, pero el contenido actual no los usa. Los dos modos usan el mismo contenido; solo «Rompecabezas» y «Encuentra las diferencias» cambian de tamaño o cantidad.

### Explorar y elegir

#### 1. Encuentra en la escena
- **Cómo se juega:** El niño toca elementos dentro de una ilustración. Cada objetivo encontrado queda rodeado por un óvalo ajustado a su forma y aparece un contador.
- **Regla de acierto:** Completa al encontrar todos los objetivos. Volver a tocar uno marcado conserva el progreso. Una zona equivocada puede activar una pista visual.

#### 2. Arma la escena
- **Cómo se juega:** Arrastra cada pieza hasta la ilustración. Al soltarla, va al espacio más cercano; si queda lejos de todos, regresa a la bandeja. Los espacios no se señalan con contornos ni números. Puede volver a moverla o quitarla antes de pulsar «Listo». Se usa como **reto final (Desafío 5, Reto 3)** de cada zona.
- **Regla de acierto:** Todas las piezas requeridas deben ocupar lugares válidos. Si dos piezas son intercambiables, se acepta cualquier colocación equivalente. Puede incluir una pieza distractora. Cuando el lugar no importa (`any_place`: `N4-P5-E3` y `N5-P5-E3`), basta con poner las piezas que pertenecen: se sueltan en cualquier parte de la ilustración y van al espacio libre más cercano.

#### 3. Escoge la mejor opción
- **Cómo se juega:** Elige una de dos o tres tarjetas, con texto breve o dibujos. También cubre variantes ágiles como *Semáforo de decisiones* y *Verdadero o Falso*.
- **Regla de acierto:** Hay una sola respuesta válida.

#### 4. ¿Quién o qué es?
- **Cómo se juega:** Escucha o lee una pista y toca el retrato del **personaje bíblico** (Aarón, Moisés, Jesús) o la ilustración del **objeto/lugar sagrado** (Santuario, Lugar Santísimo, mitra, Propiciatorio, Día de la Expiación, Gafas del Perdón, Monte Sinaí, Vara de Aarón, Maná, la Biblia).
- **Regla de acierto:** La pista identifica de forma inequívoca una tarjeta entre las opciones disponibles. Cada tarjeta lleva su nombre visible o narrado. Las tarjetas son grandes y se reparten en cierto desorden, con un solape leve que no tapa ninguna imagen.

### Relacionar, ordenar y completar

#### 5. Pareo
- **Cómo se juega:** Toca una tarjeta de cada grupo. Las parejas correctas quedan unidas; una combinación equivocada se suelta y permite volver a elegir. Las tarjetas llevan solo texto claro y breve.
- **Regla de acierto:** Termina cuando se forman todas las parejas (hasta 4).

#### 6. Ordena la historia
- **Cómo se juega:** Toca tres o cuatro viñetas para ponerlas en orden cronológico antes de pulsar «Listo».
- **Regla de acierto:** La fila debe seguir la secuencia de la historia. Si hay un error, se señala la primera posición que conviene revisar.

#### 7. Ordena la palabra
- **Cómo se juega:** Toca las letras para llenar las casillas (hasta 8 letras). Toca una casilla ocupada para devolver su letra.
- **Regla de acierto:** Al pulsar «Listo», la secuencia coincide con la palabra. Letras repetidas son intercambiables y las tildes se muestran en las fichas.

#### 8. Completa la frase
- **Cómo se juega:** Lee o escucha una frase corta o versículo y toca una de las palabras para llenar el espacio.
- **Regla de acierto:** La palabra completa el sentido y coincide con la enseñanza. Al acertar se muestra la frase entera.

### Seleccionar, contar, decidir y observar

#### 9. Elige todas las que encajan
- **Cómo se juega:** Marca o desmarca tarjetas y pulsa «Listo» al terminar. Las tarjetas llevan solo texto claro y breve.
- **Regla de acierto:** La selección debe incluir todos los elementos válidos. Si faltan o sobran tarjetas, la pista indica qué revisar.

#### 10. Cuenta y reparte
- **Cómo se juega:** Usa «−» y «+» para quitar o añadir fichas en una o más canastas antes de pulsar «Listo».
- **Regla de acierto:** Cada recipiente debe quedar con la cantidad exacta solicitada.

#### 11. ¿Qué harías tú?
- **Cómo se juega:** Se presenta una situación cotidiana (en casa, la escuela o la iglesia), con dibujo opcional. El niño elige la acción que refleja el valor de la zona entre 2 o 3 opciones, que pueden incluir una excusa común.
- **Regla de acierto:** Hay una única acción coherente con el valor bíblico de la zona.

#### 12. Encuentra las diferencias
- **Cómo se juega:** Se muestran dos versiones de una misma ilustración (arriba/abajo en retrato o lado a lado en ancho). El niño toca los detalles distintos en la ilustración modificada hasta completar el contador (3 diferencias grandes en Fácil; 5 sutiles en Normal).
- **Regla de acierto:** Completa al marcar todas las diferencias. Volver a tocar una ya hallada conserva el progreso. Cada hallazgo se rodea con un óvalo, sin ganchos ni textos. Reutiliza la lógica de objetivos y contador de «Encuentra en la escena».

### Pruebas dinámicas

Equivocarse tiene una consecuencia leve, para que no se toque todo al azar, pero siempre se puede recuperar: nunca hay fin de juego ni se reinicia la pantalla. En Fácil se añaden señales y un ritmo más lento.

#### 13. Atrapa en la canasta
Mover la canasta para atrapar lo que encaja con la consigna. Un error resta 1 acierto (mínimo 0); lo que cae al suelo no penaliza. Termina al llegar a la meta. Empieza con el primer toque y se detiene en la pausa.

#### 14. Revienta burbujas
Tocar solo las burbujas que encajan mientras suben. Mismas reglas que la canasta.

#### 15. Inspector con sello
Clasificar una pila de tarjetas en dos grupos, deslizando cada una o tocando su sello. Al acertar aparece enseguida la siguiente; una tarjeta mal clasificada vibra y vuelve al centro tras una breve espera. Al clasificar la última, el reto termina solo, sin pulsar «Continuar».

#### 16. Busca en la oscuridad
Mover la luz por una escena a oscuras y mantenerla sobre cada objetivo, o tocarlo cuando ya se ve. Cada hallazgo se marca solo con un círculo. Tocar en la oscuridad no es un error.

#### 17. Excavación de arena
Un solo terreno grande cubierto de arena esconde los tres objetos mezclados, sin recuadros ni nombres. Se frota para desenterrarlos y se toca el que pide la consigna. Frotar nunca es un error.

#### 18. Memorama
Voltear cartas de dos en dos hasta unir las 3 o 4 parejas. Solo cuenta como error olvidar una pareja ya vista.

#### 19. Candado antiguo
Girar tres ruedas hasta la combinación correcta y pulsar «Listo». Las correctas quedan fijas. Si las ruedas forman una frase, se lee encima del candado.

#### 20. Flujo de agua
Girar losetas hasta que el agua llegue a la meta. No hay errores; tras varios giros se ofrece ayuda.

#### 21. Rompecabezas
Colocar todas las piezas, que se pueden intercambiar, y pulsar «Listo». Las correctas quedan fijas.

---

## Diseño visual del mapa y las cinco zonas

### Vista general
Mapa ilustrado en 2D y en vertical, visto desde arriba como una hoja de cuaderno de campo de época bíblica. El recorrido avanza de abajo hacia arriba desde **El Campamento Base** hasta **El Santuario**.

*(Las ilustraciones definitivas del mapa general y las cinco zonas descritas abajo se encuentran en `assets/mapa/`.)*

### Las cinco zonas de la expedición

1. **El Campamento Base** *(Zona 1 · Los Querubines · Sello: Reverencia · Éxodo 25:18–22 · Símbolo: Dos alas)*
   - **Visual:** Punto de partida al pie del mapa. Tiendas de tela clara, fogatas suaves, vasijas de barro y caminos de tierra rodeados de piedras bajas y palmeras lejanas.
   - **Narrativa:** Antes de adentrarse en el desierto, los exploradores aprenden a preparar su corazón y acercarse a lo sagrado con respeto y reverencia.

2. **El Valle de las Aguas** *(Zona 2 · El Propiciatorio · Sello: Perdón · Éxodo 25:21–22; Hebreos 4:16 · Símbolo: Tapa dorada)*
   - **Visual:** Valle cálido atravesado por un arroyo de aguas claras que cae entre rocas lisas, con un puente rústico de madera, vegetación fresca y tonos azul turquesa.
   - **Narrativa:** Cruzar las aguas frescas marca limpieza y descanso; los exploradores descubren que Dios ofrece su perdón y una nueva oportunidad.

3. **La Cumbre de Piedra** *(Zona 3 · Las Tablas de la Ley · Sello: Amor y Respeto · Éxodo 20:1–17; Juan 14:15 · Símbolo: Dos tablas)*
   - **Visual:** Sendero en zigzag por laderas escarpadas y terrazas de piedra alta hasta un mirador rocoso cerca de las nubes, enmarcado por dos grandes peñascos.
   - **Narrativa:** Desde lo alto de la montaña, los exploradores comprenden que los mandamientos de Dios son un cerco protector que guía con amor y respeto.

4. **El Oasis Escondido** *(Zona 4 · La Vara de Aarón · Sello: Servicio · Números 17:1–10 · Símbolo: Rama florida)*
   - **Visual:** Rincón lleno de vida entre rocas secas: pequeño manantial rodeado de palmeras, brotes verdes y ramas de almendro en flor con toques blanco y rosa.
   - **Narrativa:** Así como la vida brota en el desierto, Dios hace florecer el corazón dispuesto a servir con humildad.

5. **El Santuario** *(Zona 5 · El Maná · Sello: Confianza · Éxodo 16:4–32; Juan 6:35 · Símbolo: Canasta)*
   - **Visual:** En lo más alto del mapa, dunas doradas iluminadas por luz cálida se abren frente a una explanada donde se alza el Tabernáculo rodeado por su cerco de lino blanco.
   - **Narrativa:** Destino final de la expedición. Tras confiar en la provisión diaria de Dios, los exploradores reúnen el quinto sello y desbloquean la Carta Sellada.

---

## Los 5 Sellos de Valor y el Desenlace (La Carta Sellada)

- **Estados de los desafíos:** Bloqueado (candado), Disponible (contorno destacado), En curso (indicador de avance) y Completado (marca de verificación, repetible).
- **Recompensa por zona:** Completar los 5 desafíos de una zona entrega su **Sello de Valor** (*Reverencia, Perdón, Amor y Respeto, Servicio, Confianza*), que se guarda en el cuaderno de campo.
- **Desbloqueo de la Carta Sellada:** Al reunir los 5 Sellos de Valor, desde el cuaderno o al terminar **El Santuario** se abre la **Carta Sellada**. En lugar de abrir un cofre físico, la carta presenta 5 frases sobre el carácter de Jesús con espacios sellados. El niño coloca cada Sello de Valor en su frase correspondiente (con contornos guía de los símbolos en Fácil; solo por lectura en Normal).
- **Revelación del mensaje final:** Al encajar el quinto sello, la carta se despliega y revela el mensaje final —«Una promesa de amor para ti»—, leído en voz alta esa primera vez, y muestra que el mayor tesoro es Jesús mismo, su amor por el niño y el hogar eterno que le prepara en el cielo. Una vez desbloqueada, la carta puede volver a leerse o escucharse desde el cuaderno y el mapa.
