# EBV 2026 · Guía de diseño visual

Identidad e interfaz de **El Cofre de los Tesoros**: cómo debe verse y sentirse el juego. No sustituye las reglas del [GDD](docs/El%20cofre%20del%20tesoro%20-%20Reglas%20de%20trivia.md) ni las instrucciones técnicas de [`docs/CLAUDE.md`](docs/CLAUDE.md). El historial de cambios está en git.

## 1. Alcance y decisiones

- **Público:** niños de 5 a 14 años (Fácil, 5–9; Normal, 10–14). Aventura bíblica de exploración arqueológica, alegre, cálida y accesible; ni demasiado infantil para los mayores ni intimidante para los pequeños.
- **Dirección visual aprobada por Allan (2026-12-24):** ilustración 2D de apariencia vectorial, caricaturesca y de detalle intermedio: formas claras, capas de color, sombras discretas, contornos definidos y profundidad por superposición. Evitar el minimalismo extremo, la textura pictórica, el render 3D brillante, el fotorrealismo y el exceso de adornos. Paleta de arena, terracota, verdes y turquesas, con una interfaz de juego casual legible.
- **Referencia canónica:** [Oasis Escondido con los dos guías](docs/design/prototypes/oasis-vectorial-aprobado.webp).
- **Identidad:** los guías son dos niños exploradores, Sofía y Mateo, no personajes adultos. Conservar sus rasgos, ropa, accesorios, colores, silueta y postura. No crear versiones nuevas de los personajes sin revisión de Allan.
- **Plataformas:** Android y navegador/PWA, en vertical, con el área de juego centrada en ventanas anchas.
- **Aprobados por Allan (2026-12-25):** los seis mapas y la interfaz actual. No rediseñarlos sin que lo pida.
- **Aprobación:** un cambio visual queda aprobado solo con la confirmación expresa de Allan. Que esté en `main` o publicado no equivale a aprobarlo. Lo que falta por aprobar está en [`docs/PENDIENTES.md`](docs/PENDIENTES.md).

## 2. Identidad, arte y logo

- **Portada:** `assets/branding/logo-portada.webp`, los rigs de Mateo y Sofía de los diálogos y el lema «Una promesa de amor para ti» como texto sobre una cinta de pergamino. No deformar ni recortar los personajes, el logo ni el lema.
- **Logo con los dos niños** (`logo-exploradores.webp`): se usa en «Cómo jugar» y en el resumen final.
- **Personajes:** en diálogos, portada y zonas, `assets/personajes/{mateo,sofia}/base.webp`. Los rigs conservan respiración, gestos, parpadeo y expresiones; los lienzos son de 356 × 720 (Mateo) y 316 × 720 (Sofía), con alfa y apoyo inferior. En las zonas, los guías son decorativos: van en las esquinas inferiores, detrás de los medallones y sin recibir toques, y se reducen u omiten si no caben.
- **`assets/branding/`:** archivos originales protegidos; no modificarlos ni borrarlos. No mezclar sus parches de ojos con las bases adaptadas.
- **Mapas:** seis fondos en `assets/mapa/` (756 × 1344), más su paisaje lateral en `assets/mapa/panoramas/`, alineado con el mapa y sin sustituirlo: a los lados no debe haber cortes ni franjas. Si la pantalla es más ancha que el paisaje, sus extremos se desvanecen hacia el papel, sin repetirlo ni reflejarlo, y nubes, aves y viento se quedan dentro. Mantener el lienzo hasta aprobar otra resolución.
- **Arca:** ilustración y piezas en `assets/arca/`.
- **Formatos:** SVG editable para componentes escalables; PNG o WebP para ilustraciones. Los mapas y personajes son rasterizados: no vectorizarlos artificialmente ni ampliarlos como si fueran vectores.
- **Procedencia, medidas y contratos de cada recurso:** [`docs/design/recursos-visuales.md`](docs/design/recursos-visuales.md).

### Reglas de arte

