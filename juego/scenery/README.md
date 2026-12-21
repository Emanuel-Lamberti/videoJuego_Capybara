# Fondos provinciales

La carrera dibuja dos capas de fondo. El cielo es un recurso común que se repite lentamente. El paisaje reúne los elementos de cada jurisdicción en un único panorama. El camino se dibuja aparte a la velocidad del juego y coincide con la línea de colisión.

Cada carpeta de `panoramas/` contiene ocho PNG consecutivos de 1.024 × 864 px recortados de una sola ilustración continua de 8.192 × 864 px. El juego dibuja la ilustración con escala uniforme a lo largo de 4.096 unidades. Cada imagen se alinea con la línea del camino.

La vegetación, la orilla y el relieve se dibujan de punta a punta con los elementos de las láminas como referencia. Los ocho archivos se recortan después de montar la ilustración entera, para que Godot cargue texturas pequeñas sin repetir el terreno.

Al retocar una unión, se trabaja sobre ambas orillas del corte como una sola imagen. Los retoques de las uniones ya están incorporados en los PNG que comparten Windows y Android.

El renderizado refuerza el contraste local en los ocho tramos de cada panorama. La intensidad depende del contraste de cada borde y se conserva durante las transiciones entre provincias.

El paisaje avanza según la distancia recorrida en cada provincia, con un ritmo más pausado al comienzo y cerca del final. Al inicio del siguiente tramo, los dos panoramas siguen corriendo y el nuevo aparece desde la derecha con un borde difuminado. El cielo y el camino siguen su desplazamiento. En Santa Fe, el Monumento a la Bandera se aproxima al centro de la vista a mitad del tramo y el muelle queda más adelante.

Los caminos ilustrados de `ground/` se asignan por jurisdicción en `regional_ground.gd`. Comparten la línea de colisión existente y su color y textura cambian con el paisaje durante la transición.
