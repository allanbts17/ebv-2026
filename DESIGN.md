# EBV 2026 · Guía de diseño visual

**Versión 0.18 · 24 de diciembre de 2026**

Documento vivo de identidad e interfaz de **El Cofre de los Tesoros**. Define cómo debe verse y sentirse el juego; no sustituye las reglas del GDD ni las instrucciones técnicas de Godot.

## 1. Alcance y decisiones

- **Público:** niños de 6 a 12 años. Aventura bíblica de exploración arqueológica, alegre, cálida y accesible; ni demasiado infantil para los mayores ni intimidante para los pequeños.
- **Dirección visual aprobada:** ilustración 2D de apariencia vectorial, caricaturesca y de detalle intermedio (formas claras, capas de color, sombras discretas, contornos definidos y profundidad por superposición). Se sustituye progresivamente la apariencia de acuarela/gouache. Evitar el minimalismo extremo, la textura pictórica, el render 3D brillante y el exceso de adornos. Mantener la aventura cálida, arena, terracota, verdes y turquesas, con una UI de juego casual legible.
- **Identidad:** dos niños exploradores como guías, no personajes adultos. Usar el material oficial aportado por Allan; conservar sus rasgos, ropa, accesorios, colores distintivos, silueta y postura de referencia. Allan aprobó adaptar su acabado a la estética vectorial el 24 de diciembre de 2026; no autoriza cambiar su diseño ni los originales del logo y la portada.
- **Plataformas:** Android y navegador/PWA; orientación vertical, con área de juego centrada en ventanas anchas.
- **Proceso:** presentar una pantalla a la vez en el prototipo HTML, sin cambios en GitHub durante la revisión. La confirmación expresa de Allan o su solicitud de avanzar a la siguiente pantalla aprueban la pantalla actual; solo entonces guardar la referencia y actualizar este documento en GitHub. No implementar escenas o lógica de Godot sin solicitud explícita.

### Estado de decisiones

| Decisión | Estado |
|---|---|
| Paleta, contraste por tipo de fondo y familia de botones/tarjetas | Aprobados para avanzar |
| Tipografías Lilita One, Baloo 2 y Luckiest Guy | Aprobadas para avanzar |
| Recursos externos de marcadores y recompensas de la muestra | Aprobación provisional; sustituibles tras revisión |
| Logo original con los dos niños exploradores | Preferido y seleccionado para portada |
| Composición de la pantalla de inicio | Aprobada al avanzar a la siguiente pantalla |
| Alternativas de logo (madera/dorado, amarillo, naranja/amarillo, amarillo sobre azul) | Opciones de reserva, sin destino final aprobado |
| Nueva dirección vectorial y adaptación de Mateo y Sofía | Aprobada el 24 de diciembre de 2026 — [muestra de Oasis](docs/design/prototypes/oasis-vectorial-aprobado.webp) |
| Mapa general | Composición aprobada el 17 de diciembre de 2026; nuevo arte integrado en etapa 2, pendiente de revisión visual final |
| El Campamento Base (vista de zona) | Aprobado el 17 de diciembre de 2026 |
| Diez formatos de reto | Aprobados el 17 de diciembre de 2026 |
| Cuatro vistas de zona restantes, cuaderno, pistas y final | Aprobados visualmente el 17 de diciembre de 2026 |

## 2. Identidad, arte y logo

- Logo de portada: `res://assets/branding/logo-exploradores.webp`, que incluye a los dos niños y el lema «Una promesa de amor para ti». Conservar proporción, no deformar ni recortar los personajes o el lema. Usar en fondo claro que favorezca su lectura.
- Fuera de la portada, usar las versiones adaptadas aprobadas `assets/personajes/mateo/base.webp` y `assets/personajes/sofia/base.webp` con transparencia; las expresiones futuras deben seguir este mismo acabado. Mantener los archivos de branding originales y su animación. No crear versiones nuevas del personaje sin revisión.
- Los logos alternativos aportados se muestran en el prototipo, pero no forman todavía parte del conjunto aprobado del repositorio. Su uso en carga, cabeceras u otras pantallas requiere revisión.
- Mapas integrados (los seis fondos ya tienen el acabado vectorial de detalle intermedio; el Oasis es la referencia aprobada y los otros cinco son propuestas integradas en la rama de revisión): `assets/mapa/mapa-general.webp`, `assets/mapa/mapa-campamento-base.webp`, `assets/mapa/mapa-valle-aguas.webp`, `assets/mapa/mapa-cumbre-piedra.webp`, `assets/mapa/mapa-oasis-escondido.webp` y `assets/mapa/mapa-santuario.webp`; ilustración y piezas del Arca en `assets/arca/`. Usar estos archivos del repositorio, sin reemplazarlos por fondos de prueba. Mantener proporciones y la correspondencia de cada gráfico con su función.
- Conservar los originales en el historial de Git y proteger los archivos de branding. El estilo vectorial describe el acabado gráfico; los mapas y personajes aprobados son ilustraciones rasterizadas, no archivos SVG editables. No vectorizar artificialmente ilustraciones complejas. Usar SVG editable para componentes gráficos escalables y PNG/WebP para arte rasterizado. No ampliar un raster suponiendo que es vectorial.

