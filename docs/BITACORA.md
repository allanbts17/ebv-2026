# Bitácora de desarrollo · El cofre del tesoro

Una entrada breve por hito, en orden cronológico y al final del archivo: resultado, decisiones de Allan y verificación. Las reglas vigentes están en `CLAUDE.md`, el GDD y `DESIGN.md`; lo pendiente, en `PENDIENTES.md`. Las publicaciones no se registran.

El 2026-12-25 se resumió todo lo anterior, ya con los nombres actuales (zona, desafío, reto, modo Normal, Sofía y Mateo). El detalle original de cada entrada está en el historial de git de este archivo.

## 2026-12-10 a 12-16 · Laboratorio y los diez primeros formatos

- **Resultado.** GDD, laboratorio de retos y diez formatos: «Escoge», «Pareo», «Ordena la palabra», «¿Quién es?», «Ordena la historia», «Encuentra en la escena», «Arma la escena», «Elige todas», «Completa la frase» y «Cuenta y reparte».
- **Arquitectura.** Datos en `Resource`, una vista por formato y `TriviaRound` con las reglas comunes de error, ayuda y reinicio. Las posiciones sobre ilustraciones van en fracciones de la imagen (`ImageFitting`).
- **Criterios.** La ayuda resuelve solo el siguiente paso. En «Elige todas» y «Cuenta y reparte» se dice qué revisar sin revelar la respuesta.

## 2026-12-17 · Diseño aprobado y recorrido completo

- **Resultado.** Tema visual según `DESIGN.md`, plantilla común de los retos, desafíos con desbloqueo, guardado y repetición, portada, mapa general, vistas de zona, recompensas y cuaderno. Allan aprobó los prototipos HTML.
- **Decisiones.** Sin botón «Reintentar»: tras un error se sigue jugando. «Cuenta y reparte» usa «−» y «+». El avance se guarda al pulsar «Continuar» y repetir un desafío no lo cambia.
- **Superado.** La búsqueda del tesoro y el cofre de esta fase se reemplazaron el 21 por la Carta Sellada.

## 2026-12-21 · Dos modos, Sellos de Valor y Carta Sellada

- **Resultado.** Formatos «¿Qué harías tú?» y «Encuentra las diferencias»; «¿Quién es?» se amplía a objetos y lugares. Dos modos por edad con avance separado. Los sellos reemplazan a las pistas, y la carta, al cofre. La pista escrita pasa a ser opcional.
- **Para nuevas diferencias.** En vertical, una ilustración 4:3 se ve a unas 280–320 unidades de ancho: los centros de las diferencias deben separarse cerca de un tercio del ancho o casi la mitad del alto, y conviene que sea apaisada.

## 2026-12-22 · Pantallas auxiliares, contenido real y banco visual

- **Resultado.** «Cómo jugar», «Opciones», pausa, avisos y lectura automática en Fácil. Primera carga del contenido real (150 retos, reemplazados el 24) y banco de 73 ilustraciones, completo el 23.
- **Decisiones de Allan.** El selector de modo va en «Opciones», no en la portada. «Pareo» y «Elige todas» llevan solo texto.
- **Criterios.** Desde la pausa no se cambia el modo. Un reto resuelto cuenta aunque se salga sin pulsar «Continuar». La posición de la respuesta correcta está repartida.
- **Pruebas.** Las fallas esporádicas por toques perdidos se debían a temporizadores del árbol y a archivos de avance compartidos: cada prueba usa el suyo y espera con `FlowTestBase._wait()`.

## 2026-12-23 · Exportación Web y PWA, y modo debug

- **Resultado.** `tools/exportar_web.ps1` genera las dos versiones, y la PWA queda en https://ebv-2027.web.app (Allan eligió el identificador; `ebv-2026` estaba ocupado). El proyecto se llama «El Cofre de los Tesoros»; la carpeta de datos en Windows sigue siendo `EBV2026`. Los archivos se sirven con `no-cache`.
- **Error corregido.** En el juego exportado, 140 de 150 retos llegaban vacíos por declarar listas empaquetadas con `[]`. El script de exportación se detiene si reaparece.
- **Modo debug.** Abre todo, permite saltar retos y guarda aparte. Incluye los laboratorios, que la exportación lleva por ahora.

