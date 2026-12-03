# Diseño y progresión de niveles

| Nivel | Escenario | Capítulo y objetivo | Mecánica principal |
|---|---|---|---|
| 1 | Laboratorio ITSX | Restablecer los tableros y localizar el origen del apagón. | Tutorial de movimiento, roles, estaciones y peligro eléctrico. |
| 2 | Laboratorio de servidores | Recuperar sistemas aislados y componentes. | Terminales, enemigos y plataformas. |
| 3 | Azotea de telecomunicaciones | Reactivar generador, fusible y tres antenas. | Escaleras verticales, viento, enemigos y preguntas por antena. |
| 4 | Complejo industrial | Detener maquinaria automatizada. | Plataformas, peligros industriales y guardianes. |
| 5 | Cafetería del campus | Restaurar circuitos de servicio y enlazar la red. | Obstáculos y estaciones con cambio de rol. |
| 6 | Plaza central | Desconectar defensas antes de llegar al núcleo. | Recorrido largo, varias reparaciones y enemigos. |
| 7 | Fortaleza de seguridad | Reunir tres credenciales, vencer al guardián y abrir cuarentena. | Tres alturas, barrera láser, rutas por escaleras, monstruos del Nivel 1 y minijefe de cuatro impactos. |
| 8 | Laboratorio de cuarentena | Recuperar tres fragmentos, restablecer maquinaria y llegar a la salida. | Panorama propio, ascensores móviles, dos arcos eléctricos, rutas verticales y monstruos del Nivel 1. |
| 9 | Cámara central · NEXUS ZERO | Recuperar células, debilitar el escudo y detener el Protocolo Zero. | Cuatro etapas: componentes del lobo, generador del técnico, cortafuegos de la ingeniera y cinco pisotones en ventanas vulnerables. |

## Reglas comunes

- `GameManager.presentation_mode` se activa por defecto para la presentación: los nueve niveles existentes se pueden iniciar desde el mapa sin marcar progreso como completado. El control **PRESENTACIÓN: SÍ/NO** conserva la campaña lineal para otra partida.
- En modo campaña, completar un nivel desbloquea el siguiente; los niveles completados siguen disponibles para repetir.
- El Nivel 9 es el cierre de la campaña; al terminar abre un epílogo con resumen de progreso.
- Las preguntas se eligen aleatoriamente desde un banco de 120 entradas, con bolsa sin repetición hasta agotar el conjunto compatible.
- Los personajes son intercambiables en el nivel; cada uno conserva su especialidad de movilidad, escalada o reparación.
- Los enemigos de combate admiten derrota al caerles encima; el contacto lateral puede causar daño.

## Arte y límites de verificación

Los panoramas de Nivel 7, 8 y 9 son originales y miden 2172 × 724. El Nivel 7 usa la fortaleza azul/roja de seguridad; el 8, el laboratorio de cuarentena; el 9, la cámara de reactor. Las plataformas visibles/colliders se componen por separado y el elevador del Nivel 8 es móvil. NEXUS ZERO usa su hoja de 5 × 2 estados; su pieza visual individual también aparece en el HUD.

La verificación headless carga 15 escenas y el runner prueba el guardián, desbloqueo de salida, las cuatro etapas de NEXUS y cinco impactos. Esta verificación no equivale a jugar manualmente los nueve niveles ni a inspeccionar cada colisión con el overlay del editor.
