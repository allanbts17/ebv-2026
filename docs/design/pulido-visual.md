# Pulido visual: portada, papel continuo y mapas extendidos

Base: `02c3b03540710c6b204712c94984ba022c0563bc` de main. No cambia contenido de trivia, reglas, progreso, datos de expedición ni posiciones de marcadores.

## Arte y procedencia
- `assets/branding/logo-portada.webp`: adaptación gráfica generada a partir de la marca EBV 26 V2 facilitada por Allan; conserva el título y Arca de la Alianza, con oro/ocre/chocolate y contorno crema. WebP alfa, sin las siluetas gris azuladas bajo el Arca. El antiguo logo permanece intacto.
- La portada instancia los mismos `mateo_rig.tscn` y `sofia_rig.tscn` de los diálogos; usa el lema como texto editable con Baloo 2 sobre una cinta decorativa de oro suave con extremos plegados, no interactiva y escalable.
- `assets/mapa/extensiones/mapa-*.webp`: seis paisajes de ampliación generativa (1536 × 1024; WebP) a partir de los seis mapas existentes. Cada textura generada es una referencia de fondo: **su centro nunca sustituye al mapa aprobado**. Los seis originales (756 × 1344) permanecen byte a byte intactos, sin escalado no uniforme ni recorte, igual que los retratos de los personajes.
- `map_extension.gdshader`: pinta sólo el área exterior al mapa; empalme corto de reflejo de borde con transición al paisaje decorativo, y caída gradual de alfa a papel crema. No coloca elementos de juego y no recibe entrada.
- `paper_backdrop.gd`: extiende visualmente el fondo, las bandas de cabecera y pie; portada y mapas aprovechan el paisaje lateral incluso fuera de la columna. Se conserva la columna interactiva de 720 unidades y el formato vertical.

## Composición y verificación
- Portada: proporciones de arte preservadas, layout centrado adaptable a móviles altos, CTA y foco de teclado.
- Retos compactos: centra grupos de opciones, palabras y secuencias sin cambiar su interacción. Cuaderno centra resumen; las pantallas de recompensa, opciones y carta reparten el espacio entre bloques según el espacio disponible y conservan scroll.
- `tests/ui/visual_polish_test.tscn`: 134 verificaciones de los seis fondos, relación de aspecto, anclajes, capa decorativa y entrada, en cuatro tamaños. Recorrido original de juego actualizado a los rigs modulares, incluyendo prueba de animación y parpadeo.
- Capturas de referencia en seis tamaños: 390×844, 540×960, 768×1024, 1366×768, 1920×1080 y 844×390; render de Godot 4.8 GL Compatibility. Pruebas locales no certifican navegador/PWA, dispositivos físicos, rendimiento móvil ni audio audible.
- El desvanecimiento es intencional; pequeñas diferencias entre formas del original y del paisaje añadido pueden apreciarse en la transición. Una futura UI horizontal de controles no forma parte de este cambio.
