# Pendientes · El cofre del tesoro

Lista vigente de lo que falta, ampliada por Allan el 2026-12-23. Marca cada casilla al terminar y registra el hito en `docs/BITACORA.md`.

**Orden.** El contenido va antes que las narraciones, para no grabar textos que luego cambien. La estética va antes que los mapas, para dibujarlos con el estilo ya decidido. La prueba en celulares se hace al final, con un primer vistazo cuanto antes para detectar fallas graves.

## 0. Ajustes pedidos por Allan (2026-12-24)

Van primero y en este orden. Se marca cada casilla al terminarla y probarla.

- [x] **0.1 Nomenclatura.** Los 5 mapas grandes son **zonas**; los círculos de cada mapa son **desafíos** (5 por zona); cada actividad es un **reto** (3 por desafío). Cambiarla en la documentación y en todos los textos del juego. Reemplaza a «nivel / zona desafío / reto».
- [x] **0.2 Desafío completado.** La ventana muestra solo que se completó, las estrellas y el puntaje, sin la lista de desafíos ni el siguiente. «¡Continuar!» vuelve al mapa de la zona, que muestra desbloqueado el siguiente desafío.
- [x] **0.3 «¿Quién o qué es?».** Imágenes más grandes y en cierto desorden (una arriba, otra en medio, otra más abajo), con un solape leve que no tape ninguna.
- [x] **0.4 Opciones sin texto extra.** Al comprobar, la opción solo se pone verde con el gancho o roja, sin «¡Esta es!», «bien», «revisa» ni otro texto que empuje el contenido. El mensaje de abajo se mantiene. Aplica a todos los formatos con opciones o casillas.
- [x] **0.5 «Encuentra las diferencias» y búsquedas.** Marcar con un óvalo ajustado al objeto, sin gancho, sin signo de error y sin el mensaje «Aquí no».
- [x] **0.6 «Arma la escena».** Quitar «revisa» de piezas y espacios. Arrastrar las piezas en vez de tocar dos veces: al soltarlas van al espacio más cercano y, si quedan lejos, regresan a la bandeja. Sin contornos ni números en los espacios.
- [x] **0.7 «Inspector con sello».** Al acertar, la tarjeta siguiente aparece sin esperar la animación; al fallar se mantiene la penalización. Al terminar las tarjetas, el reto se cierra solo, sin «Continuar».
- [x] **0.8 «Linterna mágica» pasa a llamarse «Busca en la oscuridad».** Cada hallazgo se marca solo con un círculo sencillo, sin cuadro, texto ni gancho.
- [x] **0.9 «Excavación en la arena».** Un solo espacio grande cubierto de arena con los tres objetos mezclados, sin cuadros ni nombres; cada objeto conserva su área táctil.
- [x] **0.10 Voces.** Regenerar `n1_inicio_02_sofia` y `n5_inicio_02_sofia`, y su lip sync, con «cinco desafíos». Falta escucharlas (6.2).

- [x] **0.11 Segundo repaso (2026-12-24).** Óvalos finos y translúcidos en diferencias, búsquedas y excavación; «Arma la escena» sin marcas al acertar; texto del candado siempre del mismo tamaño; agua con corriente animada.

## 1. Revisión del contenido (75 retos)

- [ ] Coherencia: la consigna, las opciones, la respuesta, la pista y la explicación dicen lo mismo y no se contradicen.
- [ ] Una sola respuesta defendible, sin opciones ambiguas ni obvias.
- [ ] Dificultad adecuada: los mismos textos y tres opciones deben servir a los dos rangos (5–9 y 10–14).
- [x] Dudas del guion resueltas con Allan (2026-12-24): `N1-P5-E2`, `N2-P1-E3`, `N3-P4-E2`, `N3-P5-E1`, `N5-P1-E1` y `N5-P3-E2`.
- [ ] Citas y datos bíblicos comprobados con el texto; mensaje acorde con el valor de la zona.
- [ ] Ortografía, tono y repeticiones entre desafíos. La pista ayuda sin regalar la respuesta.
- [ ] Las correcciones se aplican en `data/expedicion/` y en `docs/Planificacion_Trivias_EBV_2026.md`.
- [ ] Visto bueno del equipo de la EBV sobre el contenido bíblico.

