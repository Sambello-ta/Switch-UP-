# Rendimiento y presupuesto de recursos

## Hechos medidos

- Configuración de render: `gl_compatibility`, `canvas_items`; lienzo lógico 1280×720.
- Inventario de texturas: 310 PNG, aproximadamente 129.4 MiB de archivos en disco; además un ICO y siete WAV cortos.
- Mayores archivos identificados en el muestreo: factory sheet ~3.29 MiB; panorama ITSX ~3.21 MiB; panorama industrial ~2.8 MiB; spritesheet de servidores ~2.59 MiB; avispa ~2.32 MiB.
- En el HUD de preguntas se redujo la reconstrucción periódica de texto a 10 Hz; eventos de interacción actualizan el estado inmediatamente.

Los tamaños anteriores son bytes comprimidos en disco. No son memoria residente: la decodificación de PNG puede ocupar varias veces ese tamaño y el uso depende de importación, resolución y plataforma.

## No medido

No se capturaron FPS, frame time, memoria GPU/RAM, carga de CPU ni consumo de una exportación. No se declara un objetivo de rendimiento cumplido. Para obtener cifras útiles, ejecutar cada nivel en el dispositivo objetivo, calentar el juego, medir una ruta repetible con profiler de Godot y reportar mediana y percentil 95, además del backend y resolución.

## Mejoras aplicadas y siguientes pasos

- Se evita rehacer texto del HUD continuamente; señales/cambios de estado actualizan la UI al momento.
- Las preguntas se cargan una vez en el autoload y se entregan como copias ligeras.
- Próxima medición: revisar instancias activas de enemigos/partículas, evitar nodos y temporizadores innecesarios, verificar filtrado/importación nearest en todas las texturas y medir memoria en builds web/móvil. No se deben reducir texturas originales sin medir el impacto visual.
