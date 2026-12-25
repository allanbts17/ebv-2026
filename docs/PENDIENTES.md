# Pendientes · El cofre del tesoro

Lo que falta, por temas y en orden de trabajo. Al terminar algo, bórralo de aquí y registra el hito en `docs/BITACORA.md`.

**Orden.** El contenido va antes que las narraciones, para no grabar textos que luego cambien. La prueba en celulares se completa al final, con un primer vistazo cuanto antes para detectar fallas graves.

## 1. Contenido (75 retos)

Las correcciones se aplican en `data/expedicion/` y en `docs/Planificacion_Trivias_EBV_2026.md`.

- [ ] Coherencia: la consigna, las opciones, la respuesta, la pista y la explicación dicen lo mismo y no se contradicen.
- [ ] Una sola respuesta defendible, sin opciones ambiguas ni obvias.
- [ ] Dificultad adecuada: los mismos textos y tres opciones deben servir a los dos rangos (5–9 y 10–14).
- [ ] Citas y datos bíblicos comprobados con el texto; mensaje acorde con el valor de la zona.
- [ ] Ortografía, tono y repeticiones entre desafíos. La pista ayuda sin regalar la respuesta.
- [ ] Visto bueno del equipo de la EBV sobre el contenido bíblico.

## 2. Formatos de reto (17 en uso)

- [ ] Reunir los ajustes concretos que ha visto Allan: reto o formato, qué pasa y qué se espera.
- [ ] Jugar cada formato en ambos modos: claridad de la instrucción, tamaño táctil, error, pista, ayuda y cierre.
- [ ] Prueba de Allan en celular de los 9 formatos dinámicos: ritmo, tamaño y claridad; ajustar velocidades y tiempos.
- [ ] Confirmar los tiempos (`data/puntuacion/reglas.tres`) en celular y con niños de ambos rangos.
- [ ] «¿Qué harías tú?»: decidir si sus 5 retos llevan dibujos; hoy son solo texto.
- [ ] Aclarar las fallas esporádicas de las pruebas de «Pareo», «Ordena la palabra» y la búsqueda en la oscuridad de la zona 1.

## 3. Estética

- [ ] Aprobación de Allan: icono y pantalla de carga.
- [ ] Aprobación de Allan: árbol y metas de «Flujo de agua», reloj, estrellas y rangos.
- [ ] Prueba de Allan de los diálogos: ventana, letra y ritmo.
- [ ] Revisar juntas todas las pantallas: jerarquía, espacios, color, tipografía, iconos y coherencia entre ilustraciones.
- [ ] Revisar en celular las zonas táctiles de mapas, linterna, diferencias y montaje, y el ritmo y la fluidez de las animaciones y del agua.
- [ ] Opcional: viñetas para las 5 «Ordena la historia» (19 en total), hoy solo texto; borde del manantial y pozo de llegada (`PathEnds`); insignias de rango.
- [ ] Vigilar el peso: cada dispositivo nuevo ya descarga unos 30 MB.

## 4. Adaptación a pantallas

Decisiones y etapas en [`PLAN_RESPONSIVIDAD.md`](PLAN_RESPONSIVIDAD.md).

- [ ] Revisión de Allan de la etapa 1 (capas a todo el ancho y portada sin marco).
- [ ] Celulares pequeños, normales y alargados, con muesca y barras del navegador. Decidir qué ocurre en horizontal.
- [ ] Tableta en vertical y horizontal.
- [ ] PC (1366×768, 1920×1080 y ultraancha): aprovechar el espacio lateral y evitar controles diminutos o estirados.
- [ ] Repasar todas las pantallas y formatos: textos sin cortar, zonas táctiles cómodas y sin solapamientos.

## 5. Voces y narraciones

`PromptNarrator` es provisional: usa la primera voz en español del sistema y lee solo la consigna y el mensaje de la carta. La calidad varía según el dispositivo y puede no haber voz.

- [ ] Escuchar `n1_inicio_02_sofia` y `n5_inicio_02_sofia`, regeneradas con «cinco desafíos», y revisar su lip sync.
- [ ] Comprobar que las voces y el lip sync funcionan en la versión web, sin conexión y en celular.
- [ ] Confirmar que la licencia del plan de ElevenLabs permite publicar las voces y si pide atribución.
- [ ] Narrar también opciones, pistas, explicaciones e instrucciones, sobre todo en Fácil.
- [ ] Mejorar ritmo, pausas y pronunciación de nombres bíblicos y citas.
- [ ] Indicar que se está leyendo y permitir repetir o detener.
- [ ] Decidir si se añaden eventos extra (`docs/GUION_DIALOGOS.md`, sección 8).

## 6. Música y efectos

- [ ] Visto bueno de Allan a la música de cada pantalla y zona.
- [ ] Actualizar `assets/audio/LICENSES.txt` con las pistas actuales de `assets/audio/music/`: autor, origen y permiso para publicarlas.
- [ ] Escuchar todo en celular: volumen de música y efectos frente a las voces, y que los bucles no salten.
- [ ] Comprobar en navegador que la música arranca tras el primer toque, porque antes la bloquea.
- [ ] Decidir si hace falta un volumen ajustable o apagar solo los efectos.

## 7. Dispositivos y publicación

- [ ] Prueba de Allan de la configuración inicial y de «Borrar avance».
- [ ] Botón «atrás» de Android, hoy sin manejar. Propuesta: abrir la pausa dentro de un desafío y volver de pantalla en el resto.
- [ ] Android y iPhone reales: instalación, toque, audio, guardado, uso sin conexión y todos los formatos.
- [ ] Confirmar el límite de descarga de Firebase y elegir el plan antes del evento.
- [ ] Si algún día se retira el modo debug: `GameSettings.DEBUG_OPTION` en `false` (también oculta «Laboratorios»), excluir `scenes/lab/*, data/lab/*, assets/lab/*` en `export_presets.cfg` (Web y PWA), exportar y publicar. Por decisión de Allan, el juego se comparte con la opción visible y desactivada por defecto.

## Propuestas sin confirmar

No implementarlas hasta que Allan las apruebe.

- **Prueba con niños:** 2 o 3 de cada rango de edad, observando dónde se atascan, antes del pulido final.
- **Varios niños por dispositivo:** perfiles con nombre o dibujo; hoy el avance se separa solo por modo.
- **Accesibilidad:** texto más grande y estados que no dependan solo del color.
- **Créditos:** equipo, música, ilustraciones, tipografías y licencias.
- **Aviso de versión nueva:** hoy hay que abrir la PWA dos veces con internet para actualizarla.
- **Guía para maestros:** una página con instalación, uso sin conexión y solución de problemas.
- **Juegos de destreza:** apilar 6 piedras en el momento justo para formar un altar, o un gancho que oscila para recoger 3 objetos enterrados.
