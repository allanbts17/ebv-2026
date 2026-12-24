---
name: fix
description: Integra en main las ramas que corrigen hallazgos, errores o issues (qa/…, fix/…, bugfix/…, hotfix/… y similares; nunca qa/audit, que solo guarda informes, ni ramas de funciones nuevas). Busca las ramas, comprueba por su contenido que sean arreglos y sigan siendo válidos para el proyecto actual, las fusiona en orden en una copia aparte, resuelve los conflictos, pasa las pruebas, pide confirmación y sube main. Úsala siempre que Allan quiera integrar, fusionar, mergear o revisar fixes, correcciones o ramas de QA o de la auditoría («integra los fixes», «mergea las ramas de qa», «¿qué correcciones faltan por integrar?»), aunque no mencione la skill. No es para corregir hallazgos desde cero, hacer una auditoría, integrar funciones nuevas, subir cambios propios sin commit ni publicar el juego.
---

# Fix

Lleva a `main` las correcciones que se hicieron en otras ramas, casi siempre a partir de la auditoría. Esas ramas nacen de un `main` que después siguió avanzando: que git las fusione sin conflicto no demuestra que sigan siendo correctas. El trabajo es comprobarlo.

Todo ocurre en una copia de trabajo aparte y nada llega a GitHub hasta que Allan confirme. Trata las ramas de origen como solo lectura: no les hagas commits, rebase ni push. Si Allan nombró una rama o un hallazgo, limítate a eso y a las ramas de las que dependa. Si solo preguntó qué falta, termina tras el paso 2.

## 1. Preparar

Desde la raíz del repositorio:

```bash
git fetch --prune origin; git status -sb; git worktree list
bash .claude/skills/fix/scripts/ramas.sh
git show origin/qa/audit:docs/SEGUIMIENTO_QA.md
```

`ramas.sh` no modifica nada. Separa las candidatas, cuyo nombre indica una corrección, de las demás ramas sin integrar. De cada candidata muestra sus commits propios, qué otras ramas contiene, los conflictos con `main` y los archivos que cambiaron en ambos lados. El seguimiento tiene, por hallazgo (H01, M02…), el estado y el **criterio de cierre**. Puede ir por detrás de `main`: compara con el código, no solo con la tabla.

Detente y explica la situación si:

- **Hay cambios sin commit.** No entran en la integración y pueden impedir actualizar el `main` local al final; con `docs/BITACORA.md` pasa siempre, porque el paso 5 la edita. Sugiere `/commit` y espera. No uses `stash` ni descartes nada.
- **`main` local y `origin/main` divergieron**, o hay un merge a medias.
- **No queda ninguna rama por integrar.**

Si `main` local solo tiene commits sin subir, puedes seguir desde él, pero avisa en la confirmación de que también se subirán.

## 2. Evaluar cada rama

**Primero, confirma que es un arreglo.** El nombre solo orienta; mandan los commits y el diff. Un arreglo hace que algo existente funcione como ya estaba previsto; una función nueva añade algo que el juego no ofrecía. Un refactor, una prueba o una validación cuentan como arreglo si resuelven un hallazgo.

- Una candidata que en realidad añade una función no se integra, aunque se llame `fix/…`. Si mezcla ambas cosas, es decisión de Allan.
- De las «otras ramas», abre solo las de nombre ambiguo. Si resulta ser un arreglo, trátala como candidata. Las `feat/…` y `exp/…` quedan fuera; si alguna contiene solo correcciones, menciónala sin integrarla.

Después lee el diff completo de cada una (`git diff main...origin/<rama>`) y responde. No todas tendrán un hallazgo de la auditoría: en ese caso, el criterio es el defecto que describen sus commits.


1. **¿Qué hallazgo corrige y sigue existiendo?** Busca el defecto en el `main` actual. Puede estar resuelto por otro camino, o el código puede ya no existir.
2. **¿Cumple el criterio de cierre?** Mira la causa, no solo el síntoma, y si trae una prueba.
3. **¿Contradice algo decidido después?** Contrasta con `docs/CLAUDE.md`, `docs/BITACORA.md`, `docs/PENDIENTES.md`, el GDD y `DESIGN.md`.
4. **¿Hace algo más que corregir?** Presta atención a los cambios en `data/`, textos bíblicos, `DEBUG_OPTION`, `project.godot`, `export_presets.cfg`, `firebase.json`, `.github/workflows/`, permisos, secretos y formato del avance guardado de los niños.
5. **¿Debilita las pruebas?** Una comprobación borrada o relajada necesita un motivo claro.
6. **¿Está terminada?** Mensajes como «WIP», o commits muy recientes de un trabajo a medias, indican que no.

