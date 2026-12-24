# Pendientes · El cofre del tesoro

Lista vigente de lo que falta, ampliada por Allan el 2026-12-23. Marca cada casilla al terminar y registra el hito en `docs/BITACORA.md`.

**Orden.** El contenido va antes que las narraciones, para no grabar textos que luego cambien. La estética va antes que los mapas, para dibujarlos con el estilo ya decidido. La prueba en celulares se hace al final, con un primer vistazo cuanto antes para detectar fallas graves.

## 1. Revisión del contenido (150 ejercicios)

- [ ] Coherencia: la consigna, las opciones, la respuesta, la pista y la explicación dicen lo mismo y no se contradicen.
- [ ] Una sola respuesta defendible, sin opciones ambiguas ni obvias.
- [ ] Dificultad adecuada: vocabulario, longitud y razonamiento para Fácil (5–9) y Difícil (10–14), con diferencia real entre ambas.
- [ ] Citas y datos bíblicos comprobados con el texto; mensaje acorde con el valor del nivel.
- [ ] Ortografía, tono y repeticiones entre puntos. La pista ayuda sin regalar la respuesta.
- [ ] Las correcciones se aplican en `data/expedicion/` y en `docs/Planificacion_Trivias_EBV_2026.md`.
- [ ] Visto bueno del equipo de la EBV sobre el contenido bíblico.

## 2. Revisión de cada trivia (12 formatos)

- [ ] Reunir los ajustes concretos que ha visto Allan: ejercicio o formato, qué pasa y qué se espera.
- [ ] Jugar cada formato en ambas dificultades: claridad de la instrucción, tamaño táctil, error, pista, ayuda y cierre.
- [ ] «¿Qué harías tú?»: decidir si sus 12 ejercicios llevan dibujos; hoy son solo texto.
- [ ] Aclarar las fallas esporádicas de las pruebas de «Pareo» (Nivel 5) y «Ordena la palabra».

### Pruebas dinámicas (9 formatos nuevos, solo en el laboratorio)

- [ ] Prueba de Allan en celular: ritmo, tamaño y claridad de cada una; ajustar velocidades y tiempos.
- [ ] Decidir «Con pistas / Sin pistas» frente a las dos dificultades actuales.
- [ ] Elegir qué ejercicios reales reemplazan o complementan.
- [ ] Antes de llevarlas a los niveles: detener canasta y burbujas al abrir la pausa, que hoy se abre encima sin parar el ejercicio, y añadirlas al GDD.
- [ ] Arte y sonido definitivos (opcional): canasta, fondos, candado, arena, losetas, manantial y árbol se dibujan por código o son provisionales.

## 3. Estética general

- [ ] Revisar juntas todas las pantallas: jerarquía, espacios, color, tipografía, iconos y coherencia entre ilustraciones.
- [ ] Aprobación de Allan: selector de dificultad, sellos, Carta Sellada, «Opciones», botón de pausa, icono y pantalla de carga.
- [ ] Animaciones de celebración al acertar y al completar punto, nivel y carta; transiciones entre pantallas.
- [ ] Actualizar `DESIGN.md` con lo que se decida.

## 4. Mapas y recursos visuales

Los actuales son temporales, aunque estén integrados.

- [ ] Rehacer o pulir los 6 mapas de `assets/mapa/` (hoy 756 × 1344), con más resolución y un estilo común. Si cambia la composición, ajustar las posiciones de los medallones.
- [ ] Inventariar los demás recursos y decidir cuáles se conservan, se pulen o se rehacen.
- [ ] Reemplazar los dibujos de `assets/provisional/`: semáforo verde y rojo (`N3-P3-E3` Fácil) y canasta de «Cuenta y reparte».
- [ ] Vigilar el peso: cada dispositivo nuevo ya descarga unos 30 MB.

## 5. Adaptación a pantallas

- [ ] Celulares pequeños, normales y alargados, con muesca y barras del navegador.
- [ ] Tableta en vertical y horizontal.
- [ ] PC (1366×768, 1920×1080 y ultraancha): aprovechar el espacio lateral y evitar controles diminutos o estirados.
- [ ] Decidir qué ocurre con el celular en horizontal.
- [ ] Repasar todas las pantallas y los 12 formatos: textos sin cortar, zonas táctiles cómodas y sin solapamientos.

## 6. Sistema de diálogos y narraciones

