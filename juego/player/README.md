# Personaje de CapybaRUN

Las láminas PNG de `sprites/` tienen fondo transparente. Cada celda mide **224 × 190 px** y el punto de apoyo está en **(114, 171)** dentro de la celda. El personaje mira hacia la derecha. Los fotogramas se leen de izquierda a derecha.

| Lámina | Fotogramas | Uso |
| --- | ---: | --- |
| `carrera.png` | 8 | Ciclo de aproximadamente 0,33 s, con las cuatro patas desfasadas y un cabeceo suave. |
| `salto.png` | 6 | Del impulso al punto más alto. La altura la controla la física del juego. |
| `descenso.png` | 6 | Las patas se extienden hacia el suelo antes del aterrizaje. |
| `aterrizaje.png` | 4 | Compresión y recuperación en 0,18 s. En el juego, la pose recupera la fase de carrera que corresponda. |
| `golpe.png` | 8 | Retroceso y rebote de 0,52 s con ojos cerrados y boca abierta. |

El componente `capybara_rig.gd` reúne las piezas y anima sus pivotes. Recibe la posición de los pies, escala, perfil cosmético, estado, tiempo y velocidad vertical. Las patas traseras y delanteras tienen un dibujo cada una y se instancian dos veces, con pivotes y fases independientes. Los zapatos se mueven con su pata. Boca, ojos, brillo, pelo y sombrero siguen el pivote de la cabeza.

Para retocar una pieza, editá su SVG en `pieces/` y mantené el `viewBox="0 0 160 120"` para conservar su alineación. Los rellenos claros reciben el tono del perfil. El pelaje, sus detalles, el corte, la expresión, el color de ojos, el accesorio de cabeza, la ropa del torso y el calzado usan los campos de personalización del juego.

Las láminas muestran el perfil base. Para regenerarlas, abrí el proyecto en Godot para importar las piezas y ejecutá desde `juego/`:

```powershell
godot --headless --script res://player/export_sprites.gd
```
