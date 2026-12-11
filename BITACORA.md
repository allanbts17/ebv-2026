# Bitácora de desarrollo · El cofre del tesoro

Una entrada por hito. Anota el resultado, la verificación, las decisiones que afecten al siguiente paso y el trabajo pendiente.

## 2026-12-10 · GDD y gráficos de prototipo disponibles

- **Resultado.** El GDD describe la expedición, diez tipos de trivia y el mapa de cinco zonas. Hay fondos del mapa y del nivel 1, una ilustración del Arca y cuatro piezas independientes.
- **Verificación.** Los archivos están en el espacio de trabajo. La integración y las pruebas en Godot quedan pendientes.
- **Siguiente paso.** Construir el laboratorio y probar «Escoge la mejor opción» con datos ficticios.

## 2026-12-10 · Primera entrega: laboratorio con «Escoge la mejor opción»

- **Resultado.** El proyecto abre en el laboratorio de trivias (escena principal `scenes/lab/trivia_lab.tscn`). Hay dos ejemplos ficticios de «Escoge la mejor opción», uno con tres tarjetas y otro con dos, guardados en `data/lab/` con el prefijo `lab_` y la marca «[Prueba]». La ronda aplica las reglas comunes del GDD: al acertar se ve la explicación y «Continuar»; al fallar, la pista e «Intentar de nuevo»; tras dos fallos, «Ver ayuda», que marca la respuesta para que el niño la toque. «Reiniciar» vuelve a empezar la ronda y borra los intentos.
- **Arquitectura.** Los datos (`TriviaExerciseData` y `ChoiceExerciseData`) contienen la consigna, las opciones, la solución, la pista y la explicación. La escena de cada formato extiende `TriviaExerciseView` y avisa el resultado con la señal `answered`. `TriviaRound` aplica las reglas de reintento, ayuda y reinicio para todos los formatos, con `AttemptTracker` y `TriviaFeedback`. `TriviaViewFactory` asocia cada tipo de datos con su escena. Para añadir una mecánica hace falta un recurso de datos, una vista y una línea en la fábrica.
- **Verificación.** Godot 4.7.2, Compatibility. La prueba `tests/lab/choice_flow_test.tscn` envía clics de ratón al viewport y recorre 29 comprobaciones: error con pista, bloqueo hasta reintentar, reintento, ayuda tras dos errores, acierto con explicación, toques ignorados tras acertar, reinicio y doble pulsación de «Continuar» en un mismo fotograma con un solo avance. Las capturas en 540×960 y 1280×720 confirman el diseño vertical y la columna centrada en ventana ancha. Se revisaron a ojo. La escena principal arranca sin errores.
  - Ejecutar: `Godot_v4.7.2-stable_win64_console.exe --path . res://tests/lab/choice_flow_test.tscn` (código de salida 0 si todo pasa; capturas en `%APPDATA%\Godot\app_userdata\EBV2026\test_screenshots`).
- **Decisiones.** Tras un error, las tarjetas se bloquean hasta pulsar «Intentar de nuevo», para que el niño lea la pista. Los estados de las tarjetas se distinguen por color y por texto («No es esta», «¡Esta es!», «Toca esta tarjeta»). No se usan símbolos como ✓ o ✗ porque la fuente por defecto podría no incluirlos en la web.
- **Pendiente.** Faltan las plantillas de exportación de 4.7.2 (solo están instaladas las de 4.1.3 y 4.2.2), así que la prueba en navegador queda pendiente. Falta probar con toque real en Android.
- **Siguiente paso.** Pareo, en el mismo laboratorio.
