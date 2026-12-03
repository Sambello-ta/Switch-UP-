# Reporte de verificación

**Entorno:** Godot 4.7.2 stable, Windows x64, PowerShell y runner headless. **Fecha:** 2026-12-02.

| Revisión | Resultado | Alcance |
|---|---|---|
| Escaneo/importación del editor | Aprobado | `--headless --editor --path . --quit`, código 0; icono y portada importados correctamente. |
| Pantalla de presentación | Aprobado | `tests/test_boot_splash.gd`: transición natural al menú en menos de 5.25 s, omisión con Espacio cuando está listo y regreso al menú sin repetir la portada; sin errores ni avisos de recursos filtrados. |
| Menú, selector y créditos | Aprobado | `tests/test_main_menu.gd` comprueba los siete botones y sus señales, nombres de créditos, panel de controles, conexiones de opciones, los nueve nodos del mapa y sus nueve rutas existentes; no altera la partida guardada. |
| Runner funcional | Aprobado | 120 preguntas y 1,000 selecciones; flujos de Nivel 1 y 3; minijefe de cuatro golpes y salida bloqueada del Nivel 7; plataforma móvil del Nivel 8; cuatro etapas y cinco golpes válidos de NEXUS ZERO; colisión desactivada al derrotar enemigos. El mensaje final del runner quedó con sangría corregida y termina con código 0. |
| Rutas `res://` literales | Aprobado | 123 referencias; 0 archivos ausentes; 3 rutas dinámicas/condicionales reconocidas por el auditor. |
| Carga de escenas | Aprobado | 16 escenas cargadas individualmente: presentación, menús, prólogo, epílogo, niveles 1–9 y escenas de guardianes. Sin `WARNING`, `ERROR` ni errores de análisis en estas ejecuciones. |
| Controles táctiles | Aprobado en carga; pendiente en dispositivo | El autoload registra entradas táctiles y de teclado; se cargaron el Nivel 1, el Nivel 3 y el inicio desde Godot headless sin errores. No se pudo validar una pulsación física en Safari. |
| Exportación Windows x64 | Aprobado | `build/SWITCH-UP ITSX - Protocolo Zero.exe`, 239,970,904 bytes. PCK integrado (sin sidecar), x86_64, versión/producto 1.0.0; el EXE independiente pasó `--headless --quit-after 450`, código 0. SHA-256: `5DE3D2F22887BB35EB3B0DE23F1310BA8ECCDA87D0473896B98DFA3343FBC215`. La versión anterior (236,739,896 bytes) se conserva como `build/SWITCH-UP ITSX - Protocolo Zero - Respaldo pre-portada 2026-12-02.exe`; se conserva también el respaldo más antiguo. |
| Exportación Web para iPhone | Aprobado local | Preset `Web iPhone Demo`, plantilla single-thread y renderer Compatibility; paquete en `build/iphone_demo/` (171,003,836 bytes). No se publicó en HTTPS y no se ha probado en el iPhone 13. |
| Ejecución visual en Godot | Parcial | Se abrió el juego en modo depuración y el menú existente mostró el icono y sus botones. La secuencia completa del splash se verificó con su prueba automatizada; no se archivó captura de esa animación. |
| Partida manual completa / calibración de colisiones | Pendiente | No se completaron los nueve niveles manualmente ni se verificó cada salto, escalera y colisión con el overlay de Godot. Las pruebas automatizadas prueban reglas concretas, no sustituyen ese recorrido. |
| Perfil de rendimiento a 60 FPS | Pendiente | No se tomó una medición en hardware con perfilador; no se afirma una tasa de FPS. |
| Audio audible en hardware | Pendiente | La prueba confirma que los controles de volumen están conectados; no se validaron dispositivos ni mezcla mediante escucha manual. El test funcional silencia efectos para evitar reproducción activa. |
| Dependencia de red | Sin dependencia detectada en el proyecto | La búsqueda de escenas y scripts no encontró clientes HTTP, sockets ni conexiones remotas y el PCK está integrado. No se desactivó el adaptador de red para una prueba aislada. |

Los ejecutables que incluyan `Candidato` en el nombre son artefactos de las comprobaciones; la entrega para distribuir es únicamente `build/SWITCH-UP ITSX - Protocolo Zero.exe`.

## Recursos generados y procesados

Se crearon escenarios panorámicos originales y diferenciados para los niveles 7, 8 y 9, plataformas transparentes por nivel, el arte de NEXUS ZERO y atlas para sus animaciones, peligros y objetos. Se conservaron las fuentes en `assets/level_7_9/generated/`; recortes y atlas están en `assets/level_7_9/processed/`. También se generaron recortes verificados de los dos monstruos originales del Nivel 1. El manifiesto `docs/INVENTARIO_RECURSOS.csv` registra dimensiones y canales alfa.

La panorámica solicitada para el splash no estaba entre los archivos del proyecto ni en las ubicaciones de recursos revisadas, por lo que se generó una imagen nueva para este propósito y se guardó en `assets/ui/startup/switch_up_splash.png`. El PNG de icono personalizado encontrado en Descargas se conserva bajo `assets/branding/`; el ICO transparente generado incluye seis tamaños. El inventario actual registra 451 recursos raster/audio.

## Comandos reproducibles

```powershell
$godot = Join-Path $env:TEMP 'switchupp-godot-4.7.2-check\Godot_v4.7.2-stable_win64_console.exe'
& $godot --headless --editor --path (Get-Location).Path --quit
& $godot --headless --path (Get-Location).Path --script res://tests/test_boot_splash.gd
& $godot --headless --path (Get-Location).Path --script res://tests/test_main_menu.gd
& $godot --headless --path (Get-Location).Path 'res://tests/test_runner.tscn'
py -3 tools/audit_resource_paths.py
py -3 tools/asset_inventory.py
```

La lista de escenas y el flujo de exportación están en `docs/MANUAL_TECNICO.md`. El runner desactiva solo los efectos de audio para evitar dejar reproducciones activas; no cambia las opciones persistentes del usuario. Las pruebas desactivan el seguimiento de estadísticas para no alterar el progreso guardado.
