# Auditoría técnica — SWITCH-UP ITSX

**Fecha:** 2 de diciembre de 2026 · **Motor detectado:** Godot 4.7.2 · **Estado:** correcciones de código y pruebas automatizadas realizadas; la exportación web está lista localmente, pero falta probarla en Safari/iPhone.

## Alcance

La primera auditoría encontró seis niveles; esta ampliación conserva esos seis y añade escenas jugables 7–9. Se revisaron configuración, autoloads, menú/selector, progresión, preguntas, personajes, combate, referencias de recursos y render. No hay metadatos `.git`, así que no se pudo inspeccionar un diff previo ni crear un commit.

## Hallazgos y resolución

| ID | Prioridad | Archivo / causa | Impacto | Corrección y estado |
|---|---|---|---|---|
| A-01 | P0 | `scripts/levels/role_quiz_level.gd`: tipo `Vector2d` inexistente. | La clase base no podía analizarse correctamente. | Se cambió a `Vector2`; carga limpia y pruebas headless pasan. Corregido. |
| A-02 | P2 | `scripts/levels/player.gd`: parámetro `sprinting` ocultaba la propiedad homónima. | Advertencia y ambigüedad al mantener el sprint. | Renombrado a `sprint_requested`; prueba de rol/personaje y escaneo limpios pasan. Corregido. |
| A-03 | P1 | Cada nivel guardaba preguntas locales, con selección repetitiva y respuesta ligada al índice visual. | Repetición y acoplamiento de contenido/UI. | Banco JSON central de 120 preguntas, IDs estables, validación y mazos sin reemplazo por conjunto de candidatos. Corregido y probado. |
| A-04 | P1 | Antenas de nivel 3 elegían preguntas localmente y barajaban opciones por índice. | Repeticiones entre intentos y respuestas frágiles al barajar. | Migradas a `QuestionBank`; el mismo intento conserva opciones y pregunta, respuesta por ID. Corregido y probado. |
| A-05 | P1 | Se invocaba `RandomNumberGenerator.shuffle()`, método que no está disponible en esta API. | Error al abrir una pregunta. | Barajado Fisher–Yates usando `RandomNumberGenerator` dentro del servicio central. Corregido y probado. |
| A-06 | P2 | HUD de objetivo se reconstruía con frecuencia desde `_process`. | Trabajo de UI repetido sin cambio de estado. | Limitado a refresco de 10 Hz y actualizaciones inmediatas cuando cambia el estado. Corregido; no equivale a benchmark FPS. |
| A-07 | P2 | No existían pruebas automatizadas ni auditoría reproducible de rutas. | Regresiones de contenido/progreso difíciles de detectar. | Añadidos runner headless, pruebas de juego y escáner de rutas. Corregido en el alcance cubierto. |
| A-08 | P2 | No existía `export_presets.cfg` ni estaban instaladas las plantillas de plataforma. | No se podía producir una build reproducible. | Añadido preset Windows x64 y preset Web sin hilos; instaladas las dos plantillas web oficiales 4.7.2 necesarias. Exportación web local completada. |
| A-09 | P2 | No hay `.git` en el directorio del proyecto. | No se pudieron comprobar cambios previos ni preparar commits. | Se conservaron archivos originales y el guardado existente; se documentan los cambios directamente. Sin cambio posible. |

## Sistemas y recursos

- `GameManager` mantiene el progreso local `user://switch_up.cfg`; completar un nivel desbloquea el siguiente. La migración infiere los niveles ya completados desde el progreso previo cuando no existe aún la lista nueva, sin borrar la partida.
- Los nueve niveles tienen escenas y el banco dispone de 20 preguntas por nivel; las preguntas existentes se reutilizan por tema en 7–9.
- El selector crea nueve nodos desde sus registros, comprueba existencia de escena antes de habilitar jugar y conserva el mapa original.
- La build Windows x64 actual es un artefacto remaster independiente y pasó un smoke test headless; el build anterior permanece intacto. No se ha hecho una partida completa de los nueve niveles.
- El barrido actualizado encontró 97 rutas literales `res://`; cero faltantes. Tres alternativas/plantillas condicionales se excluyen como rutas dinámicas.
- Inventario: 310 PNG (129.4 MiB), un ICO y siete WAV cortos. El tamaño en disco no equivale a memoria de GPU ni al consumo en ejecución.
- `MobileControls` registra acciones para movimiento, salto, escalada, sprint, interacción y acciones de nivel; genera botones táctiles en Web/móvil. Se conserva el teclado y el HUD del juego.

## Pendientes y límites de evidencia

Las pruebas headless verifican análisis/carga, datos, reglas y casos automatizados; no simulan un recorrido humano de principio a fin. La build se inspeccionó en ejecución: menú, mapa de campaña y una escena de nivel renderizaron correctamente. Tampoco se midió FPS, memoria en ejecución o latencia en GPU, ni se inspeccionó cada colisión con `Visible Collision Shapes` durante el juego. La exportación Web (sin hilos) se generó localmente, pero no se probó con Safari ni con pantalla táctil real; requiere alojamiento HTTPS para compartir un enlace estable.

## Fases

1. Inventario de proyecto y recursos: completado.
2. Corrección de parseo y advertencia de sprint: completado.
3. Banco central y preguntas aleatorias sin reemplazo: completado.
4. Pruebas automatizadas de preguntas, roles, combate, terminal L1 y antena L3: completado.
5. Auditoría de rutas y carga de escenas: completada mediante verificación headless; consultar reporte.
6. Exportación Windows Release y Web: completadas. El paquete Web pesa 171,003,836 bytes en `build/iphone_demo/`. Smoke tests headless pasan; prueba real en iPhone, hosting HTTPS, benchmark de rendimiento y recorrido manual integral siguen pendientes.