### Migración visual por etapas (24 de diciembre de 2026)

Referencia canónica: [pantalla Oasis Escondido con los dos guías adaptados](docs/design/prototypes/oasis-vectorial-aprobado.webp). Los guías adaptados se muestran decorativamente en las esquinas inferiores de las zonas si hay espacio sin cubrir controles; se reducen o se omiten cuando no caben. No cambian el flujo ni introducen controles. Arte original del evento suministrado por Allan; adaptaciones mediante generación de imagen a partir de esos originales, revisadas por Allan. No son recursos de terceros descargados.

| Etapa | Alcance | Validación |
|---|---|---|
| 1 · Personajes y mapa piloto | Nuevas bases transparentes para diálogo; Oasis Escondido con cinco desafíos recalibrados. Conservar portada y branding originales. | Importación y rig en Godot; Allan revisó la PWA de etapas 1–3A y autorizó continuar; parpadeo vectorial pendiente. |
| 2 · Resto de mapas | Campamento, Valle de las Aguas, Cumbre de Piedra, Santuario y mapa general. Integrados en rama de revisión, con los 25 desafíos recalibrados contando el Oasis. [Registro de fondos y coordenadas](docs/design/mapas-vectoriales.md). | Importación y geometría aislada verificadas; Allan revisó la PWA de etapas 1–3A y autorizó continuar; comprobar hitboxes en distintos dispositivos. |
| 3 · Objetos, iconografía y retos | 3A: seis iconos de aventura, 18 tarjetas de objetos y canasta compartida integrados en rama de revisión. 3B1: 18 tarjetas de retratos/lugares y 8 escenas de rompecabezas/linterna migradas, con anclas revisadas. [Registro de escenas y tarjetas](docs/design/escenas-tarjetas-vectoriales.md). 3B2: 34 recursos de Arca, montaje y diferencias migrados; seis conjuntos de zonas recalibrados, dimensiones y soluciones preservadas. [Registro de montaje y diferencias](docs/design/montaje-diferencias-vectoriales.md). 3C: metas, cinco símbolos de sellos, reloj, estrellas y elementos de dinámicas migrados; [registro](docs/design/dinamicas-vectoriales.md). [Registro de objetos](docs/design/objetos-vectoriales.md). | Transparencia, escala/lectura, licencias y estados funcionales. |
| 4 · Interfaz y pantallas | Familia compartida rediseñada: 18 SVG, tema, barras y tarjetas de estados, medallones, ventanas, retos, cuaderno, puntuación, Carta Sellada, diálogos, navegación y auxiliares. Guías adaptados en las cinco zonas, sin ocupar zonas táctiles. [Registro de etapa 4](docs/design/interfaz-vectorial.md). | Beta integrada para revisión de Allan; conservar tamaños y semántica, comprobar pantallas en dispositivos. |
| 5 · Pulido | Expresiones y parpadeos adaptados, animaciones, transiciones y optimización. | Regresión completa Godot, web y celulares; no publicar hasta revisión. |

