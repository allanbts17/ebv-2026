---
name: publicar
description: Exporta el juego como PWA, comprueba que carga en un navegador, pide confirmación en un diálogo y lo publica en Firebase Hosting (ebv-2027.web.app) o en una dirección de prueba temporal para el celular; después verifica que quedó bien. Úsala siempre que Allan quiera publicar, desplegar, exportar o actualizar el juego en la web, subirlo a Firebase o probar en el celular la versión actual («publica el juego», «sube la versión nueva», «exporta a Firebase», «quiero probarlo en mi teléfono»), aunque no mencione la skill. No es para hacer commits ni push a GitHub.
---

# Publicar

Lleva la versión actual del juego a internet sin sorpresas. La dirección oficial la usan niños y maestros, así que solo se publica algo que carga bien y que Allan confirmó. Todo lo anterior a la confirmación es local.

Trabaja desde la raíz del repositorio. Detalles de la exportación en `docs/Exportacion_Web.md`. Si Allan solo pidió exportar, termina tras el paso 2 e indica la carpeta.

## 1. Revisar

```bash
git status --short; git log --oneline '@{upstream}..HEAD'; git log -5 --format='%h %ad %s' --date=iso
curl -sI https://ebv-2027.web.app/index.pck | grep -i last-modified
grep -n 'const DEBUG_OPTION' scripts/settings/game_settings.gd
firebase login:list
```

- **Cambios sin commit o sin subir:** no impiden publicar, pero dilo: esa versión no se podría reconstruir desde GitHub. Sugiere `/commit`.
- **`DEBUG_OPTION`:** en `true` es normal durante el desarrollo. No lo cambies por tu cuenta; muestra su estado en la confirmación. Si Allan dice que es la salida oficial, sigue antes el punto «Al compartir el juego» de `docs/PENDIENTES.md`.
- **Sin sesión de Firebase:** pide a Allan que ejecute `firebase login` en su terminal. No manejes sus credenciales.
- **Pruebas:** si el juego cambió y no se han pasado en esta conversación con el código actual, ejecútalas antes de exportar, en segundo plano (unos 3 minutos). Tres a la vez es el máximo de este proyecto:

```bash
export G="${GODOT:-$HOME/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe}"
one(){ n=$(basename "$1" .tscn); o=$(timeout 200 "$G" --path . "res://$1" 2>&1); echo "$n $(grep Resultado <<<"$o")"; grep -E 'FALLA|SCRIPT ERROR' <<<"$o" | head -5; }
export -f one; ls tests/*/*.tscn | xargs -P3 -I{} bash -c 'one {}'
```

Una falla aislada puede ser un toque perdido entre ventanas: repite esa prueba sola tres veces. Si vuelve a fallar, detente y explícalo. Una línea sin «Resultado» también es una falla.

## 2. Exportar y comprobar

Con PowerShell y un límite de 10 minutos:

```powershell
./tools/exportar_web.ps1 -Preset PWA
```

Exporta siempre, aunque `build/pwa` exista: puede ser de una versión anterior. Usa este script y no Godot directamente, porque limpia una caché que ya causó respuestas vacías en el juego publicado.

```bash
node .claude/skills/publicar/scripts/probar_exportacion.mjs build/pwa '<carpeta temporal>/exportacion.png'
```

Mira la captura: debe verse la portada completa. Comprueba que el juego arranca, no que todo funcione en un celular; no lo presentes como más que eso. Si algo falla, detente: no ofrezcas publicar una versión rota.

## 3. Confirmar

Resume en el chat qué cambia respecto a lo publicado (los commits posteriores a la fecha de `last-modified`, en palabras sencillas), el tamaño y los avisos del paso 1. Luego usa `AskUserQuestion`, con una pregunta que se entienda sola: incluye la dirección, los cambios principales, si el modo debug está visible y si hay cambios sin commit.

- **Publicar en la oficial**: reemplaza lo que ven todos en ebv-2027.web.app.
- **Dirección de prueba**: crea una dirección aparte que caduca en 7 días, para probar en el celular sin tocar la oficial. Quien tenga el enlace puede abrirla.
- **Cancelar**: no se sube nada.

Recomienda la dirección de prueba si hay algo que solo se comprueba en un celular; si Allan ya dijo cuál quiere, pon esa primera. Pregunta aunque haya pedido «publica»: al pedirlo aún no había visto los avisos ni el resultado de la exportación. Sin una confirmación explícita, no subas nada. Si el diálogo no está disponible, pregunta en el chat y termina el turno.

## 4. Subir y verificar

```bash
firebase deploy --only hosting --project ebv-2027                            # oficial
firebase hosting:channel:deploy prueba --expires 7d --project ebv-2027       # de prueba
```

El segundo imprime la dirección. No cambies de proyecto, de plan ni de reglas de Firebase. Si la subida falla, muestra el error; no la des por hecha.

```bash
node .claude/skills/publicar/scripts/verificar_publicacion.mjs <dirección>
```

Compara huellas sin descargar el juego. No lo abras en un navegador desde la dirección publicada salvo que haga falta: cada apertura nueva gasta unos 30 MB del límite diario. Si se sirve otra versión, espera unos segundos y repite una vez.

## 5. Informar

Da la dirección, qué incluye y el resultado de la verificación. Recuerda lo que aplique:

- **Para ver la versión nueva** en un dispositivo que ya tenía el juego: abrirlo con internet, cerrarlo por completo y volver a abrirlo con internet. La primera vez aún muestra la anterior.
- **La dirección de prueba** guarda su propio avance, separado del de la oficial.
- **Para volver atrás:** consola de Firebase → Hosting → historial de versiones → revertir.

Si se publicó en la oficial, añade una entrada breve en `docs/BITACORA.md` (fecha, commit, resultado de la verificación y pendientes). Queda sin commit; dilo.
