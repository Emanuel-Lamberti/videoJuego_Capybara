Q-01: Si se recibe un golpe con acompañantes, se pierden todos los capybaras, el capybara original se vuelve invulnerable por aproximadamente 2 segundos. En caso de que el capybara reciba un golpe con 0 acompañantes, la partida se termina.

Q-02: Es un juego 2D lateral. Se juega verticalmente. El carpincho tendrá la capacidad de moverse horizontalmente (pero no a más de 2/3 de la pantalla para permitir cierto tiempo de reacción a los obstáculos) y podrá saltar. Cuando se clickea saltar, el carpincho se eleva hasta una altura mínima, pero si se mantiene el botón, el carpincho sigue elevando su altura hasta llegar a un máximo, en donde deja de subir y comienza el efecto de caída vertical. No hay salto doble en este entregable. 
No hay botón para agacharse.
Solo existe un único carril horizontal.

Q-03: El bono es aditivo, por cada acompañante se suma un 10%. Se conserva hasta que el carpincho recibe un golpe. El tope de acompañantes visibles será de 20, de ahí en adelante seguirá sumando multiplicadores pero no se mostrarán en pantalla

Q-04: En este escenario, se recibe al acompañante, luego se recibe el daño (perdiendo a todos los acompañantes) y el cambio de provincia se realiza sobre el mapa, no sobre el carpincho, son dos acciones en paralelo.

Q-05: Los 75 segundos se cuentan desde que se activa el control y se excluyen las pausas o segundos planos, solo cuentan mientras el carpincho está efectivamente corriendo y moverse en la pantalla de forma horizontal no afecta ni al tiempo ni al puntaje (porque de ser así un usuario podría moverse infinitamente de izquierda a derecha y sumar puntos, y este exploit no sería justo).

Q-06: La provincia inicial es aleatoria. Al entrar en cada provincia se muestra un cartel grande que dice el nombre de la provincia con cierta temática (hoy no es visible pero se registrará dentro del estilo visual del juego). El recorrido estará conectado de una provincia a la próxima cercana, se debe de aplicar teoría de grafos para poder comenzar desde una provincia y buscar la forma de recorrer todas sin repetir ninguna y pasando solo una vez por cada una por recorrido. Se le llama recorrido a el pasaje de provincia a provincia hasta llegar a recorrer las 24 + CABA. Una vez que se completaron todas las provincias + CABA, el recorrido se repite (completar todas las provincias + CABA en el mismo recorrido / run, desbloquea el logro "Coronado de Gloria", que sería el equivalente a haber terminado el juego, pero no se termina ahí sino que se repite infinitamente).

Q-07: En estos segundos iniciales el carril debe estar libre de peligros y el carpincho es invulnerable mientras el usuario no tenga control del mismo. Una vez que comienza a correr, se deben generar obstáculos desde la parte derecha, fuera de la pantalla para dar tiempo de reacción al usuario.

Q-08: Por defecto, la expresión debe ser neutral, pelaje  marrón y sin cosméticos. Los cosméticos actuales están pendientes de definición pero puedes incluir una remera negra y blanca lisas, una camiseta de Argentina, un sombrero fedora, un sombrero hawaiano, una gorra de la selección Argentina, mocasines negros, marrones, zapatillas blancas deportivas, zapatillas negras deportivas y pelaje de diversos colores (Rojo, azul, negro, blanco, marron en sus diferentes matices, violeta, etc.). Las prendas que ocupan varios espacios son configurables. Se debe determinar como atributo de qué otras prendas se pisan si se  equipa dicha ropa.

Q-09: El perfil se guarda cuando la persona confirma el guardado de su avatar digital. Se guardan en la cuenta de forma tal que si se iniciara sesión desde otro dispositivo se conservaran los mismos. Se deben permitir tener varios perfiles de juegos con logros individuales por perfil. Se restaran valores por defecto si el guardado es ilegible o corrupto.

Q-10: Hay una pausa manual, un botón en la parte superior derecha de la pantalla. Bloquea el puntaje, los daños, los obstáculos, todo queda detenido en ese instante. Al ir a segundo plano, se pone en pausa automáticamente. El final muestra una pantalla de "Partida finalizada" con un botón para reintentar, ver un anuncio para una nueva vida (máximo 2 veces por partida, tiene  que haber jugado por más de 5 minutos) y uno de volver al menú principal.

Q-11: Los volumenes por defecto están al 100%, los atributos son: Musica, Efectos del juego. Ambos pueden silenciarse individualmente. Tanto perfil como configuración deben tener un botón arriba a la izquierda que sea una flecha de retorno que redirijirá al menú original. Se debe confirmar para salir de una partida actual.