Reglas de arte: formas redondeadas y siluetas distinguibles, 2–3 tonos por superficie, luz consistente, vegetación y rocas con pocos detalles intencionales; caminos claros, objetos de juego visibles, fondos sin textos ni medallones incrustados. **Geografía orgánica:** priorizar la asimetría natural sobre la repetición decorativa. Las mesetas tienen alturas, tamaños y siluetas diferentes; los acantilados presentan salientes y estratos irregulares. Los senderos combinan tramos diagonales, curvas de radios y longitudes variables y descansos diferentes, sin ondulaciones uniformes ni terrazas concéntricas. Los ríos alternan pozas, estrechamientos y orillas disparejas. Conservar el estilo vectorial de detalle intermedio (no fotorealismo) y una ruta única y continua, con los desafíos legibles. Mantener paleta y fuentes actuales durante la transición. Mantener 756 × 1344 como lienzo operativo de mapas hasta aprobar una subida de resolución. Los personajes conservan los lienzos de los rigs (Mateo 356 × 720; Sofía 316 × 720), alfa y apoyo inferior. No reutilizar los parches de ojos del acabado anterior sobre las bases adaptadas: el rig conserva respiración y gestos, y su parpadeo queda pendiente hasta disponer de parches alineados. La portada conserva su parpadeo original.

## 3. Sistema de color

La fuente de valores exactos es [`assets/ui/palette.json`](assets/ui/palette.json). Los botones de etapa 4 usan dos planos de color (superior e inferior), relieve corto y texto separado del dibujo; los valores de la paleta se conservan.

| Botón | Superior | Inferior | Borde/sombra | Texto | Contraste mínimo de extremos* |
|---|---|---|---|---|---:|
| Dorado | `#FFD988` | `#F5B83D` | `#B77B23` | `#594332` | 5.19:1 |
| Azul | `#237DA2` | `#176C91` | `#104B68` | `#FFFFFF` | 4.64:1 |
| Verde | `#397D32` | `#32772D` | `#22551F` | `#FFFFFF` | 5.06:1 |
| Coral | `#B94E32` | `#B3452B` | `#80301D` | `#FFFFFF` | 5.00:1 |
| Neutro | `#FFF2D6` | `#E7D5B5` | `#A68A62` | `#594332` | 6.41:1 |

| Tarjeta | Fondo | Borde | Texto |
|---|---|---|---|
| Normal | `#FFFDF4` | `#D8BB8A` | `#594332` |
| Seleccionada | `#D9F3FF` | `#36A5CE` | `#123347` |
| Correcta | `#E1F3D4` | `#65B957` | `#173B19` |
| Incorrecta | `#FFE1D5` | `#EF7957` | `#542218` |
| Ayuda | `#FFF1B3` | `#E8A72B` | `#594332` |

- **Regla explícita de Allan:** no usar chocolate sobre azul, verde o coral oscuros; usar blanco. Chocolate sobre dorado, crema y fondos arena claros. Para tarjetas coloreadas usar los tonos oscuros propios arriba.
- Botón dorado: acción principal. Azul: continuar, información o navegación contextual. Verde: confirmación/acierto. Coral: error o acción que requiere atención. Neutro: secundario o deshabilitado según contexto. Evitar confundir error con una acción primaria.
- No indicar un estado solo por color: incluir icono, texto o forma diferenciable. Una ilustración movida detrás del texto no debe comprometer su lectura.
- *Los ratios anteriores se calcularon con los colores nominales; son referencia, no certificación de accesibilidad. Objetivo: al menos 4.5:1 para texto normal y 3:1 para texto grande e indicadores esenciales; verificar el render real, transparencias y estados deshabilitados. No aclarar los botones oscuros sin recalcular el contraste.*

## 4. Tipografía

Fuentes locales: `assets/ui/fonts/` (no depender de Google Fonts ni de internet durante el juego).

| Familia | Uso | Archivos |
|---|---|---|
| Lilita One | Títulos, acciones principales y encabezados cortos | `lilita-one-400.ttf` |
| Baloo 2 | Consignas, respuestas, botones secundarios, progreso y textos | `baloo-2-400.ttf`, `baloo-2-600.ttf`, `baloo-2-700.ttf` |
| Luckiest Guy | Celebraciones breves y expresivas; uso moderado | `luckiest-guy-400.ttf` |

Mantener frases cortas, mayúsculas/minúsculas naturales y soportar las tildes, ñ y signos de apertura del español. No usar fuentes decorativas para las preguntas largas. Evitar texto de interfaz incorporado a las imágenes; usar Label, RichTextLabel o Button.

**Punto de partida recomendado (no medida aprobada):** en el viewport lógico 720 × 1280, títulos 44–56 px, consigna 34–42 px, respuestas 30–36 px, texto secundario 24–28 px. Ajustar en función del contenido real y revisar legibilidad al escalar. No reducir texto hasta volverlo ilegible para resolver desbordamientos.

## 5. Componentes reutilizables