## 2. Revisión de cada formato de reto (12 formatos)

- [ ] Reunir los ajustes concretos que ha visto Allan: reto o formato, qué pasa y qué se espera.
- [ ] Jugar cada formato en ambas dificultades: claridad de la instrucción, tamaño táctil, error, pista, ayuda y cierre.
- [ ] «¿Qué harías tú?»: decidir si sus 12 retos llevan dibujos; hoy son solo texto.
- [ ] Aclarar las fallas esporádicas de las pruebas de «Pareo» (Zona 5) y «Ordena la palabra».

### Pruebas dinámicas (9 formatos nuevos, ya en las zonas)

- [ ] Prueba de Allan en celular: ritmo, tamaño y claridad de cada una; ajustar velocidades y tiempos.
- [x] «Con pistas / Sin pistas»: son los modos Fácil y Normal, sobre un solo banco de 75 retos (2026-12-24).
- [x] Llevarlas a las zonas, detenerlas en la pausa y añadirlas al GDD.
- [ ] Arte y sonido definitivos (opcional): canasta, fondos, candado, arena, losetas y manantial se dibujan por código o son provisionales. En «Flujo de agua», para el agente de arte: borde del manantial y pozo de llegada (`PathEnds`). El árbol ya tiene ilustraciones SVG (`PathGoal`), pendientes del visto bueno de Allan, y el agua es un shader.

### Tiempo y puntuación (2026-12-24)

- [x] Reloj por desafío, puntos, estrellas, rangos, «Mis puntos» y «Jugar sin tiempo».
- [x] Primer recorte de tiempos, a petición de Allan: cerca de 40 % menos en Fácil y 33 % menos en Normal (2026-12-24).
- [ ] Confirmar los tiempos nuevos (`data/puntuacion/reglas.tres`) en celular y con niños de ambos rangos.
- [ ] Acabado visual con el estilo nuevo: reloj de arena, estrellas, insignias de rango, animaciones y sonidos. Hoy el reloj y las estrellas se dibujan por código.

## 3. Estética general

- [x] Definir el estilo gráfico nuevo y aprobar el piloto del Oasis con los exploradores adaptados (24-12-2026).
- [ ] Probar la dirección en dos o tres pantallas completas de Godot y aprobar los cinco fondos nuevos.
- [ ] Revisar juntas todas las pantallas: jerarquía, espacios, color, tipografía, iconos y coherencia entre ilustraciones.
- [ ] Aprobación de Allan: selector de dificultad, sellos, Carta Sellada, «Opciones», botón de pausa, icono y pantalla de carga.
- [x] Animaciones de celebración al acertar y al completar desafío, zona y carta; transiciones entre pantallas y efectos en los 21 formatos (2026-12-25). Ver `docs/PLAN_EFECTOS_Y_JUICE.md`.
- [ ] Revisar en celular el ritmo de las animaciones y su fluidez.
- [x] Registrar la dirección vectorial de detalle intermedio y la adaptación aprobada de Mateo y Sofía en `DESIGN.md` (24-12-2026).
- [x] Etapa 4: migrar familia de componentes, cabeceras, botones, tarjetas, medallones, retos, recompensas, cuaderno, Carta Sellada, diálogos y auxiliares; guías decorativos sin invadir marcadores. [Registro](design/interfaz-vectorial.md).
- [ ] Revisar la beta de etapa 4 en pantallas reales, especialmente mapa, retos, diálogo, Carta Sellada, opciones y accesibilidad. No se da por aprobada sin revisión de Allan.

## 4. Mapas y recursos visuales

Migración por etapas según `DESIGN.md`.

