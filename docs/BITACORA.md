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
