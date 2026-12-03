# Inventario y revisión de recursos

El detalle por archivo está en [`INVENTARIO_RECURSOS.csv`](INVENTARIO_RECURSOS.csv). Se regenera con `py -3 tools/asset_inventory.py` y registra dimensiones, modo, alfa, clasificación y uso previsto.

## Conteo actualizado

- **451 recursos raster y audio:** 442 PNG, 2 ICO y 7 WAV.
- **444 imágenes/iconos:** 425 con canal alfa real y 19 sin transparencia alfa.
- Tipos registrados: 61 enemigos, 8 escaleras, 14 panoramas, 5 interfaz/identidad, 13 objetos/interacción, 39 peligros, 49 personajes, 255 tiles/decoración y 7 efectos de audio.
- Los efectos cortos de interfaz, salto, reparación, respuestas, daño y derrota son WAV mono PCM.

Las categorías se asignan por nombre y carpeta, por lo que sirven para localizar materiales y no reemplazan una revisión artística. El inventario cuenta algunos atlas y sus recortes como archivos individuales.

## Recursos de los niveles 7–9

Las fuentes generadas se conservan en `assets/level_7_9/generated/`; atlas y recortes derivados viven en `assets/level_7_9/processed/`. Dimensiones de panoramas verificadas: 2172 × 724 px cada uno. Plataformas, enemigo y atlas de animación se generaron con transparencia alfa. También se recortaron a una cuadrícula validada de 7 × 6 los monstruos originales del Nivel 1 para sus usos en los niveles 7 y 8.

| Fuente original generada | Dimensiones | Uso |
|---|---:|---|
| `Escenario Nivel 7.png` | 2172 × 724 | Fortaleza de seguridad |
| `Escenario Nivel 8.png` | 2172 × 724 | Laboratorio de cuarentena |
| `Escenario Nivel 9.png` | 2172 × 724 | Cámara del reactor / arena final |
| `Villano NEXUS.png` | 1312 × 1199 | Retrato/arte principal de NEXUS ZERO |
| `Animaciones NEXUS.png` | 1983 × 793 | Hoja 5 × 2 de estados de NEXUS |
| `Peligros NEXUS.png` | 1774 × 887 | Atlas de ataques y peligros finales |
| `Objetos Nivel Final.png` | 1536 × 1024 | Atlas de objetos de la arena |

## Otras dimensiones verificadas

| Recurso | Tamaño real | Uso |
|---|---:|---|
| `nivel uno/Laboratorio tecnológico ITSX en pixel art.png` | 2172 × 724 | Panorama Nivel 1 |
| `nivel uno/Laboratorio tecnológico pixelado.png` | 2079 × 756 | Panorama existente Nivel 8 |
| `assets/level_2/processed/level_2_panorama.png` | 2172 × 724 | Panorama Nivel 2 y prólogo |
| `assets/nivel3/fondos/azotea_telecomunicaciones.png` | 1672 × 941 | Panorama Nivel 3 |
| `assets/nivel4/fondo/fabrica_abandonada.png` | 2172 × 724 | Panorama Nivel 4 |
| `assets/level_6/campus_energy_plaza.png` | 1774 × 887 | Plaza del Nivel 6 |
| `assets/shared/ladder_itsx_vertical.png` | 190 × 759 | Escalera vertical compartida |

El CSV contiene los nombres exactos de las fuentes de personajes, sus dimensiones y la detección de alfa. Las esquinas opacas pueden señalar fondos verdes o blancos, pero no detectan todos los casos de fondo incrustado. Los archivos de origen no se sobrescriben.

## Presentación e identidad de la entrega

La portada de inicio está en `assets/ui/startup/switch_up_splash.png` (generada para el proyecto porque no se encontró la panorámica indicada entre los archivos disponibles). El icono entregado por el usuario se conserva como `assets/branding/icono_switch_up.png` (512 × 512, RGBA); `assets/branding/icono_switch_up.ico` contiene variantes de 16, 32, 48, 64, 128 y 256 px para Windows.

## Regenerar y auditar

```powershell
py -3 tools/asset_inventory.py
py -3 tools/audit_resource_paths.py
```