| Directorio dentro de `assets/ui/` | Recurso |
|---|---|
| `buttons/` | Fondos SVG gold, blue, green, coral, neutral; no incluyen texto |
| `cards/` | SVG normal, selected, correct, wrong, help |
| `icons/` | Navegación y feedback SVG |
| `markers/` | Medallones de desafío disponible, completado y bloqueado; original editable |
| `rewards/` | Cofre, estrella, pergamino, libro, candado y brújula; PNG transparentes 512 × 512 de apariencia vectorial; alternativas SVG históricas para estrella y cofre |
| `fonts/` | Fuentes locales |
| `licenses/` | Licencias y procedencia de recursos externos |

- Usar los recursos actuales de la muestra, no los medallones o recompensas de la primera propuesta descartada. La selección combina medallones vectoriales y los seis objetos de aventura regenerados con la estética aprobada; las fuentes Grab3D anteriores quedan registradas como antecedente histórico. Revisar [fuentes y licencias](assets/ui/licenses/rewards-SOURCES.txt).
- Marcadores: disponible, completado y bloqueado deben distinguirse por icono/forma/etiqueta. El estado «en curso» emplea el medallón disponible con resplandor suave y etiqueta explícita. Los números de zona/desafío son datos de UI, no dibujarlos dentro de una copia de la imagen.
- Botones: normal, presionado, foco y deshabilitado. Añadir respuesta visual al toque, mantener texto legible y evitar activar un control deshabilitado.
- Tarjetas de respuesta: normal, seleccionada, correcta, incorrecta y ayuda. Usar mensajes alentadores; el error no debe avergonzar ni detener permanentemente el avance.
- Conservar archivos fuente y licencias; si se incorpora otro recurso, registrar autor, URL, licencia, formato y adaptaciones. No asumir que un recurso gratuito permite uso comercial o redistribución.

## 6. Composición y adaptación a pantallas

- Godot 4.8, 2D, Compatibility. Configuración actual en `project.godot`: viewport lógico 720 × 1280 (9:16), override 540 × 960, modo `canvas_items`, aspecto `expand`. No cambiar estos valores sin revisar el efecto en otras escenas.
- Diseñar para retrato y centrar/limitar el área jugable en navegador ancho. Respetar áreas seguras, márgenes y barras del dispositivo. No estirar el mapa o el arte para llenar una relación de aspecto distinta.
- Utilizar Control, contenedores, anclas, tamaños mínimos y Theme reutilizable. Evitar coordenadas de pantalla rígidas. Para botones y tarjetas, adaptar SVG con márgenes de nueve segmentos (StyleBoxTexture o equivalente) si se redimensionan; revisar el tamaño de rasterización e importaciones SVG en distintas densidades.
- Mantener objetivos táctiles amplios y separados (recomendación: al menos 48 unidades CSS/dp en pantalla final, idealmente más para acciones principales; comprobar conversión desde las unidades lógicas de Godot). No hacer depender acciones esenciales de hover o de un gesto complejo.
- Mapa e ilustraciones interactivas: calcular los hitboxes en relación con el rectángulo visible de la imagen, conservando la proporción. Los medallones y las áreas táctiles se superponen mediante nodos. No incrustar progreso ni estados en los fondos.
- Una acción principal claramente reconocible por pantalla, navegación predecible y sin barras o rótulos redundantes. Texto breve, iconos con función clara.
- Animaciones (en Godot, `JuiceFx`; pendientes de la revisión de Allan): el botón se hunde 0,07 s y vuelve con un rebote; las entradas crecen y se funden en 0,28 s, en cadena; el cambio de pantalla es un velo crema breve; el error es un vaivén suave y las celebraciones usan destellos dorados o confeti. Sin parpadeos ni movimientos que impidan leer, bloqueen toques o cambien el tamaño del texto. «Menos movimiento», en «Opciones», deja solo fundidos de 0,1 s. El audio nunca es obligatorio.

## 7. Experiencia de juego y accesibilidad

- Mantener la terminología del GDD: «zona», «desafío» y «reto». Una expedición de cinco zonas; cada zona contiene desafíos y cada desafío, retos; completar una zona entrega un Sello de Valor. Los cinco sellos abren la Carta Sellada.
- Consignas claras en español, audio opcional, reloj por desafío o modo «Jugar sin tiempo», ayudas tras equivocarse, reintento y repetición de desafíos completados. Resolver con ayuda cuenta para avanzar según el GDD.
- Acierto: mostrar estado claro y una acción «Continuar». Error: orientar para volver a intentar; no penalizar ni usar mensajes negativos. Evitar doble avance por pulsaciones repetidas.
- No exigir distinguir verde/rojo para saber si se acertó; mostrar símbolos/texto. Mantener foco visible, usar nombres accesibles y probar ratón y toque.
- No cambiar reglas, número de desafíos, número de retos o contenido bíblico desde este documento. Si hay decisiones abiertas o diferencias con el GDD, consultar antes de implementar.

