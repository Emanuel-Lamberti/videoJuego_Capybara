# CapybaRUN · Especificaciones de producto y diseño técnico

**Estado:** v0.4 reevaluada con Q-01 a Q-15, R-01 a R-07 y S-01 a S-03. Las respuestas están incorporadas. La compatibilidad de los ejecutables debe comprobarse en Windows 7 y en el Galaxy J7 SM-J700.

CapybaRUN es un juego de plataformas de carrera infinita en el que un carpincho personalizable recorre paisajes argentinos. Android y Google Play son el objetivo obligatorio. Windows y Steam son un objetivo deseable. El motor especificado es Godot 4 con GDScript.

| Documento | Qué permite revisar |
| --- | --- |
| [Producto y navegación](producto.md) | Alcance, pantallas, perfil y configuración |
| [Partida](funcional/partida.md) | Inicio, puntaje, acompañantes, daño y fin |
| [Mapa y generación](funcional/mapa.md) | Tiempo por provincia, contenido y reglas de generación |
| [Catálogo de provincias](contenido/provincias.md) | Suelos, paisajes y referencias para arte y fauna |
| [Diseño técnico](tecnico/diseno.md) | Límites de componentes, datos, riesgos y exportación |
| [Validación](validacion/aceptacion.md) | Trazabilidad, pruebas y puertas de aprobación |
| [Respuestas de referencia](respuestas.md) | Respuestas Q, R y S aportadas por el usuario |
| [Registro de decisiones](preguntas.md) | Respuestas de seguimiento incorporadas y comprobaciones pendientes |

Los requisitos con ID incorporan las especificaciones originales y las respuestas Q-01 a Q-15. Las propuestas documentan decisiones de diseño para validar. Las referencias de seguimiento conservan la trazabilidad de las respuestas.

**Fuentes de origen.** `spec.md` define producto y navegación; `engine.md` define el motor; `player/player.md` define el avatar; `modules/partida.md` define las reglas de ejecución; `modules/mapa/provincias.md` aporta el catálogo visual. Las carpetas de arte y DER del original carecen de archivos, por lo que el estilo y el modelo técnico se tratan como propuestas. Las fuentes pertenecen al árbol original de OneDrive.