- Formas redondeadas y siluetas distinguibles, 2–3 tonos por superficie, luz consistente, y vegetación y rocas con pocos detalles intencionales.
- Caminos claros y objetos de juego visibles. Los fondos no llevan textos, medallones, progreso ni estados.
- **Geografía orgánica (Allan):** asimetría natural antes que repetición decorativa. Mesetas de alturas, tamaños y siluetas distintas; acantilados con salientes y estratos irregulares; senderos con tramos diagonales, curvas de radios variables y descansos diferentes, sin ondulaciones uniformes ni terrazas concéntricas; ríos con pozas, estrechamientos y orillas disparejas. Una sola ruta, continua, con los desafíos legibles.
- Al sustituir una ilustración, conservar ruta, proporción, transparencia y zonas táctiles, o recalibrarlas. En las diferencias, partir de una base común y cambiar solo las regiones previstas.

## 3. Sistema de color

La fuente de valores exactos es [`assets/ui/palette.json`](assets/ui/palette.json). Los botones usan dos planos de color, relieve corto y texto separado del dibujo.

| Botón | Superior | Inferior | Borde/sombra | Texto | Contraste mínimo de extremos |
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

- **Regla explícita de Allan:** no usar chocolate sobre azul, verde o coral oscuros; usar blanco. Chocolate sobre dorado, crema y arena claros. En las tarjetas de color, su tono oscuro propio.
- **Uso:** dorado, acción principal; azul, continuar, información o navegación; verde, confirmación o acierto; coral, error o acción que requiere atención; neutro, secundario o deshabilitado. No confundir un error con una acción principal.
- No indicar un estado solo por color: añadir icono, texto o forma.
- **Contraste:** al menos 4.5:1 para texto normal y 3:1 para texto grande e indicadores esenciales. Los valores de la tabla son nominales: verificar el render real, las transparencias y los estados deshabilitados. No aclarar los botones oscuros sin recalcular. Una ilustración detrás de un texto no debe dificultar su lectura.

## 4. Tipografía

Fuentes locales en `assets/ui/fonts/`; no depender de Google Fonts ni de internet.

| Familia | Uso | Archivos |
|---|---|---|
| Lilita One | Títulos, acciones principales y encabezados cortos | `lilita-one-400.ttf` |
| Baloo 2 | Consignas, respuestas, botones secundarios, progreso y textos | `baloo-2-400.ttf`, `baloo-2-600.ttf`, `baloo-2-700.ttf` |
| Luckiest Guy | Celebraciones breves; uso moderado | `luckiest-guy-400.ttf` |

- Frases cortas, mayúsculas y minúsculas naturales, con tildes, ñ y signos de apertura. Sin fuentes decorativas en textos largos.
- El texto va en `Label`, `RichTextLabel` o `Button`, nunca dentro de una imagen.
- **Tamaños** en el viewport de 720 × 1280: títulos 44–56, consigna 32–42, respuestas 30–36 y avisos de los retos 32. **Mínimo 28 para todo el texto** (14 px en un celular de 360), que también usan los pies de pieza y viñeta y los avisos largos. Si algo no cabe, cambiar la composición, no achicar la letra. Los nombres de objetos móviles y cartas se ajustan a su espacio y no deben bajar de 26. Lo comprueba `tests/ui/readable_text_test.tscn`.

## 5. Componentes reutilizables

| Directorio dentro de `assets/ui/` | Recurso |
|---|---|
| `buttons/` | Fondos SVG gold, blue, green, coral y neutral, sin texto |
| `cards/` | SVG normal, selected, correct, wrong y help |
| `icons/` | Navegación y estados, SVG |
| `markers/` | Medallones disponible, completado y bloqueado |
| `dynamics/` | Estrellas y marco del reloj de arena |
| `rewards/` | Cofre, estrella, pergamino, libro, candado y brújula, PNG 512 × 512 |
| `fonts/`, `licenses/` | Fuentes; [licencias y procedencia](assets/ui/licenses/rewards-SOURCES.txt) |

