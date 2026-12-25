# Etapa 4 — Interfaz vectorial

24-12-2026. Continuación de la etapa 3C y de la [muestra del Oasis aprobada](prototypes/oasis-vectorial-aprobado.webp). Formas redondeadas, colores planos en 2–3 tonos, bordes cálidos, relieves cortos, fondo crema y papel. Prioridad: leer los textos y distinguir estados, sin recargar el arte.

| Familia | Implementación |
|---|---|
| Botones y tarjetas | Cinco variantes de cada una con planos y detalle discreto; mismos viewBox 280 × 64 y 280 × 72, resoluciones de importación 420 × 96 y 420 × 108. Paleta, texto separado y márgenes 9-slice intactos. |
| Cabecera y pie | Barras crema con filete cálido, botón de ícono redondeado, segmento de avance con brillo mínimo y nombres accesibles en acciones de cabecera. |
| Mapas | Marco fino fuera de la ilustración visible; tres medallones activos de 246 × 300 con estados distinguibles (número dinámico, check o candado), cintas y aro crema. Los dos SVG históricos se conservan. |
| Nivel | Sofía y Mateo reutilizan los WebP aprobados. Se dibujan detrás de los medallones en las esquinas inferiores sin nodos táctiles. Se escala u oculta si el rectángulo invade un control. No se recalibran anclas ni se cambia la relación de aspecto. |
| Retos | Paneles de consigna y escenario del tema, tarjetas de los cinco estados, símbolos redondos con borde y luz, panel de feedback con relieve. |
| Recompensa, cuaderno, puntuación y Carta Sellada | Base de pantallas de papel más clara, tarjetas con relieve, bandeja y frases con estados explícitos, mismos sellos/estrellas de 3C. |
| Diálogos y auxiliares | Nuevo panel de diálogo SVG 200 × 140 de nueve segmentos, reusado en avisos y estilo de diálogo predeterminado. Nombre del personaje mantiene su color dinámico. No cambia ritmo, audio, navegación ni acciones. |
| Portada | Se conservan logo, arte, animación y disposición funcional; adopta nueva familia de botones y acabado. El marco se quitó el 2026-12-25 porque dibujaba la silueta de un celular en pantallas anchas. |

Los 18 SVG son arte original vectorial realizado para el proyecto, no recursos descargados. Las rutas y archivos de importación anteriores permanecen; se añade únicamente el metadato del nuevo panel de diálogo. Sin cambios a datos de retos, reglas, controles de progreso, guardado o imágenes aprobadas.

## Validación

- Etapa 3C: Godot QA verde, run 51649203513.
- Godot 4.8: 18 texturas importadas y rasterizadas; inspección visual del conjunto de componentes y dimensiones operativas verificadas. Segunda importación sin errores; primera carga del tema en proyecto aislado se adelantó a la importación de dependencias.
- Cuatro tamaños de tablero (720 × 1000, 720 × 920, 720 × 740, 1200 × 1000), cinco juegos de anclas reales, controles de prueba 164 × 175: 40 guías visibles sin solape y coordenadas intactas. Instanciación de cabecera, pie, feedback y recuadro de recompensa: 0 fallos. Se añade a la suite real de flujo una comprobación geométrica de los guías contra los medallones.
- No equivale a validar todos los estados/pantallas en un dispositivo. Revisar la beta antes de la etapa 5; animaciones, transiciones, parpadeos, optimización y verificación final pendientes.

## Publicación

Rama beta separada, pipeline por push, Firebase temporal. No se modifica `main` ni la publicación oficial.