- [x] Etapa 1: integrar las bases de diálogo vectoriales de Mateo y Sofía y el mapa piloto Oasis Escondido (756 × 1344); recalibrar sus cinco desafíos.
- [ ] Crear parches vectoriales de parpadeo alineados y expresiones derivadas; verificar animaciones en el juego.
- [x] Etapa 2: rediseñar e integrar en rama de revisión Campamento Base, Valle de las Aguas, Cumbre de Piedra, Santuario y mapa general; mantener 9:16 y ajustar los 25 desafíos al sendero.
- [ ] Comprobar hitboxes reales y aspecto en celular (Allan revisó la PWA inicial y autorizó continuar); ver `docs/design/mapas-vectoriales.md`.
- [x] Etapa 3A: seis recompensas/iconos, 18 tarjetas de objetos y canasta compartida (25 PNG), integrados en rama de revisión; Allan revisó la PWA y autorizó continuar.
- [x] Etapa 3B1: 18 tarjetas de retratos/lugares y 8 escenas de rompecabezas/linterna (26 PNG); recalibrar dos conjuntos de zonas y conservar respuestas. [Registro](design/escenas-tarjetas-vectoriales.md).
- [ ] Revisar la PWA de etapa 3B1 y comprobar las búsquedas reales con linterna.
- [x] Etapa 3B2: 34 recursos de diferencias, Arca y montaje; preservar cantidad de objetivos y escalas, recalibrar seis conjuntos de zonas. [Registro](design/montaje-diferencias-vectoriales.md).
- [ ] Revisar en PWA el montaje y las zonas de diferencias de la etapa 3B2.
- [x] Etapa 3C: dos metas, cinco símbolos de sellos, estrellas, reloj y ajustes decorativos de losetas, manantial, candado y burbujas. [Registro](design/dinamicas-vectoriales.md).
- [ ] Revisar las dinámicas y los estados de sello/reloj/estrellas en la beta de la etapa 3C.
- [x] Inventariar recursos gráficos y comprobar qué tarjetas usan los 83 archivos de retos/variantes vigentes. Ver `docs/design/objetos-vectoriales.md`.
- [x] Reemplazar la canasta provisional en «Cuenta y reparte» y «Atrapa en la canasta», con área de captura alineada al PNG nuevo; regresión y revisión visual completa pendientes.
- [ ] Opcional: viñetas dibujadas para las 5 «Ordena la historia» (19 en total), hoy solo texto, y metas de «Flujo de agua» con el nuevo estilo vectorial de detalle intermedio (hoy SVG).
- [ ] Vigilar el peso: cada dispositivo nuevo ya descarga unos 30 MB.

## 5. Adaptación a pantallas

Hallazgos y etapas en [`PLAN_RESPONSIVIDAD.md`](PLAN_RESPONSIVIDAD.md).

- [x] Etapa 1: diálogos, avisos y pausa oscurecen toda la ventana; portada sin marco y con paisaje continuo (2026-12-25). Falta la revisión de Allan.
- [ ] Celulares pequeños, normales y alargados, con muesca y barras del navegador.
- [ ] Tableta en vertical y horizontal.
- [ ] PC (1366×768, 1920×1080 y ultraancha): aprovechar el espacio lateral y evitar controles diminutos o estirados.
- [ ] Decidir qué ocurre con el celular en horizontal.
- [ ] Repasar todas las pantallas y los 12 formatos: textos sin cortar, zonas táctiles cómodas y sin solapamientos.

## 6. Sistema de diálogos y narraciones

Hoy `PromptNarrator` es provisional: usa la primera voz en español del sistema y lee solo la consigna y el mensaje de la carta. La calidad varía según el dispositivo y puede no haber voz.

### 6.1 Sistema de diálogos de Sofía y Mateo
Ver plan técnico completo en [`docs/PLAN_SISTEMA_DIALOGOS.md`](PLAN_SISTEMA_DIALOGOS.md) y borrador de textos en [`docs/GUION_DIALOGOS.md`](GUION_DIALOGOS.md).

- [x] Guion de Sofía y Mateo aprobado por Allan (2026-12-23).
- [ ] Definir si se añaden eventos extra (`docs/GUION_DIALOGOS.md`, sección 8).
- [x] Implementar el sistema propio de diálogos (`DialogueCharacter`, `DialogueStyle`, `DialogueLine`, `DialogueSequence` + `DialogueOverlay` configurable con retrato, texto y audio en bus `Voice`).
- [x] Disposición de los retratos: «Los dos», elegida por Allan (2026-12-23).
- [ ] Prueba de Allan en el juego: ventana, letra y ritmo.
- [ ] Dibujos de expresiones de Sofía y Mateo, a cargo de Allan: 12, con los nombres de `assets/personajes/README.md`. Se conectan solos.
- [x] Integrar las 12 escenas en `GameFlow` con persistencia de diálogos vistos (`seen_dialogues`) y cubrirlo con `tests/game/dialogue_test.gd`.

