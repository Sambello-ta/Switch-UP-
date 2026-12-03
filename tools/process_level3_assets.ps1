$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = (Get-Location).Path
$source = Join-Path $root 'nivel uno'
$base = Join-Path $root 'assets/nivel3'
$folders = @(
  'originales','fondos','antenas','enemigos/drone','enemigos/lobo_robotico',
  'peligros/electricidad','plataformas','escaleras','decoraciones','generadores','objetos','efectos'
)
foreach($folder in $folders){New-Item -ItemType Directory -Force -Path (Join-Path $base $folder) | Out-Null}

function Remove-Checker([string]$inputPath,[string]$outputPath,[int]$minimum,[int]$tolerance){
  $bmp=[System.Drawing.Bitmap]::new($inputPath);$w=$bmp.Width;$h=$bmp.Height
  $argb=[System.Drawing.Bitmap]::new($w,$h,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $graphics=[System.Drawing.Graphics]::FromImage($argb);$graphics.DrawImage($bmp,0,0,$w,$h);$graphics.Dispose()
  $data=$argb.LockBits([System.Drawing.Rectangle]::new(0,0,$w,$h),[System.Drawing.Imaging.ImageLockMode]::ReadOnly,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $stride=[Math]::Abs($data.Stride);$bytes=[byte[]]::new($stride*$h)
  [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0,$bytes,0,$bytes.Length);$argb.UnlockBits($data)
  $key=[bool[]]::new($w*$h)
  for($y=0;$y -lt $h;$y++){for($x=0;$x -lt $w;$x++){
    $i=$y*$stride+$x*4;$b=[int]$bytes[$i];$g=[int]$bytes[$i+1];$r=[int]$bytes[$i+2];$a=[int]$bytes[$i+3]
    $min=[Math]::Min($r,[Math]::Min($g,$b));$max=[Math]::Max($r,[Math]::Max($g,$b))
    $key[$y*$w+$x]=($a -gt 0 -and $min -ge $minimum -and ($max-$min) -le $tolerance)
  }}
  $seen=[bool[]]::new($w*$h);$queue=[System.Collections.Generic.Queue[int]]::new()
  for($x=0;$x -lt $w;$x++){foreach($y in @([int]0,[int]($h-1))){$idx=$y*$w+$x;if($key[$idx] -and -not $seen[$idx]){$seen[$idx]=$true;$queue.Enqueue($idx)}}}
  for($y=0;$y -lt $h;$y++){foreach($x in @([int]0,[int]($w-1))){$idx=$y*$w+$x;if($key[$idx] -and -not $seen[$idx]){$seen[$idx]=$true;$queue.Enqueue($idx)}}}
  while($queue.Count -gt 0){$idx=$queue.Dequeue();$x=$idx%$w;$y=[int][Math]::Floor($idx/$w)
    if($x -gt 0){$n=$idx-1;if($key[$n] -and -not $seen[$n]){$seen[$n]=$true;$queue.Enqueue($n)}}
    if($x+1 -lt $w){$n=$idx+1;if($key[$n] -and -not $seen[$n]){$seen[$n]=$true;$queue.Enqueue($n)}}
    if($y -gt 0){$n=$idx-$w;if($key[$n] -and -not $seen[$n]){$seen[$n]=$true;$queue.Enqueue($n)}}
    if($y+1 -lt $h){$n=$idx+$w;if($key[$n] -and -not $seen[$n]){$seen[$n]=$true;$queue.Enqueue($n)}}
  }
  $dst=[System.Drawing.Bitmap]::new($w,$h,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $lock=$dst.LockBits([System.Drawing.Rectangle]::new(0,0,$w,$h),[System.Drawing.Imaging.ImageLockMode]::WriteOnly,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $outStride=[Math]::Abs($lock.Stride);$outBytes=[byte[]]::new($outStride*$h)
  for($y=0;$y -lt $h;$y++){for($x=0;$x -lt $w;$x++){$si=$y*$stride+$x*4;$di=$y*$outStride+$x*4
    $outBytes[$di]=$bytes[$si];$outBytes[$di+1]=$bytes[$si+1];$outBytes[$di+2]=$bytes[$si+2];$outBytes[$di+3]=[byte]$(if($seen[$y*$w+$x]){0}else{$bytes[$si+3]})
  }}
  [System.Runtime.InteropServices.Marshal]::Copy($outBytes,0,$lock.Scan0,$outBytes.Length);$dst.UnlockBits($lock)
  $dst.Save($outputPath,[System.Drawing.Imaging.ImageFormat]::Png)
  $dst.Dispose();$argb.Dispose();$bmp.Dispose()
  $removed=($seen | Where-Object {$_}).Count
  return "$($w)x$($h); fondo transparente=$removed"
}

function Copy-Original([string]$name){Copy-Item -LiteralPath (Join-Path $source $name) -Destination (Join-Path (Join-Path $base 'originales') $name) -Force}
function Crop-Png([string]$sourceImage,[string]$output,[int]$x,[int]$y,[int]$w,[int]$h){
  $image=[System.Drawing.Bitmap]::new($sourceImage)
  $piece=$image.Clone([System.Drawing.Rectangle]::new($x,$y,$w,$h),[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $piece.Save($output,[System.Drawing.Imaging.ImageFormat]::Png)
  $piece.Dispose();$image.Dispose()
}

$panorama='Azotea ciberpunk bajo la luna llena-1.png'
$antenna='Hoja de sprites de antenas satelitales retro-3.png'
$drone='Hoja de sprites de dron futurista-4.png'
$wolf='Sprites de Animación_ Lobo Cibernético-5.png'
$electric='Sprite Sheet de Electricidad Industrial-6.png'
foreach($name in @($panorama,$antenna,$drone,$wolf,$electric)){Copy-Original $name}
Copy-Item -LiteralPath (Join-Path $source $panorama) -Destination (Join-Path $base 'fondos/azotea_telecomunicaciones.png') -Force

$antennaOut=Join-Path $base 'antenas/antenas_sheet.png'
$droneOut=Join-Path $base 'enemigos/drone/drone_sheet.png'
$wolfOut=Join-Path $base 'enemigos/lobo_robotico/lobo_robotico_sheet.png'
$electricOut=Join-Path $base 'peligros/electricidad/descargas_sheet.png'
Write-Output ("Antenas: " + (Remove-Checker (Join-Path $source $antenna) $antennaOut 235 14))
Write-Output ("Dron: " + (Remove-Checker (Join-Path $source $drone) $droneOut 175 14))
Write-Output ("Lobo robótico: " + (Remove-Checker (Join-Path $source $wolf) $wolfOut 175 14))
Write-Output ("Electricidad: " + (Remove-Checker (Join-Path $source $electric) $electricOut 175 14))

# Antennas are a 3x2 sheet; boundaries handle the one-pixel remainder without fractional atlas regions.
$antennaXs=@(0,591,1182,1774);$antennaYs=@(0,443,887)
$antennaNames=@('desactivada','configurando','activada')
for($row=0;$row -lt 2;$row++){for($col=0;$col -lt 3;$col++){
  $stem=('antena_{0}_{1}.png' -f ($(if($row -eq 0){'frontal'}else{'perspectiva'}),$antennaNames[$col]))
  Crop-Png $antennaOut (Join-Path $base ('antenas/'+$stem)) $antennaXs[$col] $antennaYs[$row] ($antennaXs[$col+1]-$antennaXs[$col]) ($antennaYs[$row+1]-$antennaYs[$row])
}}

# Drone: 8 columns x 6 rows. Rounded row boundaries keep every crop on whole pixels.
$droneYs=@(0,171,341,512,683,853,1024)
$droneRows=@('vuelo_estatico','patrulla','alerta','ataque_reservado','dano_reservado','destruccion_reservada')
for($row=0;$row -lt 6;$row++){for($col=0;$col -lt 8;$col++){
  $name=('dron_{0}_{1:D2}.png' -f $droneRows[$row],($col+1))
  Crop-Png $droneOut (Join-Path $base ('enemigos/drone/'+$name)) ($col*192) $droneYs[$row] 192 ($droneYs[$row+1]-$droneYs[$row])
}}

# The cyber wolf has variable frame counts by row; preserve those counts instead of slicing empty cells as frames.
$wolfYs=@(0,146,293,439,585,731,878,1024)
$wolfRows=@('reposo','caminar','correr','alerta','ataque_reservado','dano_reservado','destruccion_reservada')
$wolfCounts=@(6,8,8,5,6,5,6)
for($row=0;$row -lt 7;$row++){for($col=0;$col -lt $wolfCounts[$row];$col++){
  $name=('lobo_{0}_{1:D2}.png' -f $wolfRows[$row],($col+1))
  Crop-Png $wolfOut (Join-Path $base ('enemigos/lobo_robotico/'+$name)) ($col*192) $wolfYs[$row] 192 ($wolfYs[$row+1]-$wolfYs[$row])
}}

# Electrical sheet: 8 columns x 4 rows, 192x256 per cell.
for($row=0;$row -lt 4;$row++){for($col=0;$col -lt 8;$col++){
  $type=@('barrera_horizontal_superior','barrera_horizontal_inferior','barrera_vertical','plataforma_electrificada')[$row]
  $name=('electricidad_{0}_{1:D2}.png' -f $type,($col+1))
  Crop-Png $electricOut (Join-Path $base ('peligros/electricidad/'+$name)) ($col*192) ($row*256) 192 256
}}

# Reuse individually processed factory/stair resources from Level 2 without moving their source files.
$factory=Join-Path $root 'assets/level_2/processed/factory_parts'
$reuse=@(
  @('platform_long.png','plataformas/pasarela_metalica.png'),
  @('platform_medium.png','plataformas/pasarela_corta.png'),
  @('support_frame.png','plataformas/soporte_estructural.png'),
  @('ladder_tall_left.png','escaleras/escalera_vertical.png'),
  @('cooling_fan.png','decoraciones/ventilador.png'),
  @('air_vent.png','decoraciones/conducto_ventilacion.png'),
  @('ventilation_grille.png','decoraciones/rejilla_ventilacion.png'),
  @('warning_electrical_unit.png','generadores/panel_generador.png'),
  @('server_cabinet_a.png','generadores/gabinete_industrial.png')
)
foreach($pair in $reuse){Copy-Item -LiteralPath (Join-Path $factory $pair[0]) -Destination (Join-Path $base $pair[1]) -Force}
Copy-Item -LiteralPath (Join-Path $root 'assets/level_2/processed/stairs_industrial.png') -Destination (Join-Path $base 'escaleras/escalera_industrial.png') -Force
Copy-Item -LiteralPath (Join-Path $root 'assets/level_2/processed/component_battery.png') -Destination (Join-Path $base 'objetos/bateria_fusible.png') -Force

@'
Nivel 3 · recursos procesados
Azotea panorámica: original 1672x941 px, conservada sin deformar.
Antenas: 1774x887, 3 columnas x 2 filas; límites por entero [0,591,1182,1774] x [0,443,887].
Dron: 1536x1024, 8 columnas x 6 filas; altura de fila ajustada entre 170 y 171 px.
Lobo robótico: 1536x1024, 8 columnas; filas con conteos 6,8,8,5,6,5,6.
Electricidad: 1536x1024, 8 columnas x 4 filas, celdas 192x256.
Se preservó el alfa original; el fondo casi neutro conectado a los bordes se volvió transparente donde venía integrado, conservando claros encerrados y contornos.
Las imágenes originales se copiaron intactas desde res://nivel uno/ a originales/.
'@ | Set-Content -Encoding UTF8 (Join-Path $base 'README.txt')
Write-Output "Recursos procesados y organizados en $base"