- **Medallones:** se distinguen por icono, forma y etiqueta. «En curso» es el disponible con resplandor suave y etiqueta. El número es un dato de la interfaz, no parte de la imagen.
- **Botones:** estados normal, presionado, foco y deshabilitado, con respuesta visual al toque y texto legible. Un control deshabilitado no se activa.
- **Tarjetas de respuesta:** normal, seleccionada, correcta, incorrecta y ayuda.
- **Sello de Valor:** lacre rojo ondulado con disco crema y el símbolo de la zona; por ganar, disco neutro con el símbolo tenue.
- **Recursos nuevos:** registrar autor, URL, licencia, formato y adaptaciones, y conservar las fuentes. Que algo sea gratuito no implica que permita uso comercial o redistribución.

## 6. Composición y adaptación a pantallas

- Viewport lógico de 720 × 1280, ventana de 540 × 960, modo `canvas_items` y aspecto `expand`. No cambiarlos sin revisar el efecto en las demás escenas.
- Diseñar en vertical y centrar el área jugable en ventanas anchas. Respetar áreas seguras, márgenes y barras del dispositivo. No estirar mapas ni ilustraciones. Las etapas pendientes están en [`docs/PLAN_RESPONSIVIDAD.md`](docs/PLAN_RESPONSIVIDAD.md).
- Usar `Control`, contenedores, anclas, tamaños mínimos y `Theme`; evitar coordenadas rígidas. Los SVG que se redimensionan van con márgenes de nueve partes; revisar su rasterización en distintas densidades.
- **Zonas táctiles:** amplias y separadas, de al menos 96 unidades lógicas y 48 dp en la pantalla final. Solo las piezas de una cuadrícula llena (letras y rompecabezas) pueden bajar, hasta 86. Los botones de ícono pueden verse más pequeños si usan `IconTouchButton`, que amplía su zona de toque. Ninguna acción esencial depende de pasar el puntero, de un gesto complejo ni de precisión milimétrica.
- **Ilustraciones interactivas:** calcular las zonas sobre el rectángulo visible de la imagen, conservando la proporción. Medallones y zonas táctiles se superponen con nodos.
- Una acción principal clara por pantalla, navegación predecible, textos breves y sin rótulos redundantes. Preferir que todo quepa sin desplazarse.

### Efectos y animaciones (`JuiceFx`)

- **Duraciones:** microinteracciones de 0,12–0,28 s, transiciones de 0,22–0,32 s y celebraciones de 0,45–0,90 s. El botón se hunde 0,07 s y rebota; las entradas crecen y se funden en cadena, sin deslizarse; el cambio de pantalla es un velo crema que se desvanece sobre la pantalla nueva, ya activa.
- **Error amable:** vaivén suave en tono coral, sin parpadeos agresivos ni sacudidas bruscas. El vaivén vuelve al giro que tenía el control.
- **Solo decorativos:** no reciben toques, no deciden la lógica, no retrasan el avance, no impiden leer ni cambian el tamaño del texto, y respetan la pausa.
- **Cielo de los mapas** (`MapAmbientLayer`): 4–6 nubes con opacidad de 0,35 a 0,65 y sombra marrón de 0,08 a 0,12, y aves ocasionales pequeñas. El Santuario no tiene nubes: ráfagas finas color crema con sombra cálida, motas de arena en diagonal y aves más espaciadas.
- **Agua de los mapas** (`MapWaterLayer`): en el Valle de las Aguas y el Oasis Escondido, corrientes suaves con brillos aguamarina en ríos y lagunas, y caída rápida con espuma que respira en las cascadas; solo dentro de su máscara, sin tocar puentes, rocas, palmeras ni caminos.
- **Capas del mapa**, de abajo arriba: ilustración y paisaje lateral, agua, cielo, Sofía y Mateo, y medallones y etiquetas. Ninguna capa decorativa recibe toques.
- **«Menos movimiento»** (en «Opciones»): solo fundidos de 0,1 s, sin partículas, sacudidas ni rebotes. Las nubes y el agua quedan quietas, y no hay aves, viento ni arena.
- **Rendimiento:** `Tween` y `CPUParticles2D` con texturas pequeñas compartidas; nunca `GPUParticles2D`.
- **Audio:** nunca es obligatorio para jugar.

