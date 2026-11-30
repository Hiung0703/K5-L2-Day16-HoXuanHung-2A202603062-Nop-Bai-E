$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$imageDir = Join-Path $root 'kitti\images\training\image_2'
$outDir = Join-Path $root 'evidence\overlays'
New-Item -ItemType Directory -Force $outDir | Out-Null
$rows = Import-Csv (Join-Path $root 'evidence\annotations.csv') | Where-Object { $_.method -in @('baseline','proposed') }
$font = New-Object Drawing.Font('Arial', 9)
foreach($group in ($rows | Group-Object sample_id)) {
  $id = $group.Name.Substring($group.Name.Length-6)
  $source = Join-Path $imageDir "$id.png"
  $bitmap = New-Object Drawing.Bitmap($source)
  $graphics = [Drawing.Graphics]::FromImage($bitmap)
  $graphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
  foreach($row in $group.Group) {
    $color = if($row.method -eq 'baseline'){[Drawing.Color]::FromArgb(220,200,40,40)}else{[Drawing.Color]::FromArgb(220,35,140,70)}
    $pen = New-Object Drawing.Pen($color, 3)
    $x=[float]$row.x1;$y=[float]$row.y1;$w=[float]$row.x2-$x;$h=[float]$row.y2-$y
    $graphics.DrawRectangle($pen,$x,$y,$w,$h)
    $label = "$($row.method):$($row.target_class)"
    $graphics.DrawString($label,$font,(New-Object Drawing.SolidBrush($color)),$x,[Math]::Max(0,$y-14))
    $pen.Dispose()
  }
  $target = Join-Path $outDir "${id}_baseline_vs_proposed.png"
  $bitmap.Save($target,[Drawing.Imaging.ImageFormat]::Png)
  $graphics.Dispose(); $bitmap.Dispose()
}
Write-Output "overlays=$((Get-ChildItem $outDir -Filter '*.png').Count)"