### 6.2 Narraciones y producción de audio
- [x] Voces de los diálogos: las 27, generadas con `tools/generar_voces.py` (2026-12-24).
- [x] Voces definitivas aprobadas por Allan (2026-12-24): en ElevenLabs, `Emma` para **Sofía** y `Lucca` para **Mateo**.
- [ ] Confirmar que la licencia del plan de ElevenLabs permite publicar las voces y si pide atribución.
- [ ] Narrar también opciones, pistas, explicaciones e instrucciones, sobre todo en Fácil.
- [ ] Mejorar ritmo, pausas y pronunciación de nombres bíblicos y citas.
- [ ] Indicar que se está leyendo y permitir repetir o detener.
- [x] Regenerar `n1_inicio_02_sofia` y `n5_inicio_02_sofia`, y su lip sync, con «cinco zonas desafío» (2026-12-24). Superado por el cambio de nombres: ver 0.10.
- [ ] Escuchar esas dos voces y revisar su lip sync en pantalla.
- [ ] Si hay archivos de audio: comprobar que suenan sin conexión y medir cuánto pesan.

## 7. Música y efectos de sonido

Los 35 efectos y las 3 pistas de música están en `assets/audio/` (origen y licencia en su `LICENSES.txt`) y suenan por nombre con `AudioManager`.

- [ ] Visto bueno de Allan a la música de fondo: portada y mapa, zonas y Carta Sellada.
- [x] Reproducción en bucle y cambio suave entre pantallas (2026-12-25).
- [x] Bajar la música mientras se narra; callarla al pasar a segundo plano (2026-12-25).
- [ ] Escuchar todo en celular: volumen de música y efectos frente a las voces, y que los bucles no salten.
- [x] Efectos: toque, acierto, error amable, pista, desafío y zona completados, sello y carta.
- [x] Interruptores en «Opciones» y pausa: sonidos (todo), música y lectura (2026-12-25).
- [ ] Decidir si hace falta un volumen ajustable o apagar solo los efectos.
- [ ] Iniciar el audio tras el primer toque, porque los navegadores lo bloquean antes.
- [x] Registrar autor, fuente y licencia de cada pista (`assets/audio/LICENSES.txt`).

## 8. Dispositivos y publicación

- [ ] Botón «atrás» de Android, hoy sin manejar. Propuesta: abrir la pausa dentro de un desafío y volver de pantalla en el resto.
- [ ] Android y iPhone reales: instalación, toque, audio, uso sin conexión y los 12 formatos.
- [ ] Confirmar el límite de descarga de Firebase y elegir el plan antes del evento.
- [ ] Al compartir el juego: `GameSettings.DEBUG_OPTION` en `false` (también oculta «Laboratorios»), volver a excluir `scenes/lab/*, data/lab/*, assets/lab/*` en `export_presets.cfg` (Web y PWA), exportar y publicar. Por ahora sigue en `true` por decisión de Allan.

## Propuestas sin confirmar

Ideas de Claude; no implementarlas hasta que Allan las apruebe.

- **Prueba con niños:** 2 o 3 de cada rango de edad, observando dónde se atascan, antes del pulido final.
- **Varios niños por dispositivo:** perfiles con nombre o dibujo; hoy el avance se separa solo por dificultad.
- **Empezar de nuevo:** borrar el avance desde «Opciones», con confirmación, para pasar el dispositivo a otro niño.
- **Accesibilidad:** texto más grande y estados que no dependan solo del color.
- **Créditos:** equipo, música, ilustraciones, tipografías y licencias.
- **Aviso de versión nueva:** hoy hay que abrir la PWA dos veces con internet para actualizarla.
- **Guía para maestros:** una página con instalación, uso sin conexión y solución de problemas.