## 8. Pantallas y registro de revisión

| Pantalla | Propósito | Estado / referencia |
|---|---|---|
| Inicio | Logo original, dos guías, acción principal «¡A explorar!», sonido y «Cómo jugar» en el prototipo | Aprobada. [Referencia de inicio](docs/design/prototypes/inicio.html) |
| Mapa general | Campamento y cinco zonas, estados de avance, entrada al cuaderno | Aprobada. [Referencia de mapa](docs/design/prototypes/mapa.html) |
| Vista de zona | Escenario ampliado, desafíos interactivos, avance | Aprobada. [El Campamento Base](docs/design/prototypes/nivel-1.html) |
| Reto | Consigna, interacción de cada formato, ayuda, feedback, continuar | Los diez formatos aprobados. [Galería](docs/design/prototypes/trivias.html) |
| Fin de desafío/zona | Confirmación de avance y entrega del Sello de Valor cuando corresponda | Aprobado visualmente (con pistas en lugar de sellos). [Referencia](docs/design/prototypes/principales.html) |
| Cuaderno | Consultar sellos ganados y progreso | Aprobado visualmente. [Referencia](docs/design/prototypes/principales.html) |
| Carta Sellada | Colocar los cinco sellos y revelar el mensaje final | Implementada en Godot sin prototipo HTML; pendiente de aprobación visual. Reemplaza la búsqueda y el cofre de [recompensas.html](docs/design/prototypes/recompensas.html). |
| Auxiliares | Cómo jugar, pausa, salida, desafío bloqueado, repetición y ajustes de audio | Aprobadas. [Galería](docs/design/prototypes/auxiliares.html) |

Las seis auxiliares quedan aprobadas. Pantallas adicionales de carga u otras situaciones no son requisitos confirmados. Mantener el selector de comparación de logos fuera de la UI final del juego; es solo herramienta de revisión.

### Especificaciones de las pantallas aprobadas

**Inicio.** Logo original con los dos niños, sobre fondo crema con el mapa suavizado; EBV 2026 y botón de sonido arriba; acciones inferiores dorada «¡A explorar!» (abre mapa) y azul «Cómo jugar». Mantener la composición vertical y eliminar el selector de logos de la experiencia final. El sonido del prototipo es únicamente un estado visual.

**Mapa general.** Cabecera crema con volver, título «Mapa de la aventura», progreso de 0 a 5 zonas y sonido. El mapa original ocupa el espacio central sin deformación. Las zonas se recorren desde el campamento inferior hacia El Santuario en la parte superior. Los botones alternan a ambos lados, con medallón junto a la zona y tarjeta con nombre y estado. Centros verticales aproximados (porcentaje sobre imagen visible, de zona 1 a 5): 86, 70, 51, 31.5 y 13. Disponible: azul, número blanco dinámico; completado: verde, check; bloqueado: crema/neutro y candado gris. `medal-open-blank.svg` deriva del medallón aprobado, sin número fijo. Pie fijo: «Mi cuaderno» azul con contador de pistas, «Tesoro final» neutro bloqueado o dorado al reunir cinco pistas. El selector de progreso es externo al juego, exclusivamente para revisión. La navegación y los estados del HTML son simulados; no se consideran implementación de lógica o persistencia.

**El Campamento Base.** Cabecera crema con título, zona y tema, contador y cinco segmentos de progreso, volver y sonido. Ilustración original completa sin deformación; centros de los cinco controles en porcentajes relativos al arte (x,y): (54,89), (59,68), (26,57), (75,39), (34,23). Medallones con etiqueta de estado; disponible azul, en curso azul con resplandor y etiqueta, completado verde, bloqueado neutro. Pie fijo con «Pista de la zona» bloqueada hasta cinco desafíos y acción dorada «¡A explorar!»/«¡Continuar!»/«¡Ver pista!». Selector externo de revisión, no parte del juego. El HTML simula estados y navegación; no modifica lógica de Godot.

