# CapybaRUN

Prototipo jugable de carrera infinita en Godot 4.4.1. Los ejecutables están en `compilaciones/`. El proyecto se abre con `project.godot`. El código y las compilaciones están separados de las especificaciones.

## Pantalla y controles

- Windows: ventana horizontal redimensionable. A/D o flechas izquierda y derecha para moverte. W, flecha arriba o espacio para saltar. Mantené pulsada la tecla para saltar más alto. Esc o el botón de pausa detienen la partida.
- Android: pantalla completa en los dos sentidos horizontales. Joystick izquierdo para desplazarte. Tocá fuera del joystick y de los botones de interfaz para saltar. Mantené el toque para saltar más alto.

## Alcance del prototipo

Incluye perfiles y cosméticos locales, guardado, puntaje, acompañantes, obstáculos, cambios de terreno, 24 jurisdicciones sorteadas sin repetición y el logro «Coronado de Gloria». Los gráficos y bucles musicales son procedurales y sirven como arte provisional. El recorrido usa el respaldo aleatorio de la especificación. La integración de AdMob, el AAB de publicación y la publicación en tiendas quedan pendientes.

En Windows, `CapybaRUN.exe` es portátil y contiene los recursos. `CapybaRUN-Instalador.exe` instala el juego para el usuario de Windows y agrega un acceso en el menú Inicio. El APK local usa una clave de pruebas. La instalación y el rendimiento en el Samsung J7 SM-J700, y la ejecución en Windows 7 SP1 de 64 bits, requieren pruebas en dichos equipos.

La prueba automatizada pasó en el proyecto y en los recursos extraídos por Godot del ejecutable de Windows. Verificó la entrada, una transición provincial, la prioridad del rescate sobre el golpe, la pausa, el final y el logro. La firma del APK fue verificada. El control de aplicaciones de este entorno bloqueó la apertura directa del ejecutable nuevo.
