# Referencias visuales aprobadas

Prototipos HTML para consulta de diseño, **no escenas de Godot**. Abrir los archivos desde una copia local completa del repositorio. Usan los recursos de `assets/` y las fuentes locales mediante rutas relativas.

| Referencia | Alcance |
|---|---|
| [inicio.html](inicio.html) | Portada y navegación de inicio |
| [mapa.html](mapa.html) | Mapa general y estados |
| [nivel-1.html](nivel-1.html) | El Campamento Base |
| [trivia.html](trivia.html) | Primera referencia de reto |
| [trivias.html](trivias.html) | Diez primeros formatos de reto |
| [principales.html](principales.html) | Cuatro zonas restantes y recorrido principal |
| [recompensas.html](recompensas.html) | Once estados de recompensa, progreso y desenlace |
| [auxiliares.html](auxiliares.html) | Seis pantallas auxiliares aprobadas |

Los selectores de revisión, datos de ejemplo y estados simulados no forman parte de la interfaz final. Las pruebas HTML no certifican la implementación, persistencia ni exportación en Godot. Consultar [DESIGN.md](../../../DESIGN.md) para decisiones, colores, tipografías y criterios técnicos. Mantener los recursos existentes y sus licencias.

**Prevalecen `DESIGN.md` y el GDD.** Los prototipos conservan los términos de cuando se aprobaron: hoy «nivel» es «zona», «punto» es «desafío», y «ejercicio» o «trivia», «reto». También muestran partes reemplazadas: las pistas, la búsqueda y el cofre de `principales.html` y `recompensas.html` son ahora los Sellos de Valor y la Carta Sellada; los ganchos y textos dentro de las opciones ya no se usan, y solo aparecen 10 de los 21 formatos.