**Reto: Encuentra en la escena.** Cabecera crema con zona, desafío, reto y tres segmentos de ejemplo; acción volver y reiniciar. Tarjeta de consigna con audio opcional; ilustración original del Arca con dos áreas táctiles relativas a la imagen. Cada objetivo descubierto queda marcado con borde y check verde y aumenta el contador. Feedback neutro, coral suave (error con pista) y verde suave (acierto con explicación); ayuda habilitada tras dos errores con contorno azul en el siguiente objetivo. Botón «Continuar» dorado habilitado tras encontrar los dos. Selector de revisión externo. Audio del HTML mediante síntesis del navegador, sujeto a disponibilidad; continuación provisional y sin persistencia. Tres retos por desafío es un ejemplo, no una decisión definitiva. Se aprueba esta referencia visual, no la implementación Godot ni la solución final de audio.

**Marcas en los retos (Allan, 2026-12-24; prevalece sobre las menciones a checks y contornos de esta sección).** Al comprobar, una opción solo cambia a verde con el gancho o a rojo, sin textos que empujen su contenido; el mensaje va en el panel inferior. En las búsquedas, cada hallazgo se rodea con un óvalo ajustado, fino y translúcido, sin gancho, recuadro ni texto; solo el óvalo azul de la ayuda resalta. «Arma la escena» no señala los espacios con contornos ni números, y con todo correcto la escena queda sin marcas. En «Candado antiguo» el texto de las ruedas no cambia de tamaño al comprobar. En «Flujo de agua» el agua avanza loseta por loseta, con corriente y gotas. «Excavación de arena» es un solo terreno, con los objetos sin recuadro ni nombre. «¿Quién o qué es?» reparte tarjetas grandes en cierto desorden. «Desafío completado» muestra solo el logro, las estrellas y el puntaje.

**Galería de retos.** Los diez formatos quedan aprobados como referencia visual: encuentra, arma, escoge, pareo, ordena palabra, identifica personaje, ordena historia, selección múltiple, completa frase, cuenta y reparte. Mantener cabecera, consigna, área interactiva, feedback y pie comunes; confirmar con «Listo» en retos de varios pasos que así lo requieren. En la muestra se usaron piezas originales del Arca y SVG editables provisionales para personajes, viñetas y objetos: su arte y contenido final siguen pendientes. La galería es de revisión, no flujo definitivo ni código Godot.

**Cuatro zonas restantes y flujo principal.** Se aprueban las ilustraciones de El Valle de las Aguas, La Cumbre de Piedra, El Oasis Escondido y El Santuario, ubicadas en `assets/mapa/mapa-{valle-aguas,cumbre-piedra,oasis-escondido,santuario}.webp`. Son WebP de 756 × 1344 generados para este proyecto tomando como referencia El Campamento Base. Los medallones se superponen como controles; el fondo conserva proporción. Se aprueba la referencia de desafío/zona completado, cuaderno, búsqueda y cofre. El rompecabezas y el texto final siguen sujetos a definición de contenido; el HTML simula progreso y no implementa Godot.

**Recompensas, progreso y desenlace.** Aprobación visual de los once estados en [recompensas.html](docs/design/prototypes/recompensas.html): desafío normal/final, pista guardada automática, siguiente zona desbloqueada, cuaderno (0/2/5 pistas y tesoro revelado), búsqueda desbloqueada, mapa en fragmentos, localización, cofre, mensaje, resumen de los cinco temas. Mantener la recompensa ligada al aprendizaje. La decisión posterior de tiempo, puntuación, estrellas y rangos del 24-12-2026 sustituye la especificación anterior sin puntaje; consultar el GDD. No cambiar el cálculo desde la UI. La pista se entrega una sola vez; el mensaje puede consultarse de nuevo desde el cuaderno. Las pruebas del prototipo verificaron bloqueo, colocación incorrecta y corrección, regreso al mapa editable, localización incorrecta y correcta, apertura y consulta posterior. El progreso es simulado; persiste únicamente el ajuste de sonido. No se da por implementada la persistencia ni la voz de producción de Godot. El contenido definitivo del mensaje y la mecánica exacta de búsqueda requieren definición del equipo.

