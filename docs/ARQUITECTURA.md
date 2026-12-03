# Arquitectura

## Capas del proyecto

- `project.godot`: configuración del proyecto, rendering 2D y autoloads `GameManager`, `QuestionBank` y `AudioDirector`.
- `scripts/systems/game_manager.gd`: progreso de campaña, escenas registradas, selección de personaje, ajustes y guardado compatible en `user://switch_up.cfg`.
- `scripts/systems/question_bank.gd`: lectura y validación de `data/question_bank.json`, filtros por nivel/rol/categoría, bolsa aleatoria sin repetición dentro del ciclo y barajado de respuestas.
- `scripts/systems/audio_director.gd`: reproducción polifónica de efectos cortos; respeta el bus `Effects` y su volumen.
- `scripts/levels/role_quiz_level.gd`: base de los niveles de estaciones. Gestiona HUD, proximidad, preguntas, resultados, reinicio, pausa y finalización.
- `scripts/levels/player.gd`, `character_ability_rules.gd` y `stompable_enemy.gd`: movimiento del jugador, habilidades por personaje y combate mediante salto.
- `scripts/levels/level_7_9_enemy.gd` y `moving_platform.gd`: enemigos animados reutilizables y elevador con colisión unidireccional.
- `scripts/levels/nexus_zero.gd`: estados de ataque, telegráficos, etapas de misión, ventanas vulnerables y cinco impactos del jefe final.
- `scripts/levels/level_1.gd` … `level_9.gd`: composición y reglas específicas de campaña; Nivel 7 controla el minijefe y la salida, Nivel 8 el código fragmentado y el Nivel 9 la secuencia final.
- `scripts/menus/`: entrada, secuencia narrativa, mapa de campaña y epílogo. `campaign_routes.gd` dibuja el trayecto entre nodos.
- `scenes/menus/` y `scenes/levels/`: escenas de interfaz y campaña; sprites, fondos y audio se mantienen como recursos externos importados por Godot.

## Flujo de pregunta y progreso

1. La escena solicita una pregunta a `QuestionBank` mediante nivel, categoría y rol.
2. El servicio entrega una copia de los datos y mezcla las opciones conservando sus IDs estables.
3. La interfaz compara el ID de la opción elegida con `correct_option_id`. Un error conserva la pregunta activa; un acierto marca la estación y actualiza estadísticas.
4. Cuando se cumple el objetivo, la escena llama a `GameManager.complete_level(n)`. El gestor persiste niveles completados y desbloquea el siguiente.
5. El Nivel 9 carga `nexus_zero.tscn`; recuperar dos células, resolver generador/cortafuegos y acertar cinco pisotones lleva a `victory.tscn`.

El modo presentación por defecto solo relaja el requisito de disponibilidad desde el mapa; no marca capítulos como completados ni requiere una nueva partida. El conmutador del selector conserva la progresión secuencial para la campaña.

## Guardado

El progreso, personaje y opciones se guardan en `user://switch_up.cfg`. Las estadísticas nuevas se agregan con valores predeterminados al leer un archivo anterior, sin cambiar la ubicación ni borrar las claves conocidas. El reinicio de campaña conserva opciones y rol; si el usuario lo confirma, primero copia el archivo actual a `user://switch_up_previous_save.cfg`.

## Audio

Los WAV de `assets/audio/` son efectos cortos generados localmente. `AudioDirector` carga las rutas durante `_ready`, distribuye sonidos entre seis `AudioStreamPlayer` y libera streams activos al detener la reproducción o salir del árbol. No hay pista musical original configurada.

## Extensión

Para añadir contenido, mantener alineados el registro de escenas de `GameManager`, el arreglo `LEVELS` del selector y las preguntas de `data/question_bank.json`. Cada nueva escena debe tener objetivo alcanzable, escena existente, transición de éxito y preguntas compatibles con sus combinaciones nivel/categoría/rol. Después ejecutar el escaneo del editor, el runner automatizado y las cargas headless descritas en `MANUAL_TECNICO.md`.
