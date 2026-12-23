# Pruebas QA

Con Godot 4.8 y Python 3 instalados, desde la raíz del repositorio:

```sh
python3 tools/run_qa.py
python3 tools/run_qa.py --suite progress_integrity_test --suite theme_test
python3 tools/run_qa.py --visual --suite theme_test
```

El runner importa una vez, descubre las escenas `*_test.tscn`, ejecuta como máximo tres
en paralelo (una si se solicita ventana), aísla los archivos de usuario y conserva los
logs en `build/qa/run-*/`. Un fallo, timeout, error de script o ausencia del resultado
final hace fallar el comando. `--godot` permite elegir el ejecutable y `--timeout` el
límite de segundos por escena. Las pruebas headless omiten la captura PNG, no las
aserciones. La modalidad visual requiere un entorno gráfico y guarda PNGs en el
directorio de usuario aislado de cada suite; deben revisarse aparte. El resultado
headless no certifica renderizado, voz audible ni un dispositivo real.

El workflow `Godot QA` ejecuta la misma regresión en las ramas QA/fix y PRs.