**Selector de dificultad, sellos y Carta Sellada (pendiente de aprobación visual).** Reutilizan los componentes aprobados y prevalecen sobre las menciones a pistas, fragmentos y cofre de los párrafos anteriores. Pantalla «Opciones»: dos botones iguales con el rango de edad; el elegido en verde con check y el otro neutro. Sello de Valor: lacre rojo ondulado con disco crema y el símbolo de la zona; por ganar, disco neutro con símbolo tenue. Carta: cinco frases con un espacio redondo punteado (símbolo tenue en Fácil, «?» en Normal) y bandeja de sellos; elegido en azul, error coral con «!», ayuda dorada con contorno azul punteado, acierto verde con sello y check.

**Pantallas auxiliares.** Se aprueba la galería de seis diseños: instrucciones ilustradas con los cuatro pasos de la expedición; pausa con el reloj detenido; confirmación para volver a la zona conservando retos completados; aviso de desafío bloqueado con acceso al disponible; repetición de un desafío sin perder progreso; ajustes separados para efectos y lectura en voz alta. Usar los botones, tipografías, ilustraciones y recursos ya aprobados. La referencia HTML simula el regreso y la repetición; persiste preferencias locales de audio, no reproduce efectos definitivos ni guarda datos reales de avance. Los avisos deben usar el contexto real de la zona o reto en Godot. Las seis propuestas fueron aprobadas expresamente junto con el flujo de recompensas y desenlace por Allan.

**Pantallas auxiliares en Godot (pendiente de aprobación visual lo que difiere del prototipo).** Por decisión de Allan, la dificultad no va en la portada: se elige en «Opciones», junto con los sonidos, la lectura en voz alta y «Menos movimiento»; esa pantalla no lleva rótulo de cabecera, para que todo quepa sin desplazarse. La portada lleva «Cómo jugar» y «Opciones», azules y en una fila, bajo «¡A explorar!». En el desafío, la cabecera cambia «Volver» por «Pausa»; desde ella se abren «Ajustes de audio» (sin dificultad) y la confirmación de salida. «Cómo jugar» termina en la Carta Sellada en lugar del cofre.

**Diálogos de Sofía y Mateo (disposición con los dos personajes elegida por Allan; ventana, letra y ritmo pendientes de su prueba).** Ventana crema de hasta 660 px, borde dorado y sombra, sobre un velo marrón al 45 %. Mateo a la izquierda y Sofía a la derecha, como en la portada, visibles de la cabeza a la cadera; quien escucha se atenúa y se encoge un poco. Cápsula con el nombre: azul para Mateo y coral para Sofía, texto blanco. Texto Baloo 2 de 30 px que se va escribiendo, con cinco líneas reservadas para que la ventana no cambie de alto. Botón dorado «Siguiente» («¡Vamos!» o «Continuar» al final), neutro «Repetir» solo si hay voz y «Saltar» arriba a la derecha. Todo se ajusta en `data/dialogos/estilo_dialogo_default.tres`; hay dos disposiciones alternativas en `scenes/lab/dialogue_lab.tscn`.