Hoy `PromptNarrator` es provisional: usa la primera voz en español del sistema y lee solo la consigna y el mensaje de la carta. La calidad varía según el dispositivo y puede no haber voz.

### 6.1 Sistema de diálogos de Emma y Lucca
Ver plan técnico completo en [`docs/PLAN_SISTEMA_DIALOGOS.md`](PLAN_SISTEMA_DIALOGOS.md) y borrador de textos en [`docs/GUION_DIALOGOS.md`](GUION_DIALOGOS.md).

- [x] Guion de Emma y Lucca aprobado por Allan (2026-12-23).
- [ ] Definir si se añaden eventos extra (`docs/GUION_DIALOGOS.md`, sección 8).
- [x] Implementar el sistema propio de diálogos (`DialogueCharacter`, `DialogueStyle`, `DialogueLine`, `DialogueSequence` + `DialogueOverlay` configurable con retrato, texto y audio en bus `Voice`).
- [x] Disposición de los retratos: «Los dos», elegida por Allan (2026-12-23).
- [ ] Prueba de Allan en el juego: ventana, letra y ritmo.
- [ ] Dibujos de expresiones de Emma y Lucca, a cargo de Allan: 12, con los nombres de `assets/personajes/README.md`. Se conectan solos.
- [x] Integrar las 12 escenas en `GameFlow` con persistencia de diálogos vistos (`seen_dialogues`) y cubrirlo con `tests/game/dialogue_test.gd`.

### 6.2 Narraciones y producción de audio
- [ ] Voces de los diálogos, a cargo de Allan: 27, con los nombres de `assets/audio/dialogues/README.md`. Se conectan solas.
- [ ] Confirmar voces definitivas (ya hay voces creadas de **Emma** y **Lucca** en ElevenLabs; esperar a cerrar contenido y guion antes de generar en lote).
- [ ] Narrar también opciones, pistas, explicaciones e instrucciones, sobre todo en Fácil.
- [ ] Mejorar ritmo, pausas y pronunciación de nombres bíblicos y citas.
- [ ] Indicar que se está leyendo y permitir repetir o detener.
- [ ] Si hay archivos de audio: comprobar que suenan sin conexión y medir cuánto pesan.

## 7. Música y efectos de sonido

El juego no tiene archivos de audio.

- [ ] Elegir la música de fondo: portada y mapa, niveles y Carta Sellada; con licencia que permita publicarla.
- [ ] Reproducción en bucle y cambio suave entre pantallas.
- [ ] Bajar la música mientras se narra; callarla al pasar a segundo plano.
- [ ] Efectos: toque, acierto, error amable, pista, punto y nivel completados, sello y carta.
- [ ] Controles separados en «Opciones» y pausa: música, efectos y narración, con volumen y silencio, guardados en `GameSettings`.
- [ ] Iniciar el audio tras el primer toque, porque los navegadores lo bloquean antes.
- [ ] Registrar autor, fuente y licencia de cada pista.

## 8. Dispositivos y publicación

- [ ] Botón «atrás» de Android, hoy sin manejar. Propuesta: abrir la pausa dentro de un punto y volver de pantalla en el resto.
- [ ] Android y iPhone reales: instalación, toque, audio, uso sin conexión y los 12 formatos.
- [ ] Confirmar el límite de descarga de Firebase y elegir el plan antes del evento.
- [ ] Al compartir el juego: `GameSettings.DEBUG_OPTION` en `false` (también oculta «Laboratorios»), volver a excluir `scenes/lab/*, data/lab/*, assets/lab/*` en `export_presets.cfg` (Web y PWA), exportar y publicar. Por ahora sigue en `true` por decisión de Allan.

## Propuestas sin confirmar

Ideas de Claude; no implementarlas hasta que Allan las apruebe.

- **Prueba con niños:** 2 o 3 de cada rango de edad, observando dónde se atascan, antes del pulido final.
- **Varios niños por dispositivo:** perfiles con nombre o dibujo; hoy el avance se separa solo por dificultad.
- **Empezar de nuevo:** borrar el avance desde «Opciones», con confirmación, para pasar el dispositivo a otro niño.
- **Accesibilidad:** texto más grande, menos movimiento y estados que no dependan solo del color.
- **Créditos:** equipo, música, ilustraciones, tipografías y licencias.
- **Aviso de versión nueva:** hoy hay que abrir la PWA dos veces con internet para actualizarla.
- **Guía para maestros:** una página con instalación, uso sin conexión y solución de problemas.