## 2026-12-23 · Correcciones de la auditoría de QA

- **Resultado.** Cerradas las 13 observaciones de la [auditoría](https://github.com/allanbts17/ebv-2026/blob/qa/audit/docs/AUDITORIA_QA_2026-12-23.md): el avance se valida al cargar (H03), nada se confirma sin guardar (H04), datos inválidos no abren un reto (M02–M04), `GameProfile` reúne ajustes y avance (L02), y `tools/run_qa.py` ejecuta las pruebas sin ventana (M06). M05 no aplicaba, porque «Pareo» y «Elige todas» son solo de texto.
- **Cambio sobre M02.** Entre zonas solapadas gana la más pequeña, porque la punta de las llamas del Sinaí contaba como nube.
- **Automatización.** `qa.yml` ejecuta las pruebas en `main`, `qa/**`, `fix/**` y pull requests. `/publicar` no las ejecuta, por decisión de Allan.

## 2026-12-23 · Diálogos de Sofía y Mateo

- **Resultado.** 12 escenas (27 líneas), una vez por modo, con sistema propio sin complementos externos. Voces y expresiones se conectan por el nombre del archivo.
- **Decisiones de Allan.** Guion aprobado y disposición con los dos personajes a la vez. El 24 cambió los nombres de Emma y Lucca a **Sofía** y **Mateo**, y aprobó las voces de ElevenLabs, que allí conservan los nombres antiguos.
- **Criterios.** Silenciar los sonidos también calla las voces. Si no se puede guardar que una escena se vio, no se interrumpe al niño.

## 2026-12-24 · Nueve formatos dinámicos y un solo banco de 75 retos

- **Resultado.** Canasta, burbujas, sello, linterna, excavación, memorama, candado, agua y rompecabezas, una vez en cada zona. Los dos modos comparten los 75 retos; solo 5 rompecabezas y 3 diferencias tienen variantes.
- **Decisiones de Allan.** El rompecabezas acepta piezas equivocadas y se comprueba al final con «Listo».
- **Criterios.** Canasta y burbujas esperan el primer toque, para leer antes la consigna. En la oscuridad, tocar solo mueve la luz. El agua ofrece ayuda tras 14 giros. En Fácil, sello, excavación, candado y agua señalan el paso tras 4 segundos sin avanzar.

## 2026-12-24 · Correcciones bíblicas del guion

- **Decisión de Allan.** La versión de referencia es la Reina-Valera 1960. Se corrigieron `N1-P5-E2`, `N2-P1-E3`, `N3-P4-E2`, `N3-P5-E1`, `N5-P1-E1` y `N5-P3-E2`, con los versículos cotejados en línea.

## 2026-12-24 · Tiempo, puntuación, estrellas y rangos

- **Resultado.** Reloj por desafío, puntos, estrellas, cinco rangos, «Mis puntos» y «Jugar sin tiempo». El archivo de avance pasa a la versión 6 y lee los anteriores.
- **Decisiones de Allan.** Al agotarse el tiempo se repite el desafío, no la zona, y el reloj muestra también el número. Tras jugarlo pidió acortar los tiempos: 135–215 s por desafío en Fácil y 90–150 s en Normal. Se recortó menos donde hay que leer mucho. Son estimaciones.

## 2026-12-24 · Rediseño vectorial, etapas 1 a 4

- **Resultado.** Bases de Mateo y Sofía, seis mapas, tarjetas, escenas, diferencias, montaje, metas, sellos, reloj, estrellas e interfaz con la nueva estética. Los guías aparecen en las zonas. Integrado en `main` por decisión de Allan.
- **Decisiones de Allan.** Aprobó el acabado vectorial de detalle intermedio con el Oasis como referencia, sin cambiar el diseño de los niños. Pidió una geografía orgánica, sin mesetas simétricas ni senderos ondulados, y aceptó esa revisión de los mapas.
- **Registro.** Procedencia y medidas en `docs/design/recursos-visuales.md`.

## 2026-12-24 · Expresiones y lip sync

- **Resultado.** Los rigs tienen parpadeo, seis expresiones y bocas por visemas sincronizadas con los 27 audios (`VoiceLipSync`, `lipsync.json`). Allan los aprobó en el laboratorio.

## 2026-12-24 · Publicación desde GitHub

- **Resultado.** Un push a `beta/…` publica en una dirección temporal; uno a `release/…`, la oficial. No ejecutan pruebas, por decisión de Allan. Guía en `Exportacion_Web.md`.

## 2026-12-24 · Nombres nuevos y ajustes de los retos pedidos por Allan

- **Nombres.** Zona, desafío y reto en pantallas, diálogos y documentos; el modo de 10–14 años se llama «Normal». El código y el guardado no cambian.
- **Retos.** Marcas discretas sin textos dentro de las opciones, óvalos en las búsquedas, piezas que se arrastran, un solo terreno de arena, tarjetas grandes en desorden, sello sin esperas y cierre automático, letra estable en el candado y agua con corriente. La «Linterna mágica» pasa a «Busca en la oscuridad». El árbol del agua queda por delante de las losetas y florece al llegarle la corriente.
- **Recompensa.** «Desafío completado» muestra solo el logro, las estrellas y el puntaje.
- **Voces.** Regeneradas `n1_inicio_02_sofia` y `n5_inicio_02_sofia` con «cinco desafíos».
- **Laboratorio.** Juega con la misma `PointSession` que el juego y ofrece los 75 retos reales.

## 2026-12-25 · Portada y paisajes extendidos

- **Resultado.** Portada con `logo-portada.webp`, los rigs de los diálogos y el lema en una cinta de pergamino. Los seis mapas tienen un paisaje lateral que se funde con el papel, sin modificar los originales. Prueba: `tests/ui/visual_polish_test`.

## 2026-12-25 · Efectos, animaciones y sonido

- **Resultado.** `JuiceFx` y `AudioManager`; animaciones en portada, mapas, diálogos, recompensas, carta y los 21 formatos; 35 efectos y música, con interruptor propio. Los efectos suenan 6 dB más bajo para no tapar las voces.
- **Decisión de Allan.** «Menos movimiento» va en «Opciones».
- **Verificación.** 37 de 37 suites, 4022 comprobaciones. Sin probar en celular.

## 2026-12-25 · Adaptación a pantallas, etapa 1

- **Resultado.** Diálogos, avisos, pausa y velo cubren la ventana entera; la portada pierde el marco, porque dibujaba la silueta de un celular, y muestra un paisaje continuo.
- **Verificación.** 38 de 38 suites, 4086 comprobaciones, con la nueva `tests/ui/responsive_test`. Sin probar en web ni celular.

## 2026-12-25 · Interfaz y mapas aprobados

- **Decisión de Allan.** Aprobó los seis mapas y la interfaz vectorial: portada, selector de modo, «Opciones», botón de pausa, sellos y Carta Sellada.

## 2026-12-25 · Limpieza de la documentación

- **Resultado.** Se eliminaron los planes ya ejecutados (efectos, formatos dinámicos y diálogos), el informe de continuidad y el de QA; sus reglas vigentes pasaron a `CLAUDE.md`, el GDD y `DESIGN.md`. Los siete registros de arte quedaron en `docs/design/recursos-visuales.md`, y se corrigieron las contradicciones entre documentos.

## 2026-12-25 · Configuración inicial, «Borrar avance» y ajustes más seguros

- **Resultado.** La primera vez, el juego abre «Prepara tu aventura» con la dificultad, el audio y los demás ajustes. «Opciones» permite borrar el avance de cada modo, con advertencia y confirmación. Los ajustes se guardan ahora con la misma escritura segura que el avance (`SafeFile`).
- **Decisiones de Allan.** Pidió la pantalla inicial, sin llamarla «Opciones», y el borrado por modo con aviso previo.
- **Criterios.** Quien ya jugaba no ve la configuración inicial. Con el modo debug se borra solo el avance de debug.
- **Verificación.** 39 de 39 suites, 4142 comprobaciones, con la nueva `tests/game/setup_reset_test`. Sin probar en web ni celular.

## 2026-12-25 · Nubes y aves sobre los mapas

- **Resultado.** El mapa general y los de cada zona tienen cielo: unas cinco nubes translúcidas que derivan despacio con su sombra cálida sobre el terreno y, cada 7 a 16 s (la primera a los 2–4 s), un ave o una bandada escalonada de dos o tres que cruza en diagonal con su aleteo. `MapAmbientLayer` (`scenes/ui/`) la crea `ImageBoard` en los tableros con `map_frame`, como primer hijo, debajo de medallones y etiquetas y sin recibir toques. En pantalla ancha, `PaperBackdrop` pinta el mismo cielo sobre el paisaje lateral con dos `MapAmbientMirror`.
- **Criterios.** Con «Menos movimiento» las nubes quedan quietas y no salen aves. El borde de las nubes del paisaje lateral se ajusta al píxel donde recorta el tablero, para que no quede una línea en la unión.
- **Verificación.** Nueva `tests/ui/map_ambient_test` (29 comprobaciones) y las suites de mapas, fondo, efectos y flujo: 6 de 6, 592 comprobaciones, sin sonido y sin errores ni warnings nuevos. Capturas revisadas en retrato y 1280 × 720. Sin probar en web ni celular.

## 2026-12-25 · Bordes limpios, viento en El Santuario y agua animada

- **Resultado.** El paisaje lateral empieza más afuera en cada mapa (`ImageBoard.EXTENSION_SKIP`) y se estira para seguir llegando al borde, y el fundido con el mapa bajó de 44 a 14 px: ya no se duplican ni se vuelven fantasma los árboles rosados del Oasis ni las nubes pintadas del mapa general. Sofía y Mateo pasaron a una capa propia (`MapGuideLayer`) encima del cielo y debajo de los medallones, así que nubes, aves y viento pasan detrás de ellos. El Santuario no tiene nubes: ráfagas finas color crema con sombra cálida, motas de arena en diagonal y aves más espaciadas (`MapAmbientLayer.Weather.DESERT_WIND`), también sobre el paisaje lateral. El Valle de las Aguas y el Oasis Escondido tienen agua viva (`MapWaterLayer` y `map_water.gdshader`) limitada a sus máscaras nuevas.
- **Decisiones de Allan.** Pidió las cuatro mejoras tras revisar los mapas con el ambiente nuevo y generó las máscaras de agua.
- **Criterios.** Con «Menos movimiento», el agua se congela y no hay viento, arena ni aves. Los efectos de agua solo tocan los píxeles turquesa o de espuma dentro de la máscara, para no mover rocas ni palmeras. En el borde izquierdo del mapa general el salto es mayor (0,17) porque su extensión repite allí las nubes del borde.
- **Verificación.** `tests/ui/map_ambient_test` ampliada a 97 comprobaciones (desierto, agua, orden de capas y las cinco zonas), más `visual_polish_test` y `game_flow_test`: 3 de 3, sin sonido y sin errores ni warnings nuevos. Capturas revisadas en 540 × 960 y 1280 × 720. Sin probar en web ni celular.

## 2026-12-25 · Mapas sin cortes a los lados

- **Resultado.** El paisaje lateral continúa el mapa sin franjas ni cortes en cualquier ancho. La causa era que cada extensión redibuja el mapa desplazado y con otra escala; ahora `tools/generar_panoramas.py` la alinea con el original y genera un panorama por mapa (`assets/mapa/panoramas/`). En pantallas más anchas que el panorama, los lados siguen en espejo en vez de desvanecerse en el papel. El río del Valle se anima también fuera del mapa, y nubes, aves y viento son una sola capa a todo el ancho: desapareció la línea de 1 px que se veía en las nubes al cruzar el borde, y con ella `MapAmbientMirror`.
- **Decisión de Allan.** Pidió quitar los cortes en todos los tamaños, también en escritorio, y conservar nubes, viento y agua.
- **Criterios.** Los mapas y las extensiones originales no cambian. Junto al borde del mapa se ve el panorama; en vertical, sin lados, se ve el original completo. Esta entrada reemplaza lo dicho antes sobre `EXTENSION_SKIP` y el fundido de 14 px.
- **Verificación.** 40 de 40 suites, 4288 comprobaciones. Capturas de la portada y los seis mapas en 390 × 844, 554 × 748, 768 × 1024, 1366 × 768, 1720 × 720, 1920 × 1080 y 1900 × 534. Sin probar en web ni celular.

## 2026-12-25 · Lados desvanecidos en pantallas grandes

- **Resultado.** Cuando la ventana es más ancha que el paisaje, sus extremos se desvanecen hacia el papel en lugar de continuar en espejo, también en la portada. Nubes, aves y viento se limitan al paisaje visible y se desvanecen con la misma curva (`map_sky_fade.gdshader`). En celular y tableta vertical no cambia nada.
- **Decisión de Allan.** Prefirió el desvanecido a la simetría del espejo, y que las aves vuelen solo sobre el mapa visible.
- **Verificación.** 40 de 40 suites. Capturas de la portada y los seis mapas en 768 × 1024, 1024 × 768, 1360 × 853, 1920 × 1080 y 1900 × 534. Sin probar en web ni celular.

## 2026-12-25 · El reloj empieza al jugar

- **Resultado.** En cada reto, el reloj arranca al terminar la lectura de la consigna o con el primer toque sobre el reto, lo que ocurra primero. Sin lectura en voz alta, solo arranca con ese toque. El premio por rapidez se mide desde el mismo momento.
- **Decisión de Allan.** Pidió que empezar a jugar inicie el tiempo aunque la lectura siga.
- **Verificación.** `score_test` (con comprobaciones nuevas), `lab_game_test`, `new_action_flow_test`, `choice_flow_test` y `difficulty_test`. Sin probar en web ni celular.

## 2026-12-25 · Pruebas del recorrido completo

- **Resultado.** `tests/journey/` juega la expedición real de principio a fin, una vez en Fácil y otra en Normal: los 75 retos, los cinco sellos, la Carta Sellada y «Borrar avance», tocando todos los botones que aparecen. Alcance y atajos en `tests/README.md`. El juego no cambió.
- **Decisión de Allan.** Pidió una prueba por modo que juegue todos los retos y toque todos los botones. Solo se ejecuta cuando él pide expresamente el recorrido completo (`--journey`); no forma parte de la batería.
- **Criterios.** `score_test` fallaba en equipos sin voz del sistema porque esperaba el reloj sin tocar el reto; ahora da ese primer toque.
- **Verificación.** Los dos recorridos pasan (1421 comprobaciones, 75 retos y 290 botones cada uno). Batería completa: 41 de 42 suites; la restante, `score_test`, pasa tras corregirla (84). Sin ventana: no se revisaron capturas. Sin probar en web ni celular.

## 2026-12-27 · Descarga y arranque más rápidos

- **Resultado.** Un dispositivo nuevo descarga unos 28 MB en lugar de 55. En una simulación de celular lento, abrir el juego ya descargado baja de unos 12 a unos 6,6 s. Al arrancar solo se carga la portada: los retos, los mapas de zona y las pantallas se cargan al abrirlos. La pantalla de carga muestra el porcentaje y después «Abriendo el mapa…». Los laboratorios y las imágenes sin uso ya no se exportan.
- **Decisión de Allan.** Pidió mejorarlo lo más posible, aunque los cambios fueran arriesgados, en una rama aparte (`perf/carga-rapida`).
- **Criterios.** Imágenes, música y voces se recomprimieron; los originales de `assets/branding/` no cambian. Al arrancar se comprueba que los retos existan y cada desafío se valida a fondo al abrirlo. Se descartó compilar un Godot sin 3D: ahorra cerca de 1 MB y exige mucho mantenimiento.
- **Verificación.** 40 suites (`responsive_test` se ajustó: en vertical el paisaje lateral queda tapado y ya no se carga). PWA exportada y recorrida en Chrome hasta el primer reto, y abierta sin conexión. Recorrido completo en GitHub, ahora automático en las ramas `journey/…`: 1421 comprobaciones en cada modo. Allan aprobó el audio recomprimido y probó la versión en su celular: cargó muy rápido.

## 2026-12-27 · Piezas sin lugar fijo y carta que se lee sola

- **Resultado.** En «Arma la escena», la opción `any_place` acepta cada pieza correcta en cualquier lugar y toda la ilustración recibe piezas; la usan `N4-P5-E3` (vara) y `N5-P5-E3` (interior del Arca). El mensaje de la Carta Sellada se lee solo la primera vez que se abre; después, con «Escuchar mensaje».
- **Decisiones de Allan.** En esos dos retos solo importa qué piezas se ponen. La lectura automática ocurre únicamente la primera vez.
- **Criterios.** Los distractores siguen siendo un error. Las zonas 1, 2 y 3 conservan lugares fijos: el Arca y el Propiciatorio tienen una forma concreta, y la consigna de las Tablas pide ponerlas en orden. Con la lectura desactivada, la carta se abre en silencio.
- **Verificación.** Pruebas de «Arma la escena», contenido de las zonas 4 y 5, carta, diálogos, laboratorio y recorrido del juego, sin sonido, con capturas revisadas. Sin probar en web ni celular.

## 2026-12-27 · Volver a escuchar los diálogos

- **Resultado.** La portada tiene un botón pequeño con un globo que abre una página con las 12 escenas de Sofía y Mateo, agrupadas por zona, para repetirlas con voz y animación. También se abre al tocar a Sofía o Mateo, y «Cómo jugar» lo explica.
- **Decisión de Allan.** Pidió una página propia en la pantalla inicial, aparte del laboratorio, que las escenas se desbloqueen al avanzar y un botón sutil en lugar del grande. Aprobó el resultado tras verlo en la dirección de prueba.
- **Criterios.** Solo se repite lo ya visto, en cualquiera de los dos modos; lo demás lleva candado y explica cómo descubrirlo, para no adelantar el final. Repetir no cambia el avance ni quita la presentación pendiente en el otro modo.
- **Verificación.** Diez suites del juego y la interfaz, sin sonido, con capturas revisadas. El recorrido completo se actualizó para tocar la página, pero no se ejecutó. PWA exportada y publicada en la dirección de prueba.

## 2026-12-27 · Estrellas y rango más exigentes

- **Resultado.** Las estrellas dependen de los errores de todo el desafío y ya no de los puntos: antes, el premio por rapidez permitía 3 estrellas con muchos errores en un reto. «Gran Arqueólogo» exige las 75 estrellas, y «Mis puntos» dice cuántas faltan. Reglas en el GDD, «Tiempo y puntuación». El archivo de avance pasa a la versión 7 y lee los anteriores.
- **Decisión de Allan.** Pidió más exigencia y que una sola estrella pendiente impida el rango más alto.
- **Criterios.** Los límites (1 y 3 errores) se ajustan en `data/puntuacion/reglas.tres`. Un avance anterior conserva las estrellas que ya mostraba. Los puntos y el premio por rapidez no cambian.
- **Verificación.** Ocho suites de puntaje, avance, modos, carta y recorrido del juego, sin sonido. La comprobación de estrellas del recorrido completo se ajustó, pero no se ejecutó. Sin probar en web ni celular.

## 2026-12-27 · Letra y botones más grandes

- **Resultado.** Ningún texto del juego baja de 28 unidades (14 px en un celular de 360; antes había textos de 9,5 px) y lo que se lee para jugar usa 32 o más, salvo pies de pieza y viñeta y avisos largos, en 28. Los botones de la cabecera se tocan en 96 unidades. Cambiaron de composición «Ordena la historia» (orden y viñetas en dos columnas), «Arma la escena» (fichas más anchas) y la bandeja de la Carta Sellada (dos filas).
- **Decisión de Allan.** Aprobó los mínimos de 28 y 32 tras revisar una auditoría visual externa, y pidió que las ramas nuevas lleven nombre en inglés.
- **Criterios.** En «Diferencias» el rótulo sigue al lado: arriba quitaría alto a las imágenes. Muesca, barras y paneles laterales en PC quedan fuera.
- **Verificación.** Prueba nueva `readable_text_test`: todas las pantallas, los avisos, los diálogos y los retos, en la ventana de menos alto. Batería completa: 41 de 41 suites. Capturas de antes y después en siete tamaños, de 320 × 568 a 1920 × 1080. Sin probar en web ni celular.

## 2026-12-28 · Ícono de lectura de la carta

- **Resultado.** «Escuchar mensaje» utiliza un altavoz blanco, plano y discreto, en SVG, para la cara azul del botón. El ajuste de audio de la cabecera conserva su icono.
- **Decisión de Allan.** Pidió corregir el contraste del altavoz y, tras revisar la primera propuesta, prefirió un icono plano y sutil, sin rediseñar el botón.
- **Verificación.** `readable_text_test` y `sealed_letter_test`: 484 comprobaciones correctas. Capturas revisadas en Godot a 360 × 735, 720 × 1470 y 1280 × 720, sin audio. Sin verificar en la PWA ni en un dispositivo físico.

## 2026-12-29 · Fidelidad de tres retos al Manual para Maestros

- **Resultado.** En `N2-P5-E2` se indica que hay objetos mal ubicados y se explica la ubicación correcta de las Tablas de la Ley, la vara, el maná y el candelabro. En `N3-P5-E3` la pista ya no implica que las tablas fueran el único contenido del Arca. En `N4-P5-E1` se enseña el servicio humilde sin atribuirle una oración a Aarón.
- **Decisión de Allan.** Aprobó las correcciones y pidió conservar la ilustración del rompecabezas, mencionar las tablas en la explicación final y publicar en la dirección oficial después de revisar las capturas.
- **Criterios.** Ambos modos comparten los textos; no se modifican las ilustraciones, las soluciones ni las mecánicas. Se actualiza también la planificación.
- **Verificación.** Godot 4.8: rompecabezas resuelto en Fácil y Normal, pistas verificadas ante errores, cuatro capturas a 720 × 1280; `readable_text_test` pasó sus 316 comprobaciones sin errores de script (aviso de recursos al cerrar el motor). Sin probar en un dispositivo físico.

## 2026-12-30 · Pruebas nocturnas en GitHub

- **Resultado.** `nocturna.yml` prueba el juego cada noche: partidas al azar en ambos modos, memoria, estabilidad, capturas y la PWA en Chromium, Firefox y WebKit (primera visita, sin conexión y actualización). Si algo falla, abre un aviso en GitHub. La batería normal suma pruebas de archivos, contenido, puntaje, guardados dañados y bordes de botones. Ver `tests/README.md`. «Regresar a Biblia360» sube de 27 a 28, el mínimo de letra.
- **Decisión de Allan.** Pidió pasar a GitHub Actions las pruebas que faltaban, porque la auditoría programada falla a menudo, y aprobó el cambio de letra.
- **Verificación.** Todas las pruebas nocturnas pasaron en GitHub; `readable_text_test` y `responsive_test`, 398 comprobaciones correctas. La ejecución diaria empieza al integrar la rama en `main`. Capturas de referencia sin aprobar y sin probar en un dispositivo físico.

## 2026-12-31 · Voz de `N2-P5-E2` al día

- **Resultado.** La narración del rompecabezas del Arca dice la consigna corregida el 29 de diciembre; antes repetía la anterior.
- **Decisión de Allan.** Escuchó la nueva toma y la aprobó.
- **Verificación.** `content_files_test` comprueba que cada voz corresponda a su texto actual, ya sin excepciones.

## 2026-12-31 · Etiquetas centradas en el mapa general

- **Resultado.** El nombre y el estado de cada zona van centrados en su etiqueta, como los de los desafíos. Antes quedaban a la izquierda y, en celulares altos, sobraba espacio a la derecha.
- **Decisión de Allan.** Lo vio al revisar las capturas y aprobó centrar el texto en lugar de añadir margen, que apretaría los demás tamaños.
- **Verificación.** Antes y después comparados en cinco tamaños, con zonas bloqueadas, disponibles y completadas; `readable_text_test`, `responsive_test` y `game_flow_test`, 669 comprobaciones correctas. Sin probar en un dispositivo físico.
