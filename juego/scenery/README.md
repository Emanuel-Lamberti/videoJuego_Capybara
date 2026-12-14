# Fondos provinciales

La carrera dibuja dos capas de fondo. El cielo es un recurso común que se repite lentamente. El paisaje reúne los elementos de cada jurisdicción en un único panorama. El camino se dibuja aparte a la velocidad del juego y coincide con la línea de colisión.

Cada carpeta de `panoramas/` contiene ocho PNG consecutivos de 1.024 × 864 px recortados de una sola ilustración continua de 8.192 × 864 px. El juego dibuja la ilustración con escala uniforme a lo largo de 4.096 unidades. Cada imagen se alinea con la línea del camino.

La vegetación, la orilla y el relieve se dibujan de punta a punta con los elementos de las láminas como referencia. Los ocho archivos se recortan después de montar la ilustración entera, para que Godot cargue texturas pequeñas sin repetir el terreno.

El paisaje avanza de acuerdo con el progreso de los 75 segundos de la provincia, con un ritmo más pausado al comienzo y cerca del final. Durante los primeros 3,2 segundos de la nueva provincia, los dos panoramas siguen corriendo y el nuevo aparece desde la derecha con un borde difuminado. El cielo y el camino siguen su desplazamiento. En Santa Fe, el Monumento a la Bandera se aproxima al centro de la vista a mitad del tramo y el muelle queda más adelante.

Los caminos ilustrados de `ground/` se asignan por jurisdicción en `regional_ground.gd`. Comparten la línea de colisión existente y su color y textura cambian con el paisaje durante la transición.

Para probar Santa Fe como primera provincia, ejecutá desde la raíz del proyecto:

```powershell
.\juego\compilaciones\CapybaRUN.exe -- --santa-fe
```
