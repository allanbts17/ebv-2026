# EBV 2026 · El cofre del tesoro
## Informe para retomar el proyecto desde cualquier dispositivo

### Idea y recorrido
Juego infantil de la Escuela Bíblica de Vacaciones 2026 para Android y navegador, incluida la PWA. Los niños son arqueólogos que buscan un tesoro. El recorrido tiene cinco niveles, uno por tema del programa, y la interfaz habla de niveles, puntos y ejercicios. Cada nivel contiene varios puntos. Un punto encadena ejercicios de distintos tipos. Completar todos los puntos revela una pista, que se guarda en el cuaderno de campo. Las cinco pistas abren la búsqueda final. El cofre contiene un mensaje, versículo o enseñanza.

Los cinco temas giran alrededor del Arca del Pacto. Las zonas del mapa son escenarios ilustrados de una expedición. El Arca y los relatos bíblicos se presentan dentro de los ejercicios. Escalando, un juego anterior, sirve para consultar el flujo de avance y las rondas. La arquitectura nueva se diseña según las necesidades del juego y prioriza la calidad del código.

### Niveles de la expedición

| Nivel | Tema y enseñanza | Zona propuesta |
|---|---|---|
| 1 | Querubines y reverencia. Éxodo 25:18–22. | Patio de las Alas, con un relieve de alas enfrentadas. |
| 2 | Propiciatorio y perdón. Éxodo 25:21–22 y Hebreos 4:16. | Galería de la Tapa, un corredor hacia una mesa de exploración. |
| 3 | Tablas de la Ley, amor y respeto. Éxodo 20:1–17 y Juan 14:15. | Terraza de las Tablas, con dos plataformas escalonadas. |
| 4 | Vara de Aarón, servicio y liderazgo. Números 17:1–10. | Sendero de los Brotes, entre rocas claras. |
| 5 | Maná, confianza y gratitud. Éxodo 16:4–32 y Juan 6:35. | Dunas del Maná, con huellas y canastas. |

### Mapa e interacción
Mapa vertical 2D, visto desde arriba como una página ilustrada del cuaderno. Un sendero parte del campamento y conecta las cinco zonas numeradas. Tocar una zona abre su vista ampliada. Los puntos se muestran como estacas numeradas a ambos lados del camino. Cada uno puede estar bloqueado, disponible, en curso o completado. Los números, los candados y las marcas de progreso son controles de Godot. Los fondos conservan su proporción y las áreas táctiles se calculan sobre el rectángulo visible de la imagen.

### Los diez formatos de trivia

| Tipo | Cómo funciona |
|---|---|
| Escoge la mejor opción | Tocar la única tarjeta correcta entre dos o tres. Puede ser una situación ilustrada de la vida diaria. |
| Pareo | Tocar una tarjeta de cada grupo para relacionarlas. Las parejas correctas quedan unidas. |
| Ordena la palabra | Colocar fichas de letras para formar la palabra. Se pueden retirar antes de confirmar. Ejemplo: MANÁ. |
| ¿Quién es? | Leer o escuchar una pista y tocar el retrato correcto. Ejemplo: «Mi vara floreció». |
| Ordena la historia | Acomodar las viñetas de un relato antes de confirmar. Ejemplo: la historia de las varas. |
| Encuentra en la escena | Tocar los objetivos dentro de una ilustración. Ejemplo: los dos querubines del Arca. |
| Arma la escena | Seleccionar una pieza y tocar su lugar. Ejemplo: tapa y querubines sobre la base del Arca. |
| Elige todas las que encajan | Marcar las tarjetas correctas y pulsar «Listo». Ejemplo: brotes, flores y almendras. |
| Completa la frase | Tocar la palabra que completa una frase breve. Ejemplo: «Yo soy el pan de ___». |
| Cuenta y reparte | Añadir o quitar fichas hasta alcanzar la cantidad pedida. Ejemplo: la porción doble del maná. |

Reglas comunes del GDD. Consignas breves, botones grandes, audio opcional, sin cronómetro y ayuda tras equivocarse. Resolver con ayuda cuenta para el avance. Los puntos completados se pueden repetir. El diseño prevé guardar el avance de los ejercicios.

### Arte y archivos
El arte usa una estética de cuaderno arqueológico infantil, gouache y tonos arena y terracota. Se generaron el mapa general, el Patio de las Alas, el Arca completa y cuatro piezas transparentes: base, tapa y dos querubines. Para armar el Arca se usa el conjunto de piezas coordinadas. La ilustración completa se usa para encontrar detalles. Las otras cuatro vistas ampliadas están pendientes. Las imágenes adjuntas en PNG sirven para consulta. Los WebP de producción y los PNG fuente del mapa se localizan mediante CLAUDE.md.

El GDD editable contiene las reglas completas y el diseño del mapa. CLAUDE.md contiene el traspaso técnico, rutas, criterios de código y el orden de implementación. BITACORA.md registra hitos mayores. Las rutas absolutas de ambos documentos corresponden a la PC donde se desarrolla el juego. El código vive en el proyecto Godot ebv-2026.

### Implementación y estado comprobado en la bitácora
Usar Godot 4, GDScript tipado, 2D y Compatibility. Desarrollar una trivia a la vez en el laboratorio con datos ficticios y verificar su comportamiento antes de encadenar formatos. Aplicar POO y SOLID con escenas enfocadas, datos separados, composición y señales tipadas. El CLAUDE.md indica usar los skills instalados de alexmeckes/godot-claude-skills cuando estén disponibles.

El último hito registrado es «Escoge la mejor opción». La escena principal abre el laboratorio con dos ejemplos ficticios. La bitácora registra 29 comprobaciones de escritorio, entre ellas error, pista, segundo intento, ayuda, acierto, reinicio y protección contra el doble avance. También registra revisión visual en formato vertical y ventana ancha. El paso siguiente registrado es Pareo. La exportación web/PWA y la prueba táctil de Android seguían pendientes en ese hito.

### Decisiones abiertas
Cinco puntos por nivel y tres ejercicios por punto forman un ejemplo de 25 puntos y 75 ejercicios. La dificultad y distribución definitivas siguen abiertas. La búsqueda con cinco fragmentos que forman un mapa es una propuesta. El mensaje o versículo final todavía se puede elegir.

Para continuar desde el móvil, abre un chat en «EBV 2026 · El cofre del tesoro» y usa este informe y el GDD como contexto. Ejemplo: «Continuemos el GDD de EBV. Quiero definir los ejercicios del Patio de las Alas usando el informe y el GDD del proyecto».