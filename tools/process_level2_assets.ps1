$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = (Get-Location).Path
$source = Join-Path $root 'nivel uno'
$out = Join-Path $root 'assets/level_2/processed'
New-Item -ItemType Directory -Force -Path $out | Out-Null

function Remove-Checker([string]$inputPath, [string]$outputPath) {
    $bmp = [System.Drawing.Bitmap]::new($inputPath)
    $w = $bmp.Width; $h = $bmp.Height
    $data = $bmp.LockBits([System.Drawing.Rectangle]::new(0,0,$w,$h), [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $stride = [Math]::Abs($data.Stride); $bytes = [byte[]]::new($stride*$h)
    [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0,$bytes,0,$bytes.Length)
    $bmp.UnlockBits($data)
    $key = [bool[]]::new($w*$h)
    for($y=0;$y -lt $h;$y++){ for($x=0;$x -lt $w;$x++){
        $i=$y*$stride+$x*3; $b=[int]$bytes[$i]; $g=[int]$bytes[$i+1]; $r=[int]$bytes[$i+2]
        $key[$y*$w+$x]=([Math]::Min($r,[Math]::Min($g,$b)) -ge 178 -and [Math]::Max($r,[Math]::Max($g,$b))-[Math]::Min($r,[Math]::Min($g,$b)) -le 9)
    }}
    $seen=[bool[]]::new($w*$h); $queue=[System.Collections.Generic.Queue[int]]::new()
    for($x=0;$x -lt $w;$x++){ foreach($y in @([int]0,[int]($h-1))){ $idx=$y*$w+$x; if($key[$idx] -and -not $seen[$idx]){$seen[$idx]=$true;$queue.Enqueue($idx)} } }
    for($y=0;$y -lt $h;$y++){ foreach($x in @([int]0,[int]($w-1))){ $idx=$y*$w+$x; if($key[$idx] -and -not $seen[$idx]){$seen[$idx]=$true;$queue.Enqueue($idx)} } }
    while($queue.Count -gt 0){ $idx=$queue.Dequeue(); $x=$idx%$w; $y=[int][Math]::Floor($idx/$w)
        if($x -gt 0){$n=$idx-1;if($key[$n] -and -not $seen[$n]){$seen[$n]=$true;$queue.Enqueue($n)}}
        if($x+1 -lt $w){$n=$idx+1;if($key[$n] -and -not $seen[$n]){$seen[$n]=$true;$queue.Enqueue($n)}}
        if($y -gt 0){$n=$idx-$w;if($key[$n] -and -not $seen[$n]){$seen[$n]=$true;$queue.Enqueue($n)}}
        if($y+1 -lt $h){$n=$idx+$w;if($key[$n] -and -not $seen[$n]){$seen[$n]=$true;$queue.Enqueue($n)}}
    }
    $dst=[System.Drawing.Bitmap]::new($w,$h,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $lock=$dst.LockBits([System.Drawing.Rectangle]::new(0,0,$w,$h),[System.Drawing.Imaging.ImageLockMode]::WriteOnly,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $outBytes=[byte[]]::new([Math]::Abs($lock.Stride)*$h)
    for($y=0;$y -lt $h;$y++){for($x=0;$x -lt $w;$x++){
        $si=$y*$stride+$x*3; $di=$y*[Math]::Abs($lock.Stride)+$x*4
        $outBytes[$di]=$bytes[$si];$outBytes[$di+1]=$bytes[$si+1];$outBytes[$di+2]=$bytes[$si+2];$outBytes[$di+3]=[byte]$(if($seen[$y*$w+$x]){0}else{255})
    }}
    [System.Runtime.InteropServices.Marshal]::Copy($outBytes,0,$lock.Scan0,$outBytes.Length);$dst.UnlockBits($lock)
    $dst.Save($outputPath,[System.Drawing.Imaging.ImageFormat]::Png);$dst.Dispose();$bmp.Dispose()
    Write-Output ("{0} -> {1}x{2}; keyed edge pixels={3}" -f [IO.Path]::GetFileName($inputPath),$w,$h,($seen | Where-Object {$_}).Count)
}

function Crop([string]$path,[string]$name,[int]$x,[int]$y,[int]$w,[int]$h){
    $im=[System.Drawing.Bitmap]::new($path);$rect=[System.Drawing.Rectangle]::new($x,$y,$w,$h)
    $piece=$im.Clone($rect,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $piece.Save((Join-Path $out $name),[System.Drawing.Imaging.ImageFormat]::Png);$piece.Dispose();$im.Dispose()
}

$maps = @(
    @('Microchip, batería y placa pixel art-6.png','components.png'),
    @('Spritesheet de Araña Robótica Pixel Art-5.png','spider_sheet.png'),
    @('Hoja de sprites de avispa robótica-4.png','wasp_sheet.png'),
    @('Hoja de sprites de servidores pixel art-3.png','servers_sheet.png'),
    @('Spritesheet de Fábrica Futurista-2.png','factory_sheet.png')
)
foreach($pair in $maps){Remove-Checker (Join-Path $source $pair[0]) (Join-Path $out $pair[1])}
Copy-Item -LiteralPath (Join-Path $source 'Laboratorio de servidores industrial neón-1.png') -Destination (Join-Path $out 'level_2_panorama.png') -Force

# The components sheet is exactly 3 x 1 (724 px per cell).
Crop (Join-Path $out 'components.png') 'component_microchip.png' 0 0 724 724
Crop (Join-Path $out 'components.png') 'component_battery.png' 724 0 724 724
Crop (Join-Path $out 'components.png') 'component_board.png' 1448 0 724 724
# Original stair sheet is already RGBA. Crops preserve its alpha channel.
$stairs=Join-Path $source 'Escaleras y escalera industrial pixel art.png'
Copy-Item -LiteralPath $stairs -Destination (Join-Path $out 'stairs_original_sheet.png') -Force
Crop $stairs 'stairs_ladder.png' 20 40 365 810
Crop $stairs 'stairs_industrial.png' 975 80 690 770

# Robot rows/columns and server views are exact regular cells at the measured source dimensions.
foreach($sheet in @('spider_sheet','wasp_sheet')){
  $path=Join-Path $out ($sheet+'.png');$im=[System.Drawing.Bitmap]::new($path)
  $cw=[int]($im.Width/6);$ch=[int]($im.Height/4)
  for($row=0;$row -lt 4;$row++){for($col=0;$col -lt 6;$col++){
    Crop $path ('{0}_r{1}_c{2}.png' -f $sheet,($row+1),($col+1)) ($col*$cw) ($row*$ch) $cw $ch
  }};$im.Dispose()
}
$serverPath=Join-Path $out 'servers_sheet.png'
for($row=0;$row -lt 2;$row++){for($col=0;$col -lt 8;$col++){
  Crop $serverPath ('server_view{0}_frame{1}.png' -f ($row+1),($col+1)) ($col*192) ($row*512) 192 512
}}
Write-Output "Processed assets saved to $out"
