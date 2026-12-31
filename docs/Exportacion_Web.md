# Exportación Web y PWA

| Versión | Carpeta | Para qué |
|---|---|---|
| **Web** | `build/web/` | Página normal. Necesita conexión cada vez que se abre. |
| **PWA** | `build/pwa/` | Se abre igual en el navegador y además se puede instalar y jugar sin conexión. |

## Generarlas

Una sola vez por PC: instalar las plantillas de Godot 4.8 (editor → *Editor → Administrar plantillas de exportación*).

```powershell
./tools/exportar_web.ps1                      # las dos
./tools/exportar_web.ps1 -Preset PWA -Servir  # solo PWA y la abre en http://localhost:8060
```

Si Godot está en otra carpeta: `-Godot "C:\ruta\Godot_console.exe"`. `-Servir` necesita Python. También se puede exportar desde el editor (*Proyecto → Exportar*), pero el script limpia la caché de conversión y revisa un error que solo se nota en el juego exportado.

`build/` no se guarda en git. No abras `index.html` con doble clic: el navegador lo bloquea; usa `-Servir` o publícalo.

## Publicar

La PWA está en **https://ebv-2027.web.app** (Firebase Hosting, proyecto `ebv-2027`, nombre visible «ebv-2026»; el identificador `ebv-2026` ya estaba ocupado). La configuración está en `firebase.json` y `.firebaserc`. Con Claude Code, `/publicar` exporta, comprueba, pide confirmación, sube y verifica; también ofrece una dirección de prueba temporal para el celular. A mano:

```powershell
./tools/exportar_web.ps1 -Preset PWA
firebase deploy --only hosting
```

Cada dispositivo nuevo descarga unos 28 MB (21 de datos y 7 del motor), y cada versión publicada obliga a bajar otra vez los datos. El [plan gratuito](https://firebase.google.com/pricing) limita la descarga a 360 MB diarios, es decir, unos 12 dispositivos nuevos al día. Revisa el consumo en la consola y decide el plan de pago por uso antes del evento.

En otro alojamiento: sube todo el contenido de la carpeta, con **HTTPS** y compresión para `.wasm`.

### Desde GitHub

Al subir una rama, GitHub Actions exporta la PWA y la publica, sin ejecutar pruebas ni pedir confirmación:

| Rama | Workflow | Destino |
|---|---|---|
| `beta/…` | `publicar-beta.yml` | Dirección temporal propia de la rama; caduca a los 7 días del último push. El enlace aparece en el resumen de la ejecución (pestaña *Actions*). |
| `release/…` | `publicar-release.yml` | **Oficial**, https://ebv-2027.web.app. |

La rama debe contener estos archivos. Ambos usan el secreto `FIREBASE_SERVICE_ACCOUNT` del repositorio (*Settings → Secrets and variables → Actions*): el JSON completo de la clave de una cuenta de servicio de `ebv-2027` con permiso para Firebase Hosting. Nunca se guarda en git.

## Instalar y usar sin conexión

1. Abrir la dirección con internet y esperar a que aparezca la portada. Ya queda guardado.
2. Android (Chrome): menú → *Instalar aplicación*. iPhone/iPad (Safari): *Compartir → Agregar a inicio*, y abrirla una vez desde el icono con internet.

El avance se guarda en cada dispositivo y navegador; borrar los datos del sitio lo elimina.

**Al publicar una versión nueva**, cada dispositivo debe abrir el juego con internet, cerrarlo por completo y **volver a abrirlo con internet**. La primera apertura todavía muestra la versión anterior; la segunda descarga la nueva. No publiques cambios justo antes de una actividad sin conexión.

## Piezas

- `export_presets.cfg`: perfiles «Web» y «PWA», sin hilos. Excluyen pruebas, documentación, expedición de prueba, laboratorios y las imágenes de `assets/branding/` que el juego no usa. Para exportar con laboratorios hay que quitar `scenes/lab`, `data/lab` y `assets/lab` de `exclude_filter`.
- `web/pagina-juego.html`: pantalla de carga, con el porcentaje de la descarga y después «Abriendo el mapa…» mientras arranca el motor. En la PWA guarda el motor y los datos desde la primera visita (Godot lo hace en la segunda).
- `web/sin-conexion.html`: aviso si se abre sin conexión antes de completar la descarga.
- `web/icono-*.png`, `assets/branding/icono.png`, `assets/branding/pantalla-carga-web.png`: iconos con el Arca y logo de portada. Este último es una copia de `pantalla-carga.png` reducida a 256 colores; el script la repone como `index.png` porque Godot la vuelve a guardar más pesada.

## Peso y arranque

- **Límite:** la descarga de un dispositivo nuevo, comprimida, no pasa de 32 MB (`MAX_DOWNLOAD_MB` en `tools/web/probar_pwa.mjs`); lo comprueban las pruebas nocturnas.
- **Imágenes:** se importan con pérdida (`compress/mode=1`, calidad 0,9 las grandes). Solo las máscaras de agua van sin pérdida. Una imagen nueva importada con los valores por defecto pesa unas seis veces más.
- **Audio:** cantos y música en Vorbis de calidad 3; voces en mono, 32 kHz y calidad 1. `tools/generar_voces.py` y `tools/generar_trivias.py` ya las guardan así.
- **Arranque:** solo se carga lo que muestra la portada. Los retos (`PointData.exercise_paths`), los mapas de zona (`LevelData.background_path`) y las pantallas (`GameFlow._instantiate`) se cargan al abrirlos. Un `preload` de una imagen grande en un script del juego la devuelve al arranque, aunque su pantalla no se abra.