Clasifica cada rama:

| Resultado | Qué hacer |
|---|---|
| **Integrar** | Válida y vigente. |
| **Ya integrada** | Sus cambios ya están en `main`, aunque sea con otros commits. Omitir. |
| **Obsoleta** | El hallazgo no aplica o el código cambió tanto que ya no sirve. Omitir y explicar. |
| **Decisión de Allan** | Cambia mecánicas, contenido, diseño o alcance, o contradice algo aprobado. No integrar sin preguntar. |
| **No es un arreglo** | Añade una función nueva. Omitir y mencionarla. |
| **Incompleta** | No cumple el criterio, falla o está a medias. Omitir y decir qué falta. |

**Orden.** Si una rama contiene a otra, va primero la contenida. Entre independientes, primero las pequeñas y las de pruebas, y al final los refactors, que son los que más chocan. Si una rama se omite, las que la contienen tampoco pueden fusionarse tal cual, porque la traerían consigo.

**Ramas que reúnen a otras** (como `qa/verify-all-fixes`). Integra antes sus componentes, una por una, para que el historial diga qué arregló cada cosa. Después mira qué le queda propio: puede ser un ajuste que solo existe ahí, un informe o nada. Un informe entra solo si algo que se integra lo enlaza o explica los arreglos; las auditorías se quedan en `qa/audit`. Sus soluciones de conflictos sirven de referencia, pero se hicieron contra un `main` anterior.

Muestra una tabla breve en el chat (rama, hallazgos, resultado y motivo) y sigue sin esperar respuesta con las que son claras.

## 3. Fusionar en una copia aparte

```bash
RAIZ=$(pwd); COPIA=<carpeta temporal de la sesión>/fix
git worktree add -b integrar-qa "$COPIA" main       # origin/main si el local está atrasado
[ -d .godot ] && cp -r .godot "$COPIA/"             # ahorra reimportar todos los recursos
bash .claude/skills/fix/scripts/probar.sh "$COPIA"  # estado de partida
```

Si `integrar-qa` o la carpeta ya existen, son de una ejecución anterior: mira qué contienen antes de reutilizarlos o quitarlos. Las pruebas de partida distinguen lo que ya fallaba de lo que rompe una rama. Tardan unos cuatro minutos: lánzalas en segundo plano y aprovecha para evaluar ramas y estudiar los conflictos, pero no fusiones hasta que terminen, porque usan esa misma copia.

Por cada rama, en orden:

```bash
git -C "$COPIA" merge --no-ff --no-commit origin/<rama>
# resolver, revisar y probar
git -C "$COPIA" commit -m "merge: integrar <rama> (M02–M04)"   # más las líneas de atribución de la sesión
```

`--no-commit` permite que los ajustes necesarios queden dentro del propio merge. Con un merge por rama, cualquiera se puede deshacer sola.

### Conflictos

Averigua qué quería cada lado (`git log --oneline -p <base>..main -- archivo`, y lo mismo con la rama) y conserva **ambas** intenciones. No resuelvas un archivo entero con `--ours` o `--theirs` sin haber comprobado que no se pierde nada.

- **Código movido.** Si la rama trasladó una función a otro archivo y `main` la modificó mientras tanto, lleva la modificación al lugar nuevo. Es la pérdida más fácil de pasar por alto: el archivo queda limpio y la función nueva desaparece.
- **`docs/BITACORA.md`.** Conserva las entradas de los dos lados en orden cronológico.
- **`.tscn` y `.tres`.** Comprueba los identificadores de recursos y nodos. Los `.uid` no se inventan: conserva el que usen las referencias.
- **Intenciones incompatibles.** Si escoger una cambia cómo se comporta el juego, es decisión de Allan: `git merge --abort`, pásala a esa categoría y sigue con las independientes.

### Problemas sin conflicto

Revisa el resultado aunque git no se queje, sobre todo los archivos que `ramas.sh` marca como cambiados en ambos lados:

- Funciones, señales o propiedades renombradas o eliminadas que el código nuevo de `main` aún usa. Búscalas con grep.
- Código nuevo de `main` que debería seguir la regla que introduce el arreglo; por ejemplo, un validador que ahora rechaza datos añadidos después.
- `git diff --check` y ningún marcador `<<<<<<<` olvidado.