## 7. Experiencia de juego y accesibilidad

- Consignas claras en español, audio opcional, reloj por desafío o «Jugar sin tiempo», ayuda tras equivocarse, reintento y repetición. Resolver con ayuda cuenta para avanzar.
- **Acierto:** estado claro, explicación breve y una acción «Continuar». **Error:** orientar para volver a intentar, con mensajes alentadores que no avergüencen. Puede costar puntos o un acierto según el GDD, pero nunca bloquea el avance.
- Evitar el doble avance por pulsaciones repetidas.
- No exigir distinguir verde y rojo. Mantener el foco visible y nombres accesibles, y probar con ratón y con toque.
- No cambiar reglas, cantidades ni contenido bíblico desde este documento. Ante una diferencia con el GDD, consultar antes de implementar.

### Marcas en los retos (Allan, 2026-12-24)

- Al comprobar, una opción solo cambia a verde con el gancho o a rojo, **sin textos que empujen su contenido**; el mensaje va en el panel inferior. En «Cuenta y reparte» se conserva «faltan / sobran», porque informa.
- En búsquedas y diferencias, cada hallazgo se rodea con un óvalo ajustado, fino y translúcido, sin gancho, recuadro ni texto (tampoco «Aquí no»). Solo resalta el óvalo azul de la ayuda.
- «Arma la escena» no señala los espacios con contornos ni números, salvo al pedir ayuda; con todo correcto, la escena queda sin marcas.
- «Ordena la historia» sin dibujos pone el orden a la izquierda y las viñetas a la derecha, una por renglón. «Arma la escena» usa una fila de hasta 4 piezas; con 5, dos filas con el dibujo junto al nombre.
- En «Candado antiguo» el texto de las ruedas no cambia de tamaño al comprobar. Si falta alto, las flechas se encogen, iguales en todas las ruedas, para que se vean las opciones vecinas; la que aun así no cabe asoma recortada por el borde.
- En «Flujo de agua» el agua avanza loseta por loseta, con corriente y gotas.
- «Excavación de arena» es un solo terreno, con los objetos sin recuadro ni nombre.
- «¿Quién o qué es?» reparte tarjetas grandes en cierto desorden, sin tapar ninguna imagen.
- En «Inspector con sello» la tarjeta siguiente aparece sin esperar la animación del acierto.

## 8. Pantallas

Los [prototipos HTML](docs/design/prototypes/README.md) son la referencia de composición, tipografía y estados. **Este documento y el GDD prevalecen** donde difieran.

