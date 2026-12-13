# Diseño técnico

**TEC-01.** Godot 4 con GDScript y SDK de Android. Evaluar Godot 4.4.1 con renderizador Compatibility como base candidata para el ejecutable autónomo de Windows 7. Godot retiró el soporte de Windows 7 a partir de 4.5 y la rama 4.4 dejó de recibir mantenimiento. Fijar la versión del editor, las plantillas y el SDK tras verificar las exportaciones. Mantener los recursos y scripts comunes y evaluar una exportación Android con una rama mantenida si 4.4.1 no satisface los requisitos de Play y AdMob. [Retiro de soporte de Windows 7](https://github.com/godotengine/godot/issues/107122) · [Política de versiones de Godot](https://github.com/godotengine/godot-docs/blob/master/about/release_policy.rst) El proyecto es 2D apaisado, con vista adaptable en Windows y pantalla completa en Android.

| Componente | Responsabilidad |
| --- | --- |
| Entrada y avatar | Mapear acciones de desplazamiento y salto a cada plataforma, limitar el avance horizontal y emitir contactos del avatar. Las asignaciones Android y Windows figuran en PAR-06. |
| Sesión | Mantener fases, reloj activo, velocidad, puntaje, contador lógico de acompañantes, invulnerabilidad y usos de reanimación. Aplicar rescate antes del daño para eventos simultáneos. |
| Manada | Representar hasta 20 acompañantes con una capa visual sin colisiones. El contador completo pertenece a la sesión. |
| Mapa y generador | Seleccionar ruta validada, mantener índice y tiempo del segmento, y cargar el perfil provincial. La transición del mapa es independiente del daño y del avatar. |
| Cuenta y perfiles | Mantener identidad local, perfiles, avatar confirmado y logros independientes con guardado local versionado y recuperación de valores originales. Configuración expone «Cuenta» y el restablecimiento. La cuenta por correo y la coordinación entre dispositivos pertenecen a una versión futura. |
| Audio | Canales de música y efectos con nivel y silencio separados. Gestionar bucles y cambios provinciales. |
| Recompensas | Exponer disponibilidad y resultado del anuncio. Solo una recompensa confirmada reanima y consume un uso. Usar Google AdMob con Google Mobile Ads para Android, como interpretación de «Google Ads» en el contexto de anuncios recompensados dentro de una app. Windows carece de interfaz de anuncio. [Anuncios recompensados de Google](https://developers.google.com/admob/android/rewarded) |

## Datos propuestos

- **Perfil:** ID, avatar, revisión y logros. Una entrada por prenda declara las ranuras ocupadas, los elementos desplazados y la cobertura visual.
- **Sesión:** fase, tiempo activo, puntaje de precisión interna, velocidad, acompañantes, ventana de invulnerabilidad, usos de anuncio y fuente de pausa.
- **Mapa:** IDs de jurisdicción, enlaces autorizados, rutas válidas por inicio, índice actual y estado del logro. Cada jurisdicción declara recursos visuales y sonoros, densidad de obstáculos y parámetros de terreno.
- **Ajustes:** nivel y silencio para música y efectos.

## Exportación y rendimiento

Entregar un APK de instalación local en Android y un instalador ejecutable `.exe` en Windows. Respetar un máximo de descarga de 4 GB. Para Google Play se prepara posteriormente un AAB firmado y se comprueban los límites específicos de la tienda. El instalador completo, incluido su arranque y ejecución del juego, debe verificarse en Windows 7. Una publicación futura en Steam tiene su propia matriz, dado que el cliente de Steam dejó de dar soporte a Windows 7. [Soporte de Steam para Windows 7](https://help.steampowered.com/es-419/faqs/view/4784-4F2B-1321-800A)

**TEC-02.** Sostener al menos 25 FPS en el Samsung Galaxy J7 SM-J700 con Android 7 Nougat. Verificar en el dispositivo la versión exacta y la ABI del sistema instalado. Evaluar `minSdk` 24 para Google Mobile Ads Next-Gen, cuyo mínimo documentado coincide con Android 7.0. Verificar el complemento y el funcionamiento del anuncio en ese equipo. [Requisitos de Google Mobile Ads Next-Gen](https://developers.google.com/admob/android/next-gen/quick-start) Medir en dispositivo físico durante juego activo, a velocidad máxima, con veinte acompañantes visibles y durante una transición provincial. Propuestas a validar: reutilizar objetos, limitar entidades activas, precargar el siguiente tramo y agrupar texturas. Como protocolo propuesto, registrar tiempos de cuadro y calcular FPS por ventanas de un segundo durante la prueba activa. Probar en el SM-J700 físico la misma compilación que combina Godot y anuncios antes de dar por válidos los 25 FPS y la compatibilidad.

## Secuencia de validación propuesta

1. Probar control, daño, puntaje y pausa en una pista de prueba con recursos provisionales.
2. Incorporar las cuatro provincias del prototipo y verificar rutas, cambios de terreno y rendimiento.
3. Verificar persistencia y restablecimiento local. Probar anuncios con unidades de prueba de AdMob en el J7 y verificar que Windows mantenga el flujo de fin sin anuncios.
4. Preparar instalaciones y verificar la ruta completa y el logro cuando se incorporen las 24 jurisdicciones.