Q-12: No hay daño por caída. El terreno que se genera puede tener ondulaciones, las cuales no generan daño. Pero se puede generar terreno el cual esté más elevado que el suelo anterior, obligando al capybara a saltarlo para no recibir daño. En caso de no saltar y chocar con este terreno verticalmente elevado, el capybara recibirá el daño, perderá multiplicadores, los carpinchos "saldrán despedidos de él" y se volverá inmune al daño hasta que el usuario recupere el control. Esto sucede de la siguiente forma: Luego de haber recibido el daño, el capybara se desplazará hacia la izquierda hasta chocar con el borde de la pantalla, donde saldrá despedido hacia el terreno elevado y  continuará corriendo, con unos 2 segundos de invulnerabilidad para que el usuario pueda retomar el control y reaccione. Los animales se programarán como obstáculos (si no son carpinchos). Los acompañantes una vez rescatados se posicionaran alrededor del capybara, como una "manada" de capybaras. Esto no debe ser bloqueante para la visión. Deben ocupar como mucho, la mitad del tamaño original del capybara adelante de él y detrás de él. Se puede superponer o poner por detras del capybara para simular efecto 3D de que están corriendo como manada. No deben ser tan bloqueantes para el juego. Cuando el capybara salta, los demás también saltan con él (puedes agregar un delay de milésimas de segundos para los acompañantes para que no parezca que saltan todos en una línea recta vertical al mismo tiempo. Esto le da naturalidad al salto en "manada"). Los acompañantes no tienen hitbox, solo se pierden cuando el carpincho original recibe daño.

Q-13: El prototipo puede contar con las provincias: Santa Fe, Buenos Aires, Neuquen y Cordoba. Con estas 4 ya se tiene un buen primer prototipo. El estilo de arte debe ser principalmente animado, con trazo grueso. El tipo de música debe ser autóctona de argentina, en lo posible, gamificada en loop. Las provincias cambian la generación de los obstáculos y terrenos (provincias pampeanas son más llanas, por lo que tienen más obstáculos generados, las montañosas tendrán más terreno cambiante, pero menos obstáculos para balancear). A medida que pasa el tiempo, el carpincho aumentará su velocidad, incrementando la cantidad de puntos que gana de forma pasiva en el juego, y haciendo que los obstáculos tengan menos tiempo de reacción (hasta un límite, el mínimo necesario para que el usuario pueda reaccionar a apretar un botón cuando ve un obstáculo y no sea un pico de dificultad lo suficientemente alto como para que sea mecánicamente imposible reaccionar a los obstáculos).

Q-14: El entregable debe poder ser instalable en Windows y poder pasarlo para abrirse en un celular de forma local. 

Q-15: Los cuadros por segundo deben ser mínimo 25FPS. Debe ser para celulares de gama baja, orientado a la optimización y que pese poco. No se tienen versiones de Godot ya instaladas
---
R-01: Confirmo 23 provincias + CABA. El logro se otorga al completar los 75 segundos en cada jurisdicción en un solo recorrido. El recorrido puede sortearse  aleatoriamente en caso de no tener un mapa de grafos que permita recorrer ordenadamente sin repetir.

R-02: Durante el  proceso de rebote, sigue avanzando el reloj y el puntaje. Una nueva vida conserva todo el mapa y puntajes salvo multiplicadores. Todo el resto, se mantiene. El carpincho reaparece en la estructura (sea la altura que sea) a 1/3 de la pantalla. Es invulnerable por 2 segundos.

R-03: Por cada 75 segundos, la velocidad aumenta un 2.5%. Tiene un tope cuanddo se llega a la ultima de las jurisdicciones y completa el recorrido. El capybara puede saltar hasta 3/4 de la altura vertical del dispositivo.  El jugador debe tener como mínimo 1 segundo de reacción en la dificultad más alta. 

R-04: El inicio de sesion por  ahora será por dispositivo. Más adelante será con cuenta de Email. No se deben poder tener dos cuentas iguales en dos dispositivos distintos (pero esto, no aplica a el entregable de inicio de sesión local. Solo cuando efectivamente existan cuentas por Email). Desde la configuración se puede acceder a un botón llamado "Cuenta" en el que se podrá gestionar a futuro cambiar el mail y contraseña, así como resetear datos o borrar la cuenta. Actualmente para esta versión solo se pueden resetear los datos originales.

R-05: Para Android debe reconocer apretar la pantalla en cualquier lado como saltar y debe tener un joystick del lado izquierdo para moverse de izquierda a derecha. En computadora, existen compatibilidades de teclas:
Saltar: W, Flecha Arriba, Espacio
Moverse a la izquierda: A, Flecha izquierda
Moverse a la derecha: D, Flecha derecha.
No se incluye mando en el entregable.

R-06: El proveedor de anuncios será Google Ads, el por defecto de Google. Si el anuncio falla o se cancela vuelve a la pantalla de finalización y permite reintentar para ver otro anuncio. En windows no se tienen las opciones para ver anuncios.

R-07: la versión de teléfono más baja debe ser un Samsung J7. Tamaño máximo de descarga: 4gb. El instalador de windows no tiene un formato, debe ser ejecutable en .exe. 
---
S-01: SM-J700 , Android 7 Nugat
S-02: Se aplica el 2.5% a la velocidad vigente, y la tasa de puntaje crece en proporcion a la velocidad. Confirmo los criterios.
S-03: La versión minima de windows es 7. Restablecer datos borra logros y cosmeticos del perfil seleccionado