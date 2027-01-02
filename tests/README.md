# Pruebas QA

Con Godot 4.8 y Python 3 instalados, desde la raíz del repositorio (en Windows, `python` en
lugar de `python3`, e indica el ejecutable de consola con `--godot` o la variable `GODOT`):

```sh
python3 tools/run_qa.py
python3 tools/run_qa.py --suite progress_integrity_test --suite theme_test
python3 tools/run_qa.py --visual --suite theme_test
```

El runner importa antes de ejecutar (verifica con una segunda importación si
la caché inicial reporta errores), descubre las escenas `*_test.tscn`, ejecuta como máximo tres
en paralelo (una si se solicita ventana), aísla los archivos de usuario y conserva los
logs en `build/qa/run-*/`. Antes de iniciar cada escena se comprueba que `user://`
esté realmente aislado; si la plataforma no admite la ruta aislada, la prueba aborta
sin escribir datos. Un fallo, timeout, error de script o ausencia del resultado
final hace fallar el comando. `--godot` permite elegir el ejecutable y `--timeout` el
límite de segundos por escena. Las pruebas headless omiten la captura PNG, no las
aserciones. La modalidad visual requiere un entorno gráfico y guarda PNGs en el
directorio de usuario aislado de cada suite; deben revisarse aparte. El resultado
headless no certifica renderizado, voz audible ni un dispositivo real.

## Letra y botones

`tests/ui/readable_text_test.tscn` vigila las reglas visuales de `DESIGN.md` (secciones 4 y 6) en
todas las pantallas, los avisos, los diálogos y los retos, y revisa los tamaños escritos en el
código. Entra en la batería y en GitHub; ejecútala en cada cambio de interfaz, textos o retos:

```sh
python3 tools/run_qa.py --suite readable_text_test
```

Una pantalla nueva de `GameFlow` la hace fallar hasta agregarla en `_check_screens()`; los avisos
nuevos se agregan a mano en `_check_overlays()`.

## Recorrido completo

`tests/journey/` juega la expedición real de principio a fin, una vez en cada modo:

```sh
python3 tools/run_qa.py --journey
python3 tools/run_qa.py --journey --suite recorrido_facil_test
```

**Solo se ejecuta cuando Allan pide expresamente el recorrido completo.** Sin `--journey`, el runner
lo deja fuera, igual que el workflow `Godot QA` y el skill `fix`.

En GitHub, cada push a una rama `journey/…` juega los dos modos a la vez
(`full-journey.yml`); el resultado y los registros quedan en la pestaña *Actions*. No publica
nada. La rama debe contener ese archivo:

```sh
git push origin HEAD:journey/name
```

Cada recorrido dura unos 8 minutos. Va de la configuración inicial al mensaje de la Carta Sellada,
resuelve los 75 retos tocando la pantalla y termina con «Borrar avance». La primera vez que sale
cada formato prueba también el error, la ayuda, el reinicio, la pausa y el audio. `ButtonCoverage`
falla si algún botón que apareció quedó sin tocar; dentro de un reto cuenta el tipo de botón por
formato, no cada opción. Para no esperar, la prueba adelanta el reloj cuando agota la arena y vuelve
a abrir las pantallas que salen una sola vez para tocar sus otras salidas. Las soluciones de cada
formato están en `tests/exercise_player.gd`, que comparte con las pruebas de contenido: un formato
nuevo se añade ahí.

## Fallos conocidos

Un fallo registrado que aún no se corrige se comprueba con `_check_known("M07", …)`: aparece como
`KNOWN` en el resumen sin hacer fallar la batería. Al corregirlo, la prueba falla hasta cambiar esa
llamada por `_check()`; así queda vigilado. Los códigos son los de `docs/SEGUIMIENTO_QA.md` (rama
`qa/audit`); además: `VOZ`, una voz que ya no dice el texto actual; `LICENCIAS`, música sin licencia
anotada; `BORDE`, toques perdidos en el borde de un botón que se encoge.

## Pruebas nocturnas

`nocturna.yml` las ejecuta cada noche sobre `main`, y también a mano (*Actions → Pruebas nocturnas*) o
al subir una rama `qa/nightly-…`. Si algo falla abre un issue, y lo cierra cuando todo vuelve a pasar.
No entran en la batería normal; para ejecutarlas aquí:

| Prueba | Qué busca | Comando |
|---|---|---|
| «Niño inquieto» | Bloqueos, retos saltados y avance perdido con toques al azar (7 min por modo) | `python3 tools/run_qa.py --group nightly --suite restless_easy_test --seed 7` |
| Memoria | Nodos, objetos o memoria que crecen al abrir y cerrar todo | `python3 tools/run_qa.py --group nightly --suite memory_growth_test` |
| Estabilidad | Pruebas que fallan de vez en cuando | `python3 tools/run_qa.py --suite theme_test --repeat 10` |
| PWA | Jugar, seguir sin conexión y actualizar desde la versión publicada | ver abajo |
| Capturas | Cambios en 20 pantallas y 17 formatos, en 5 tamaños | `python3 tools/run_qa.py --group visual --visual` y `python3 tools/comparar_capturas.py` |

La semilla de cada noche es el número de la ejecución. Repite las mismas decisiones, no los mismos
milisegundos: un fallo que dependa del ritmo puede necesitar varios intentos.

**PWA.** Exporta la PWA, graba los toques y elige navegador (`chromium`, `firefox` o `webkit`, el motor
de Safari, que no equivale a un iPhone):

```sh
python3 tools/run_qa.py --group web
cd tools/web && npm ci && npx playwright install webkit && cd ../..
node tools/web/probar_pwa.mjs webkit
```

**Capturas aprobadas.** Mientras `tests/visual/aprobadas/` esté vacía solo se arma el informe. Para
aprobarlas, descarga `capturas-originales` de la ejecución, míralas y usa
`python3 tools/comparar_capturas.py --carpeta DIR --aprobar`. Deben salir de GitHub: cada equipo
dibuja las letras un poco distinto. Allan decide qué se aprueba.

El workflow `Godot QA` ejecuta la misma regresión en main, las ramas `qa/**` y `fix/**`, y los pull requests.
