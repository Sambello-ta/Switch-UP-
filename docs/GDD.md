# Documento de diseño — SWITCH-UP ITSX: Protocolo Zero

## Ficha

- Género: plataformas 2D de acción, exploración y preguntas educativas.
- Plataforma en desarrollo: Windows x64 con Godot 4.7.2; renderer GL Compatibility; 1280×720.
- Público: estudiantes y público general interesado en tecnología, mantenimiento y trabajo en equipo.
- Objetivo: recorrer las áreas del campus, resolver reparaciones mediante retos, evitar peligros y detener la ejecución errónea de Protocolo Zero.

## Bucle de juego

Explorar un escenario lateral → escoger al personaje útil → superar plataformas/escaleras/enemigos → interactuar con estaciones y responder preguntas aleatorias → desbloquear la salida → conservar el progreso y avanzar.

## Protagonistas

Lobo: desplazamiento veloz y paso agachado; ingeniera: salto, escalada y acceso de software; técnico: reparación y resistencia. El cambio conserva el estado del jugador; el cambio de avatar no debe servir como curación.

## Contenido y progreso

Nueve capítulos con estaciones por rol, preguntas centrales (20 por nivel) y desbloqueo local vía GameManager. Los capítulos 7–9 reutilizan escenarios y enemigos existentes; el capítulo 9 adapta el guardián robótico. Las nuevas colisiones requieren prueba manual.

## Victoria/derrota

Victoria de capítulo: reparar objetivos y alcanzar la salida habilitada. Derrota temporal: perder resistencia o caer en un peligro; reaparición rápida en checkpoint. Victoria global: reparar las consolas de cierre, derrotar al guardián y completar el nivel 9.

## Dirección visual

Pixel art de instalaciones ITSX, paleta azul noche/cian y acentos ámbar. Mantener nearest filtering, panoramas originales, colisiones diferenciadas de decoración y efectos breves. No agrandar sprites pequeños para fingir un jefe terminado.
