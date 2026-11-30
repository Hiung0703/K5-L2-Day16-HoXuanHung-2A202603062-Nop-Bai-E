$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$imageDir = Join-Path $root 'kitti\images\training\image_2'
$rows = Import-Csv (Join-Path $root 'evidence\annotations.csv')
$images = @{}
$badBoxes = @()
foreach($file in (Get-ChildItem $imageDir -Filter '*.png')) {
  $img = [Drawing.Image]::FromFile($file.FullName)
  $images[$file.BaseName] = @($img.Width,$img.Height)
  $img.Dispose()
}
$images | ConvertTo-Json | Set-Content (Join-Path $root 'evidence\image_dimensions.json') -Encoding UTF8
function Same($a,$b) { return ($a.status -eq $b.status -and $a.target_class -eq $b.target_class -and $a.ignore -eq $b.ignore -and $a.x1 -eq $b.x1 -and $a.y1 -eq $b.y1 -and $a.x2 -eq $b.x2 -and $a.y2 -eq $b.y2) }
$baseline=0;$proposed=0;$total=0
foreach($group in ($rows | Group-Object annotation_id)) {
  $expected=$group.Group | Where-Object method -eq 'expected'
  $base=$group.Group | Where-Object method -eq 'baseline'
  $prop=$group.Group | Where-Object method -eq 'proposed'
  $total++
  if(Same $base $expected){$baseline++}; if(Same $prop $expected){$proposed++}
  $id=$expected.sample_id.Substring($expected.sample_id.Length-6); $dim=$images[$id]
  if($null -eq $dim -or [double]$expected.x1 -lt 0 -or [double]$expected.y1 -lt 0 -or [double]$expected.x2 -ge $dim[0] -or [double]$expected.y2 -ge $dim[1] -or [double]$expected.x2 -lt [double]$expected.x1 -or [double]$expected.y2 -lt [double]$expected.y1){$badBoxes += $expected.annotation_id}
}
$metrics=[ordered]@{images=$images.Count;annotations=$total;baseline_correct=$baseline;baseline_accuracy=$baseline/$total;proposed_correct=$proposed;proposed_accuracy=$proposed/$total;bad_boxes=$badBoxes;image_dimensions='verified from PNG files';coordinate_tolerance_px=0}
$metrics | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $root 'evidence\metrics.json') -Encoding UTF8
$report = @(
  '# Reproducible pipeline result',
  '',
  "- Images checked: $($images.Count)",
  "- Annotations checked: $total",
  "- Baseline: $baseline/$total = $([math]::Round(100*$baseline/$total,2))%",
  "- Proposed: $proposed/$total = $([math]::Round(100*$proposed/$total,2))%",
  "- Invalid boxes: $($badBoxes.Count)",
  '- Image size check: all selected PNG files were read successfully and used for bounds validation.',
  '',
  'Run command:',
  '',
  'powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/run_e_pipeline.ps1'
) -join [Environment]::NewLine
$report | Set-Content (Join-Path $root 'PIPELINE_REPORT.md') -Encoding UTF8
Write-Output ($metrics | ConvertTo-Json -Compress)
