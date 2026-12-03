# Recursos y pendientes de producción

## Comprobaciones

- El inventario completo de imágenes y audio está en `docs/INVENTARIO_RECURSOS.csv`; su resumen y criterios están en `docs/INVENTARIO_RECURSOS.md`.
- Se conservaron las fuentes originales; los recortes y efectos generados quedan en carpetas de proyecto separadas.
- El proyecto ya contiene los recursos visuales requeridos por las escenas activas y no se detectaron rutas literales `res://` ausentes en el último análisis estático.
- Los siete WAV incluidos son efectos cortos generados localmente. No hay música de fondo original configurada.

## Pendientes conocidos

- El jefe final usa una hoja de araña robótica ya existente, con estados de combate propios; no se cuenta con arte exclusivo para NEXUS.
- Los recorridos de colisión de los nueve niveles pasan carga headless, pero requieren una última prueba jugable en la resolución objetivo con el overlay de colisiones, especialmente en saltos, bordes y escaleras.
- El preset `Web iPhone Demo` y las plantillas web sin hilos de Godot 4.7.2 ya están configurados; el paquete local está en `build/iphone_demo/`.
- Falta probar la exportación desde Safari en un iPhone y alojarla con HTTPS para entregar un enlace/QR. No se publicó ni compartió el proyecto.
- Los niveles ahora usan acciones de movimiento compatibles con teclado y botones táctiles; los botones táctiles aparecen en Web y dispositivos móviles. Falta validarlos físicamente en pantalla táctil.

Los resultados de verificación y sus límites están en `docs/REPORTE_PRUEBAS.md`.