## 4. Probar

Tras cada rama:

```bash
bash .claude/skills/fix/scripts/probar.sh "$COPIA" [filtro]
```

El script importa el proyecto, ejecuta las escenas de prueba de tres en tres, que es el máximo de este proyecto, y repite sola cada falla para separar un error real de un toque perdido entre ventanas. Con un filtro (`game/`, `pairing|choice`) solo pasa las coincidentes: basta con las relacionadas entre rama y rama, pero **al final ejecuta siempre todas**, porque dos arreglos correctos por separado pueden romperse juntos.

Si existe `tools/run_qa.py`, sirve para las pasadas intermedias: es más rápido y no abre ventanas. No sustituye la pasada final con `probar.sh`, que prueba con ventana real. No ejecutes los dos a la vez.

Comprueba también que el arreglo funciona: si la rama no trae una prueba que cubra el criterio de cierre, reproduce el defecto. Si un cambio afecta a lo que se ve, mira una captura.

Si algo falla y es un ajuste de integración claro, corrígelo dentro del merge. Si el arreglo en sí está mal, saca esa rama (`git merge --abort`, o rehacer la copia sin ella si ya tenía commit) y repórtala como incompleta. No relajes una prueba para que pase ni subas algo que falla.

## 5. Registrar

En la copia, añade a `docs/BITACORA.md` una entrada con la fecha, las ramas y hallazgos integrados, los conflictos y cómo se resolvieron, el resultado de las pruebas y lo omitido con su motivo. Actualiza `docs/PENDIENTES.md` y `docs/CLAUDE.md` solo si el arreglo cambia algo que dicen. Haz commit (`docs: registrar la integración de los arreglos de QA`).

No edites el seguimiento de `qa/audit`: la próxima auditoría cierra los hallazgos al verificarlos en `main`.

## 6. Confirmar

Resume en el chat, en palabras sencillas: qué se corrige, los conflictos resueltos y la decisión tomada en cada uno, el resultado de las pruebas y lo que queda fuera. Luego usa `AskUserQuestion`, con una pregunta que se entienda sola: incluye las ramas, las pruebas y los avisos.

- **Subir a main**: deja las ramas como están.
- **Subir y borrar las ramas integradas**: en `preview`, la lista exacta, que puede incluir las que ya estaban en `main` según `ramas.sh`. Nunca incluye `qa/audit`, `main` ni las omitidas.
- **Cancelar**: no se sube nada; la copia se conserva.

Si entra algún archivo de `.github/workflows/`, avisa de que se activará al subir y de qué hará.

Pregunta aunque Allan haya pedido «mergea»: al pedirlo no había visto los conflictos ni lo descartado. Si hay ramas en «Decisión de Allan», añádelas como preguntas aparte. Si acepta alguna, intégrala, prueba y confirma de nuevo. Si el diálogo no está disponible, pregunta en el chat y termina el turno.

## 7. Subir

```bash
git fetch origin && git merge-base --is-ancestor origin/main integrar-qa && echo listo
git merge --ff-only integrar-qa      # en la raíz, estando en main
git push origin main
```

Si `origin/main` avanzó, incorpóralo en la copia, vuelve a probar y dilo. Si la raíz está en otra rama, no la cambies: sube con `git push origin integrar-qa:main` y avisa de que el `main` local quedó atrás. Nunca uses `--force`.

Solo si Allan eligió borrar, y tras comprobar cada una:

```bash
git merge-base --is-ancestor origin/<rama> origin/main && git push origin --delete <rama>
```

Con el push terminado, limpia y actualiza la caché de Godot; sin eso, las clases nuevas pueden no encontrarse al abrir el juego:

```bash
git worktree remove --force "$COPIA" && git branch -d integrar-qa
bash .claude/skills/fix/scripts/probar.sh "$RAIZ" --solo-importar
```

`--force` hace falta porque la copia contiene la caché; antes comprueba con `git -C "$COPIA" status --short` que no quede trabajo sin commit.

## 8. Informar

Comprueba `git status -sb` y responde: ramas integradas con el hash de su merge y sus hallazgos, ramas omitidas y qué necesitan, y lo que solo puede verificarse en un celular. Recuerda que:

- La versión pública no cambia hasta usar `/publicar`.
- Los hallazgos se cerrarán en la próxima auditoría.
- Para deshacer un arreglo: `git revert -m 1 <hash del merge>`.
