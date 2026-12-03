# Historial de cambios

## 2026-12-02 · Presentación universitaria y paquete final

- Añadida `boot_splash.tscn` como escena inicial: arte panorámico generado para el proyecto, título/subtítulo, puntos ambientales, animación de entrada, barra que solo marca carga terminada, omisión con teclado y transición al menú existente.
- Conservado el diseño/funciones del menú principal. El panel de créditos muestra los cuatro integrantes solicitados y el icono de marca aparece junto al título.
- Incorporado el icono personalizado encontrado en Descargas (PNG RGBA 512 × 512); generado ICO transparente en seis tamaños y configurado en Godot y el preset Windows.
- Configurados el ejecutable Windows x64, PCK integrado y metadatos de producto/versión 1.0.0.
- Corregida la sangría inicial del script de Nivel 4 que impedía analizarlo. No se reconstruyeron los sistemas ni se añadieron niveles.
- Comprobados inicio/omisión del splash, conexiones del menú, créditos/opciones, nueve nodos y rutas del selector, runner de campaña, 16 escenas y 123 rutas literales de recursos.
- La partida manual completa y el perfil de rendimiento continúan pendientes; véase `REPORTE_PRUEBAS.md`.

## 2026-12-02 · Fortaleza, cuarentena y NEXUS ZERO

- Generados y añadidos tres panoramas originales de 2172 × 724 px, plataformas por nivel, arte propio de NEXUS ZERO y atlas de animaciones, objetos y peligros. Las fuentes se conservan separadas de los recortes procesados.
- Redistribuidos los niveles 7–9 con enemigos reutilizando correctamente los monstruos del Nivel 1, credenciales, fragmentos, generador, consola final, plataformas y checkpoint del jefe.
- Añadido un minijefe de cuatro impactos en el Nivel 7, elevador móvil en Nivel 8 y jefe NEXUS ZERO con cuatro etapas, ataques telegráficos y cinco impactos válidos.
- Activado por defecto el modo presentación de los nueve capítulos sin falsear progreso; se conserva la opción de campaña progresiva y no se cambió el archivo de guardado del usuario.
- Corregida la colisión de enemigos derrotados y la sangría del resultado del runner de pruebas.
- Runner aprobado (120 preguntas, 1,000 selecciones y flujos de Niveles 1, 3, 7, 8 y 9); 15 escenas cargadas sin advertencias; auditoría con 120 rutas literales y ninguna ausente.
- Exportado `build/SWITCH-UP ITSX - Protocolo Zero.exe` (236,739,896 bytes); candidata y entrega arrancaron en headless. Respaldo del ejecutable anterior: `build/SWITCH-UP ITSX - Protocolo Zero - Respaldo 2026-12-02.exe`.
- La partida manual completa, la revisión visual dentro de Godot y el perfil de FPS quedan pendientes; no se registran como pruebas aprobadas.

## 2026-12-01 · Remaster de campaña

- Rediseñado el menú de entrada con campaña, tarjetas de equipo recortadas de las hojas originales, controles, créditos, opciones y salida. La selección de audio y pantalla se mantiene conectada al guardado.
- Actualizado el prólogo a cinco páginas narrativas temporizadas y omitibles. Añadido un epílogo con resumen de estadísticas.
- Ampliado el cierre del Nivel 9: guardián de NEXUS con telegráfico de ataque, fases de misión, ventana de vulnerabilidad y tres impactos válidos por salto.
- Separada la panorámica de experimentación para el Nivel 8; ajustados estaciones y recorrido a sus dimensiones reales (2079 × 756 px).
- Añadidos efectos cortos de interfaz, salto, reparación, respuestas, daño y derrota. Se conserva el bus `Effects` existente.
- Extendido `GameManager` con estadísticas compatibles con el archivo de guardado anterior y opción segura de reinicio con copia explícita.
- Añadidas pruebas de pools compatibles para niveles 8–9 y flujo de jefe; corregida limpieza de referencias de combate y voces de audio.
- Actualizada documentación de arquitectura, niveles, historia, inventario, recursos, uso y pruebas. Generado inventario reproducible de 318 recursos.
- Exportado un ejecutable Release Windows x64 independiente del build anterior y comprobado su arranque headless.

## Cambios previos incorporados

- Mapa de campaña del campus con niveles 1–9, estados de progreso, rutas, navegación con ratón/teclado y panel narrativo.
- Niveles 7–9 y preguntas del banco ampliadas a nueve capítulos.
- Banco aleatorio de 120 preguntas, IDs estables, selección sin repetición antes de agotar ciclos y respuestas barajadas.
- Escaleras, enemigos pisables, estaciones y lógica de niveles reutilizable.
- Recursos originales conservados; recortes y procesados en carpetas separadas.

El respaldo completo del estado previo está en `../switch-upp_backup_2026-12-01`. El árbol de proyecto no tiene repositorio Git inicializado.