**Referencias vivas**
- [Muestra visual de componentes](https://ebv-2026-muestra-visual.celestialsloth32.chatgpt.site/): identidad y recursos.
- [Prototipo de pantallas](https://ebv-2026-pantallas.celestialsloth32.chatgpt.site/): revisión de composición; muestra las nuevas pantallas a medida que se diseñan. Los HTML archivados en `docs/design/prototypes/` conservan las referencias aprobadas.
- [README de recursos](assets/ui/README.md), [paleta JSON](assets/ui/palette.json), [instrucciones técnicas](docs/CLAUDE.md), [GDD](docs/El%20cofre%20del%20tesoro%20-%20Reglas%20de%20trivia.md) y [bitácora](docs/BITACORA.md).

## 9. Validación y mantenimiento

Antes de cerrar una pantalla:

1. Comparar con la referencia aprobada y verificar tipografía, proporción, color y estados.
2. Probar una pantalla vertical pequeña, la resolución lógica y una ventana web ancha; comprobar que todo es legible y que no hay recortes, solapamientos ni hitboxes incorrectos.
3. Verificar contraste en el render final, interacción táctil, ratón, foco, estados de error/ayuda y ausencia de doble avance.
4. Verificar que los recursos se importan correctamente y se incluyen en las exportaciones web/Android; revisión en dispositivo real antes de distribuir.
5. Registrar aceptación de Allan, cambios de diseño y pruebas realizadas aquí y, si se cierra un hito técnico, en `docs/BITACORA.md`.

No confundir la aprobación visual provisional con la integración de Godot. Al crear esta guía no se modifican escenas, tema ni lógica del juego. Mantener las pruebas del laboratorio independientes y coordinar cualquier cambio de interfaz con el orden técnico de `docs/CLAUDE.md`.

### Historial

- **0.1 (2026-12-17):** se consolida la identidad visual, recursos, tipografías y reglas de contraste; se registra la preferencia por el logo original con los dos exploradores. Próximo diseño: mapa general, tras validar la portada.

- **0.2 (2026-12-17):** se aprueban inicio y mapa general; se archivan sus referencias HTML. Se establece la regla de no modificar GitHub hasta la aprobación expresa o el avance a la pantalla siguiente.

- **0.3 (2026-12-17):** se aprueba la vista de zona 1 (actualmente El Campamento Base) y se archiva su referencia HTML. Siguiente propuesta: ejercicios de trivia.

- **0.4 (2026-12-17):** se aprueba y archiva la primera trivia «Encuentra en la escena», incluida la plantilla visual común y sus estados. Las demás pantallas y formatos continúan pendientes de revisión.

- **0.5 (2026-12-17):** se aprueban los diez formatos de trivia y se archiva la galería interactiva. Próxima revisión: cuatro zonas restantes, progreso, cuaderno y desenlace.

- **0.6 (2026-12-17):** Allan aprueba las nueve pantallas principales; se incorporan los cuatro fondos y la referencia HTML al repositorio. Próxima revisión: estados detallados de progreso, recompensas y desenlace.

- **0.7 (2026-12-17):** avance autorizado a pantallas auxiliares. Se archiva y valida el prototipo de recompensas, progreso y desenlace. Se corrige regreso al modo de ensamblaje del mapa. Las pantallas auxiliares quedan pendientes de aprobación.

- **0.8 (2026-12-17):** Allan aprueba expresamente recompensas, progreso, desenlace y las seis pantallas auxiliares. Se archivan y enlazan todas las referencias visuales aprobadas. Siguiente etapa propuesta: animaciones, efectos sonoros, inventario de arte pendiente y plan de integración con Godot. No se modifican escenas ni lógica del juego.

- **0.9 (2026-12-17):** actualización documental para alinear `docs/CLAUDE.md` con la identidad y todos los diseños aprobados; confirma los cinco fondos en el repositorio y el orden de integración progresiva. No modifica decisiones visuales, contenido ni lógica de Godot.

- **0.10 (2026-12-22):** pantallas auxiliares integradas en Godot. El selector de dificultad pasa de la portada a «Opciones» por decisión de Allan, y la cabecera del ejercicio ofrece «Pausa».

- **0.11 (2026-12-23):** ventana de diálogo de Sofía y Mateo implementada en Godot, pendiente de aprobación visual.

- **0.12 (2026-12-24):** nueva dirección vectorial y adaptación de exploradores; seis fondos migrados en rama de revisión, anclas verificadas en prueba aislada y compatibilidad con tiempo y puntuación de main.

- **0.13 (2026-12-24):** revisión solicitada por Allan: topografía más orgánica y asimétrica en la Cumbre, el Valle y el mapa general; ajustar anclas sin cambiar las reglas del juego.

- **0.14 (2026-12-24):** etapa 3A: 25 PNG vectoriales de apariencia 2D, incluida la canasta, con alfa y geometría validadas. Las escenas y diferencias se migrarán con sus zonas interactivas.

- **0.15 (2026-12-24):** Allan revisó la PWA de etapas 1–3A y autorizó continuar. Etapa 3B1: 26 tarjetas/escenas migradas y dos conjuntos de zonas de linterna recalibrados; mantener diferencias y montaje originales hasta validación específica.

- **0.16 (2026-12-24):** etapa 3B2: 34 recursos vectoriales, regiones de seis variantes reajustadas y diferencias importadas sin pérdida; geometría de montaje conservada. Pendiente validación interactiva en PWA.

- **0.17 (2026-12-24):** etapa 3C: diez SVG originales, siete controles adaptados; estados y geometría funcional conservados. La revisión se publica por el pipeline de ramas `beta/**` sin sustituir la oficial. Siguiente: interfaz gráfica.

- **0.18 (2026-12-24):** etapa 4: tema vectorial de planos y relieves, 18 SVG y ajustes de pantallas; los guías aparecen en las zonas sin interceptar toques. Mantiene rutas, fuentes, estados, dimensiones funcionales y código de progreso. Pendiente revisión visual y etapa 5.
