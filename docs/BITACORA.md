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

## 2026-12-15 · Segunda mecánica: «Pareo»

- **Resultado.** El laboratorio ofrece dos ejemplos ficticios de Pareo (`data/lab/lab_pareo_*.tres`), uno con tres parejas y otro con cuatro. Sigue el GDD §5: el niño toca una tarjeta de cada grupo, en cualquier orden, y la combinación se comprueba al formarla. Una pareja correcta queda unida en verde con «Pareja N: ¡unidas!» y el contador «Parejas unidas: N de M» avanza. Una equivocada se marca «No van juntas», cuenta como error y se suelta al pulsar «Intentar de nuevo». El ejercicio se resuelve al unir la última pareja. El grupo derecho se mezcla en cada inicio y nunca queda alineado con el izquierdo.
- **Reglas.** Se aplican las comunes: error con pista, «Ver ayuda» tras dos errores, acierto con explicación, «Continuar» y «Reiniciar». La ayuda resuelve el siguiente paso: marca en amarillo la próxima pareja libre y el niño la une.
- **Arquitectura.** `PairingExerciseData` guarda los dos grupos; la solución es la posición (`left_items[i]` con `right_items[i]`). `PairingBoard` registra las parejas unidas, sin interfaz. `PairingExerciseView` maneja la elección, la comprobación y la representación; `PairingItem` es cada tarjeta. Cambios compartidos: `TriviaPalette` reúne colores y cajas de tarjetas y paneles. `TriviaExerciseView.get_help_message()` permite que cada formato explique su ayuda. `LabFlowTest` reúne los ayudantes de las pruebas del laboratorio.
- **Verificación.** Godot 4.7.2 (Linux, Compatibility sobre llvmpipe con Xvfb). `tests/lab/pairing_flow_test.tscn` recorre 49 comprobaciones con clics de ratón: elección, cambio y soltado de selección, inicio por el grupo derecho, pareja correcta unida e intocable, contador, error con pista sin deshacer las unidas, bloqueo hasta reintentar, ayuda de un solo paso, acierto final, reinicio sin tarjetas duplicadas, doble pulsación en la última tarjeta y en «Continuar» con un solo avance, validación de datos y del tablero, y que cuatro parejas con el panel de error quepan en 540×960 sin perder el margen superior. `choice_flow_test.tscn` sigue pasando. Las capturas (prefijo `pareo_`) en vertical y en ventana ancha se revisaron a ojo. La escena principal arranca sin errores.
- **Decisiones.** El tamaño admitido es de 2 a 4 parejas para que quepan en vertical. Como en «Escoge», tras un error las tarjetas se bloquean hasta pulsar «Intentar de nuevo» para que el niño lea la pista.
- **Pendiente.** Prueba en navegador y toque real en Android.
- **Siguiente paso.** «Ordena la palabra», en el mismo laboratorio.

## 2026-12-15 · Tercera mecánica: «Ordena la palabra»

- **Resultado.** El laboratorio ofrece dos ejemplos ficticios (`data/lab/lab_ordena_*.tres`): MAPA, con letras repetidas, y BRÚJULA, con tilde y siete letras. Sigue el GDD §7: tocar una ficha la pone en la primera casilla libre y tocar una casilla ocupada devuelve su letra a la bandeja. La ficha usada deja su hueco en la bandeja para que las demás no se muevan. «Listo» se activa con todas las casillas llenas y comprueba la palabra. Las letras repetidas son intercambiables y las tildes van en las fichas. Las fichas se mezclan en cada inicio sin mostrar ya la palabra.
- **Reglas.** Se aplican las comunes. Al fallar, cada casilla dice «bien» o «revisa». Al reintentar, las letras bien colocadas quedan fijas y las demás vuelven a la bandeja. La ayuda resuelve el siguiente paso: marca la primera casilla libre («aquí») y una ficha con su letra («toca»).
- **Arquitectura.** `WordOrderExerciseData` guarda la palabra (de 2 a 8 letras, sin espacios). `WordSlots` registra qué ficha ocupa cada casilla y cuáles están fijas, sin interfaz. `WordOrderExerciseView` maneja bandeja, casillas y «Listo». `LetterBox` representa tanto fichas como casillas.
- **Verificación.** Godot 4.7.2 (Linux, Compatibility, Xvfb). `tests/lab/word_order_flow_test.tscn` recorre 54 comprobaciones con clics de ratón: colocar y devolver letras, llenar huecos, «Listo» bloqueado hasta llenar, error con marcas por casilla, bloqueo hasta reintentar, letras fijas intocables, ayuda de un solo paso, acierto, letras repetidas en cualquier orden, reinicio limpio, doble pulsación de «Listo» y de «Continuar» con un solo avance, validación de datos y de las casillas, y diseño con siete y ocho letras. Las pruebas de «Escoge» y «Pareo» siguen pasando. Las capturas (prefijo `ordena_`) se revisaron a ojo.
- **Pendiente.** El catálogo del laboratorio llena ya la pantalla vertical con seis ejemplos; el próximo formato necesita una lista desplazable. Prueba en navegador y toque real en Android.
- **Siguiente paso.** «¿Quién es?», reutilizando la escena de selección con retratos.

