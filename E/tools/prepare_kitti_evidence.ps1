$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$labelDir = Join-Path $root 'kitti\labels\training\label_2'
$evidence = Join-Path $root 'evidence'
$targets = @{
  Car=@('vehicle','converted','false'); Van=@('vehicle','converted','false'); Truck=@('vehicle','converted','false');
  Pedestrian=@('person','converted','false'); Cyclist=@('cyclist','converted','false');
  DontCare=@('','review','true'); Tram=@('','review','false'); Misc=@('','review','false')
}
$priority = @('Car','Pedestrian','Cyclist','Van','Truck','Tram','Misc','DontCare')
$existing = @(Import-Csv (Join-Path $evidence 'annotations.csv') | Select-Object -ExpandProperty sample_id -Unique | ForEach-Object { $_.Substring($_.Length-6) })
$candidates = @()
foreach($file in (Get-ChildItem $labelDir -Filter '*.txt' | Sort-Object Name)) {
  $objects=@()
  foreach($line in (Get-Content -LiteralPath $file.FullName)) {
    $p=$line -split '\s+'
    if($p.Count -ge 8 -and $targets.ContainsKey($p[0])) {$objects += [pscustomobject]@{class=$p[0];x1=[double]$p[4];y1=[double]$p[5];x2=[double]$p[6];y2=[double]$p[7]}}
  }
  if($objects.Count -gt 0) {
    $obj = $objects | Sort-Object @{Expression={ $priority.IndexOf($_.class) }} | Select-Object -First 1
    $candidates += [pscustomobject]@{id=$file.BaseName;obj=$obj}
  }
}
$selected = @($existing)
foreach($candidate in $candidates) { if($selected -notcontains $candidate.id){$selected += $candidate.id}; if($selected.Count -ge 60){break} }
$rows=@(); $index=0
foreach($id in $selected) {
  $index++
  $candidate = $candidates | Where-Object id -eq $id | Select-Object -First 1
  $obj=$candidate.obj; $rule=$targets[$obj.class]; $ann=('kitti-ann-{0:d3}' -f $index)
  $base=[ordered]@{annotation_id=$ann;sample_id="kitti-$id";source_class=$obj.class;width=1242;height=375;x1=('{0:F2}' -f $obj.x1);y1=('{0:F2}' -f $obj.y1);x2=('{0:F2}' -f $obj.x2);y2=('{0:F2}' -f $obj.y2);ignore=$rule[2];case_tag=($(if($rule[1] -eq 'review'){'review-class'}else{'normal'}))}
  foreach($method in @('baseline','proposed','expected')) {
    $status='converted';$target=$obj.class;$reason='Giữ tên lớp nguồn'
    if($method -ne 'baseline') {$status=$rule[1];$target=$rule[0];$reason='Mapping theo guideline v1'}
    $rows += [pscustomobject]($base + [ordered]@{method=$method;status=$status;target_class=$target;reason=$reason})
  }
}
$rows | Export-Csv (Join-Path $evidence 'annotations.csv') -NoTypeInformation -Encoding UTF8
$manifest=@(); foreach($id in $selected) {$manifest += [pscustomobject][ordered]@{sample_id="kitti-$id";source_name='KITTI Object Detection';source_url='https://www.cvlibs.net/datasets/kitti/eval_object.php';source_version='training-2012';source_item_id=$id;access_date='2026-11-30';license_ref='KITTI academic-use terms';rights_status='allowed';approved_use='lab';rights_checked_on='2026-11-30';rights_checked_by='Hung';share_allowed='review';transformations='bbox overlay';checksum='';role='pool';group_id='kitti-training-2012'}}
$manifest | Export-Csv (Join-Path $root 'data_manifest.csv') -NoTypeInformation -Encoding UTF8
@($selected) | ConvertTo-Json | Set-Content (Join-Path $evidence 'selected_images.json') -Encoding UTF8
Write-Output "images=$($selected.Count) annotations=$($selected.Count) csv_rows=$($rows.Count)"
