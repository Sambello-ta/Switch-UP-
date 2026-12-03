# Manual técnico de mantenimiento

## Dependencias

- Godot Engine **4.7.2 stable**.
- Python 3 para los scripts de inventario y rutas.
- Pillow para leer dimensiones y modos de imagen (`py -3 -m pip install Pillow`).
- La plantilla Windows x86_64 de Godot 4.7.2 para exportar.

## Recorrido principal

```mermaid
flowchart LR
    BOOT[Presentación inicial] --> MM[Menú principal]
    MM --> IN[Prólogo]
    IN --> MAP[Mapa de campaña]
    MAP --> GM[GameManager: get_level_scene]
    GM --> L[Escena de nivel 1–9]
    L --> QB[QuestionBank: pregunta aleatoria]
    QB --> L
    L -->|complete_level| GM
    L9[Nivel 9 + guardián NEXUS] --> V[Epílogo / resumen]
    V --> MAP
```

El selector contiene la presentación (nombre, objetivo, miniatura y posición relativa) y `GameManager` es la autoridad sobre la ruta de escena y desbloqueos. El modo presentación está activo por defecto y ofrece los nueve capítulos sin marcarlos como completados; el selector conserva la opción para cambiar al desbloqueo lineal. Mantener los registros sincronizados al añadir niveles.

`project.godot` inicia en `scenes/menus/boot_splash.tscn`; esta carga el menú existente después del primer fotograma dibujado. La entrada usa `AnimationPlayer`, la salida usa un `Tween` y el texto de estado espera a que la escena del menú esté lista. La escena se carga tras mostrar la portada, sin dejar una carga en subhilo pendiente al cerrar; por eso la barra no inventa un porcentaje y llega a 100 % al terminar. La transición ocurre después de 3.8 segundos como mínimo y se puede omitir con Enter/Espacio cuando el menú ya se encuentra preparado. Cambiar de escena de regreso al menú no reinicia el prólogo de presentación.

La panorámica de la portada está en `assets/ui/startup/switch_up_splash.png`. El icono del proyecto/ventana está en `assets/branding/icono_switch_up.png`; el ICO de Windows para ejecutable y barra de tareas es `assets/branding/icono_switch_up.ico`, generado con `tools/create_windows_icon.py`.

## Datos persistentes

- `user://switch_up.cfg`: campaña, personaje seleccionado y opciones de audio/pantalla.
- `user://switch_up_previous_save.cfg`: copia generada solo cuando el jugador confirma iniciar una campaña nueva con progreso previo.
- Las estadísticas de cierre usan claves opcionales con valores predeterminados, por lo que un archivo antiguo sigue siendo válido.

Las pruebas automatizadas desactivan `GameManager.statistics_tracking_enabled` para no alterar el guardado real del usuario.

## Verificación local

Desde PowerShell, en la raíz del proyecto:

```powershell
$godot = Join-Path $env:TEMP 'switchupp-godot-4.7.2-check\Godot_v4.7.2-stable_win64_console.exe'
& $godot --headless --editor --path (Get-Location).Path --quit
& $godot --headless --path (Get-Location).Path --script res://tests/test_boot_splash.gd
& $godot --headless --path (Get-Location).Path --script res://tests/test_main_menu.gd
& $godot --headless --path (Get-Location).Path 'res://tests/test_runner.tscn'
py -3 tools/audit_resource_paths.py
py -3 tools/asset_inventory.py
```

Carga de escenas de usuario (añade cualquier nueva escena a la lista):

```powershell
$scenes = @('res://scenes/menus/main_menu.tscn','res://scenes/menus/level_selector.tscn','res://scenes/menus/story_intro.tscn','res://scenes/menus/victory.tscn') + (1..9 | ForEach-Object { "res://scenes/levels/level_$_.tscn" }) + @('res://scenes/levels/nexus_guardian.tscn','res://scenes/levels/nexus_zero.tscn')
foreach ($scene in $scenes) {
    & $godot --headless --path (Get-Location).Path --quit-after 3 $scene
    if ($LASTEXITCODE -ne 0) { throw "Falló la carga: $scene" }
}
```

## Exportación Windows

El preset `Windows Desktop` está en `export_presets.cfg`. Exporta primero como candidato y comprueba el arranque antes de sustituir la entrega:

```powershell
& $godot --headless --path (Get-Location).Path --export-release 'Windows Desktop' 'build/SWITCH-UP ITSX - Protocolo Zero - Candidato final.exe'
& '.\build\SWITCH-UP ITSX - Protocolo Zero - Candidato final.exe' --headless --quit-after 120
```

El preset empaqueta el PCK en el ejecutable x86_64. Define la versión 1.0.0, producto `SWITCH-UP ITSX: Protocolo Zero` e icono `assets/branding/icono_switch_up.ico`. Si el código de salida del candidato es 0, conserva el ejecutable anterior como `build/SWITCH-UP ITSX - Protocolo Zero - Respaldo AAAA-MM-DD.exe` antes de copiar el candidato a `build/SWITCH-UP ITSX - Protocolo Zero.exe`.

## Demo Web para iPhone

El preset `Web iPhone Demo` usa el renderer Compatibility y exportación de un solo hilo para ampliar la compatibilidad móvil. Godot 4.7.2 instala las plantillas web `web_nothreads_debug.zip` y `web_nothreads_release.zip`; la exportación generada está en `build/iphone_demo/`.

```powershell
New-Item -ItemType Directory -Force -Path 'build/iphone_demo' | Out-Null
& $godot --headless --path (Get-Location).Path --export-release 'Web iPhone Demo' 'build/iphone_demo/index.html'
```

Para abrirla en el iPhone, aloja el contenido de esa carpeta en un sitio HTTPS y abre `index.html` en Safari, preferentemente con el teléfono en horizontal. No abras el HTML directamente desde Archivos: WebAssembly necesita servirse desde un sitio web. Los botones táctiles se muestran automáticamente en el build Web. El paquete local ronda 171 MB; Safari debe descargarlo antes de iniciar. La exportación se generó en PC, pero todavía no se verificó con el iPhone físico.
