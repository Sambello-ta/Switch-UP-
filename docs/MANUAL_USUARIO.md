# Manual de usuario

## Ejecutar

En Windows de 64 bits, abrir [`build/SWITCH-UP ITSX - Protocolo Zero.exe`](../build/SWITCH-UP%20ITSX%20-%20Protocolo%20Zero.exe). El proyecto editable se abre desde `project.godot` con Godot 4.7.2.

Al arrancar aparece una presentación de aproximadamente cuatro segundos y luego se abre el menú principal. Cuando el menú ya está listo, Enter o Espacio permite omitir el tiempo restante. Al volver al menú durante la partida, la presentación no vuelve a mostrarse.

## Menú

- **Nueva partida:** inicia el prólogo. Si hay una campaña, pide confirmación y ofrece respaldarla antes de reiniciarla.
- **Continuar:** abre el mapa en el frente de progreso desbloqueado; solo se activa con avance guardado.
- **Seleccionar nivel:** abre el mapa ITSX. El modo presentación está activo al entregar y deja disponibles los nueve nodos sin marcarlos como completados; el botón del mapa permite volver al desbloqueo progresivo. Los niveles completados conservan su indicador. Ratón o teclado permiten navegar.
- **Controles, Opciones, Créditos y Salir:** abren sus paneles respectivos. Volumen y modo de pantalla se guardan localmente.

Los créditos incluyen a Samantha Bello Franco, Edson Efrain Ramirez Sanchez, Guillermo Diaz Bonilla y Aldo Antonio Soto Torres.

## Controles durante los niveles

| Acción | Teclas |
|---|---|
| Moverse | A/D o flechas izquierda/derecha |
| Saltar | Espacio, W o flecha arriba |
| Escalar | W/S o flechas arriba/abajo junto a la escalera |
| Interactuar con estaciones | E |
| Cambiar personaje | 1/2/3 o Q |
| Correr | Shift |
| Agacharse (lobo) | S o flecha abajo |
| Reiniciar nivel | R |
| Pausa / salir | Esc; desde pausa está disponible la vuelta al selector |
| Derrotar enemigos | Saltar y caer sobre el enemigo |

Las indicaciones visibles en el HUD del nivel tienen prioridad si una escena usa controles contextuales distintos. Responde correctamente las preguntas para completar estaciones. Si fallas, el reto queda abierto para volverlo a intentar.

## Progreso guardado

El progreso se almacena en `user://switch_up.cfg`. Los niveles completados se pueden volver a jugar y completar un capítulo desbloquea el siguiente. Al iniciar una campaña nueva con avance existente, el juego solicita confirmación y, si aceptas, copia la partida previa en `user://switch_up_previous_save.cfg` antes de reiniciar.
