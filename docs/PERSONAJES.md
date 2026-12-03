# Personajes

## Lobo trabajador

Función: movilidad y agilidad. Sprint superior y agacharse en pasos estrechos. La hoja tiene poses claras de caminar, correr, salto y reposo; algunas acciones ilustradas (cajas/terminal) no son ciclos locomotores.

## Ingeniera

Función: conocimiento de redes y software; salto alto, escalada rápida y tareas asignadas a su rol. La hoja contiene ciclos de caminar, una pose de carrera y gestos/terminales. Al sprint se usa el ciclo de caminar acelerado para evitar fotogramas de daño recortados como carrera.

## Técnico

Función: mantenimiento y resistencia; repara rápido y reduce daño según las reglas vigentes. Se usan dos poses limpias de carrera de su propia fila, sin sustituir su identidad por el sprite del lobo.

## Recortes y limitaciones

Las tres fuentes RGBA miden 1774×887, pero los dibujos están empaquetados con márgenes y anchos variables. No se les impone una cuadrícula uniforme. Vistas generadas desde los rectángulos de runtime: `docs/previews/contacto_lobo.png`, `contacto_ingeniera.png`, `contacto_tecnico.png`; correcciones: `fix_lobo.png`, `fix_ingeniera.png`, `fix_tecnico.png`. Saltar/caer usa poses de salto existentes; no hay evidencia de ciclos independientes de caída, daño, reparación para cada rol o destrucción de jefe.