- **Configuración inicial.** «Prepara tu aventura», solo la primera vez que se abre el juego y antes de la portada: los ajustes de «Opciones», sin volver, sin «Borrar avance» y con «¡Listo!».
- **Portada.** Logo y guías sobre fondo crema con paisaje, sin marco. Sonido arriba a la derecha, sin el año ni «EBV 2026» (Allan, 2026-12-25). Abajo, «¡A explorar!» en dorado y, en una fila, «Cómo jugar» y «Opciones» en azul. «Diálogos» es un botón pequeño con un globo, arriba a la izquierda, igual al de sonido (Allan, 2026-12-27); también se abre al tocar a Sofía o Mateo, que ríen con rebote, destellos y sonido durante 0,35 s antes de abrirla. El selector de modo nunca va aquí.
- **Mapa general.** Cabecera con volver, título, avance de 0 a 5 zonas y sonido. Las zonas suben desde el campamento hasta El Santuario, con medallones y tarjetas alternados a ambos lados. Disponible: azul con número; completada: verde con gancho; bloqueada: neutra con candado. Pie: «Mi cuaderno» con el contador de sellos y «Carta Sellada», neutra hasta reunir los cinco.
- **Zona.** Cabecera con título, zona, tema, contador y cinco segmentos; ilustración completa con cinco medallones etiquetados. Pie: «Sello de la zona» y acción dorada «¡A explorar!», «¡Continuar!» o «¡Ver sello!».
- **Reto.** Plantilla común: cabecera con zona, desafío, reto y «Pausa»; consigna con audio; área interactiva; panel de respuesta siempre visible, y pie con «Ver ayuda» y la acción principal. «Listo» confirma los retos de varios pasos y pasa a «Continuar» al acertar. No hay botón «Reintentar»: tras un error se sigue jugando.
- **Desafío completado.** Solo el logro, las estrellas y el puntaje. «¡Continuar!» vuelve al mapa de la zona, con el siguiente desafío disponible.
- **Zona completada, zona nueva y cuaderno.** El sello se entrega una sola vez y se puede consultar después en el cuaderno.
- **Carta Sellada.** Cinco frases con un espacio redondo punteado (símbolo tenue en Fácil, «?» en Normal) y bandeja de sellos en dos filas, con el nombre junto al lacre. Elegido, azul; error, coral con «!»; ayuda, dorada con contorno azul punteado; acierto, verde con sello y gancho. El mensaje puede volver a leerse desde el mapa y el cuaderno.
- **Diálogos (repetir).** Desde la portada: una fila para la expedición («Inicio» y «Final») y una por zona («Llegada» y «Sello»). Disponible, azul con bocina; por descubrir, neutro con candado y un aviso que explica cómo conseguirlo. Cabe sin desplazarse.
- **Opciones.** Modo (dos botones iguales con su rango de edad; el elegido, verde con gancho), sonidos, música, lectura en voz alta, tiempo y «Menos movimiento». «Borrar avance», junto a la dificultad, pregunta el modo y luego advierte: «No, conservarlo» en dorado y «Sí, borrar todo» en coral. Sin rótulo de cabecera, para que quepa sin desplazarse.
- **Pausa.** Se abre encima del desafío, con el reloj detenido: continuar, «Ajustes de audio» (sin el modo) o volver a la zona, con confirmación y conservando lo completado.
- **Avisos.** Usan el contexto real de la zona o el reto. Un desafío bloqueado explica qué falta y lleva al disponible; uno completado pregunta antes de repetirse.
- **Diálogos.** Ventana crema de hasta 660 unidades, borde dorado y sombra, sobre un velo marrón al 45 %. Mateo a la izquierda y Sofía a la derecha, de la cabeza a la cadera (disposición elegida por Allan); quien escucha se atenúa y se encoge un poco. Nombre en cápsula azul (Mateo) o coral (Sofía). Texto Baloo 2 de 32 que se va escribiendo, con cinco líneas reservadas para que la ventana no cambie de alto. «Siguiente» dorado, «Repetir» neutro solo si hay voz y «Saltar» arriba a la derecha. Se ajusta en `data/dialogos/estilo_dialogo_default.tres`.

## 9. Validación

Antes de cerrar una pantalla:

1. Compararla con su referencia: tipografía, proporción, color y estados.
2. Probarla en vertical pequeño, en la resolución lógica y en ventana ancha: legible, sin recortes, solapamientos ni zonas táctiles desplazadas.
3. Verificar contraste en el render final, toque, ratón, foco, error, ayuda y ausencia de doble avance.
4. Comprobar que los recursos se importan y se incluyen en la exportación, y revisarla en un dispositivo real antes de distribuir.
5. Ejecutar `tests/ui/readable_text_test.tscn`: letra y botones mínimos (secciones 4 y 6), y que todo quepa sin desplazarse. Si falla, se cambia la composición o se acorta el texto; los mínimos y la prueba solo cambian si Allan lo aprueba.
6. Registrar aquí las decisiones visuales de Allan y, si se cierra un hito, en [`docs/BITACORA.md`](docs/BITACORA.md).
