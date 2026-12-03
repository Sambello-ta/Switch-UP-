$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root=(Get-Location).Path
$sheet=[System.Drawing.Bitmap]::new((Join-Path $root 'assets/level_2/processed/factory_sheet.png'))
$out=Join-Path $root 'assets/level_2/processed/factory_parts'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$items=@(
  @('platform_long',575,8,590,112),
  @('platform_medium',575,120,338,105),
  @('platform_short_a',928,120,106,96),
  @('platform_short_b',1034,120,138,96),
  @('ladder_tall_left',1190,8,112,322),
  @('ladder_short',1310,8,100,165),
  @('ladder_tall_right',1425,8,108,322),
  @('support_tower',8,346,138,149),
  @('support_column',148,346,104,146),
  @('support_frame',260,346,175,145),
  @('support_brace',450,346,275,145),
  @('hanging_platform',754,355,188,102),
  @('lift_platform',974,354,250,116),
  @('pipe_duct_elbows',10,525,640,135),
  @('pipe_duct_segments',8,663,936,72),
  @('pipe_verticals',1160,350,360,389),
  @('server_cabinets_and_fans',8,746,690,265),
  @('vent_panels_windows_lights',700,744,455,270),
  @('conduit_parts',1038,884,490,130),
  @('server_cabinet_a',10,748,112,248),
  @('server_cabinet_b',127,748,110,248),
  @('server_cabinet_c',245,748,111,248),
  @('server_cabinet_d',361,748,103,248),
  @('warning_electrical_unit',470,748,106,247),
  @('cooling_fan',678,748,133,114),
  @('ventilation_grille',824,748,145,114),
  @('air_vent',978,748,145,114),
  @('window_single',1134,748,177,116),
  @('window_double',1320,748,197,116),
  @('lamp_a',752,875,128,92),
  @('lamp_b',900,875,124,92),
  @('neon_lights',1044,880,302,62)
)
foreach($it in $items){
  $name=[string]$it[0];$x=[int]$it[1];$y=[int]$it[2];$w=[int]$it[3];$h=[int]$it[4]
  $piece=$sheet.Clone([System.Drawing.Rectangle]::new($x,$y,$w,$h),[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $piece.Save((Join-Path $out ($name+'.png')),[System.Drawing.Imaging.ImageFormat]::Png);$piece.Dispose()
}
$sheet.Dispose()
@'
factory_sheet.png 1536x1024 (irregular objects; see factory_parts crops)
spider_sheet.png 1536x1024 => 6x4, frame 256x256
wasp_sheet.png 1536x1024 => 6x4, frame 256x256
servers_sheet.png 1536x1024 => 8x2, frame 192x512
components.png 2172x724 => 3x1, frame 724x724
level_2_panorama.png 2172x724
stairs_ladder.png 365x810 crop from original stair sheet
stairs_industrial.png 690x770 crop from original stair sheet
Checkerboard removal was a border-connected flood fill of near-achromatic pixels;
closed sprite whites were preserved. Originals remain in nivel uno/.
'@ | Set-Content -Encoding UTF8 (Join-Path $root 'assets/level_2/processed/README.txt')
Write-Output "Created $($items.Count) nonuniform factory part crops."
