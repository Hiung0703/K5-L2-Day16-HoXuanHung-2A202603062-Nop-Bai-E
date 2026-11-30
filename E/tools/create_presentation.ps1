$ErrorActionPreference = 'Stop'
$out = Join-Path $PSScriptRoot '..\Day16_E_KITTI_Presentation.pptx'
$overlay = Join-Path $PSScriptRoot '..\evidence\overlays\000003_baseline_vs_proposed.png'

$ppt = New-Object -ComObject PowerPoint.Application
$ppt.Visible = -1
$pres = $ppt.Presentations.Add()
$pres.PageSetup.SlideWidth = 960
$pres.PageSetup.SlideHeight = 540

$navy = 0x243447
$blue = 0x2F75B5
$green = 0x278A4B
$red = 0xC83E3E
$light = 0xF4F7FA
$gray = 0x5B6573
$white = 0xFFFFFF

function AddText($slide, [string]$text, $left, $top, $width, $height, $size=20, $color=$navy, $bold=$false, $align=1) {
  $box = $slide.Shapes.AddTextbox(1, $left, $top, $width, $height)
  $box.TextFrame2.TextRange.Text = $text
  $box.TextFrame2.TextRange.Font.Name = 'Aptos'
  $box.TextFrame2.TextRange.Font.Size = $size
  $box.TextFrame2.TextRange.Font.Bold = $bold
  $box.TextFrame2.TextRange.Font.Fill.ForeColor.RGB = $color
  $box.TextFrame2.TextRange.ParagraphFormat.Alignment = $align
  $box.TextFrame2.MarginLeft = 4
  $box.TextFrame2.MarginRight = 4
  $box.TextFrame2.MarginTop = 2
  $box.TextFrame2.MarginBottom = 2
  return $box
}
function AddTitle($slide, [string]$title, [string]$kicker='ĐỀ E · KITTI') {
  AddText $slide $kicker 42 22 500 22 12 $blue $true 1 | Out-Null
  AddText $slide $title 42 48 870 48 28 $navy $true 1 | Out-Null
  $line = $slide.Shapes.AddShape(1, 42, 102, 876, 2)
  $line.Fill.ForeColor.RGB = $blue
  $line.Line.Visible = 0
}
function AddFooter($slide, [string]$text='Nguồn: KITTI Object Detection training split · Nhóm Hồ Xuân Hùng, Nguyễn Xuân Anh, Nguyễn Anh Thư') {
  AddText $slide $text 42 510 876 18 9 $gray $false 1 | Out-Null
}
function AddNotes($slide, [string]$text) {
  try {
    $notes = $slide.NotesPage.Shapes.Placeholders.Item(2)
    $notes.TextFrame.TextRange.Text = $text
  } catch {}
}
function AddBulletList($slide, [string[]]$items, $left, $top, $width, $height, $size=20) {
  $text = ($items | ForEach-Object { "• $_" }) -join "`r`n"
  AddText $slide $text $left $top $width $height $size $navy $false 1 | Out-Null
}

# 1
$s = $pres.Slides.Add($pres.Slides.Count + 1, 12)
$s.Background.Fill.ForeColor.RGB = $light
AddText $s 'THU THẬP DỮ LIỆU NÂNG CAO' 52 60 700 24 14 $blue $true 1 | Out-Null
AddText $s 'Đề E: Mapping và kiểm tra annotation KITTI' 52 115 820 82 38 $navy $true 1 | Out-Null
AddText $s 'Từ nhãn nguồn thật đến lớp đích có thể kiểm tra được' 56 220 760 40 22 $gray $false 1 | Out-Null
$bar = $s.Shapes.AddShape(1, 56, 300, 360, 8); $bar.Fill.ForeColor.RGB=$blue; $bar.Line.Visible=0
AddText $s 'Hồ Xuân Hùng · Nguyễn Xuân Anh · Nguyễn Anh Thư' 56 342 760 30 16 $navy $true 1 | Out-Null
AddText $s 'KITTI Object Detection · training split' 56 382 650 25 16 $gray $false 1 | Out-Null
AddNotes $s 'Mở đầu: nhóm chọn đề E để chứng minh một quy trình mapping có dữ liệu thật, có quy tắc và có kiểm tra bằng ảnh.'

# 2
$s = $pres.Slides.Add($pres.Slides.Count + 1, 12); $s.Background.Fill.ForeColor.RGB=$white; AddTitle $s 'Mục tiêu của đề E'
AddText $s 'Bài toán' 56 140 270 32 22 $blue $true 1 | Out-Null
AddText $s 'Chuyển nhãn KITTI nguồn sang bộ lớp đích của nhóm, đồng thời chứng minh rằng bbox và trạng thái annotation vẫn đúng.' 56 180 390 120 22 $navy $false 1 | Out-Null
AddText $s 'Cần chứng minh' 520 140 300 32 22 $green $true 1 | Out-Null
AddBulletList $s @('Mapping lớp có quy tắc rõ ràng', 'Tọa độ bbox nằm trong ảnh', 'Ca biên và vùng bỏ qua được xử lý', 'Kết quả có thể truy vết về dữ liệu nguồn') 520 180 360 190 20
AddFooter $s; AddNotes $s 'Nhấn mạnh đây là bài kiểm tra chất lượng annotation và mapping, không phải huấn luyện hay đánh giá detector.'

# 3
$s = $pres.Slides.Add($pres.Slides.Count + 1, 12); $s.Background.Fill.ForeColor.RGB=$white; AddTitle $s 'Dữ liệu và công cụ đã sử dụng'
AddText $s 'Dữ liệu thật' 56 138 250 30 22 $blue $true 1 | Out-Null
AddBulletList $s @('KITTI Object Detection training labels', '60 ảnh mẫu, 60 annotation kiểm thử', 'Bounding box xyxy theo pixel', 'Ảnh thật: 1242 × 375 px') 56 178 390 190 20
AddText $s 'Công cụ' 520 138 250 30 22 $green $true 1 | Out-Null
AddBulletList $s @('KITTI devkit và nhãn label_2', 'CSV mapping và annotations', 'HTTP Range để lấy đúng ảnh mẫu', 'Overlay bbox để QA trực quan') 520 178 370 190 20
AddFooter $s; AddNotes $s 'Nguồn chính thức là trang KITTI Object Detection. Nhóm chỉ dùng training split, không dùng test set hoặc leaderboard.'

# 4
$s = $pres.Slides.Add($pres.Slides.Count + 1, 12); $s.Background.Fill.ForeColor.RGB=$light; AddTitle $s 'Quy trình triển khai'
$steps = @('01  Chọn mẫu và khóa danh sách', '02  Đọc nhãn KITTI nguồn', '03  Áp dụng mapping lớp đích', '04  Kiểm tra bbox và ca biên', '05  Đo baseline và proposed')
$x=72
for($i=0;$i -lt $steps.Count;$i++) {
  $box=$s.Shapes.AddShape(5,$x,190,155,90); if($i -eq 4){$box.Fill.ForeColor.RGB=$green}else{$box.Fill.ForeColor.RGB=$blue}; $box.Line.Visible=0
  AddText $s $steps[$i] ($x+8) 208 139 55 17 $white $true 2 | Out-Null
  if($i -lt 4) { $arr=$s.Shapes.AddShape(13,$x+158,218,35,24); $arr.Fill.ForeColor.RGB=$gray; $arr.Line.Visible=0 }
  $x += 175
}
AddText $s 'Đơn vị đánh giá: annotation' 72 340 400 30 22 $navy $true 1 | Out-Null
AddText $s 'Một annotation chỉ đạt khi status, target_class, ignore và tọa độ bbox khớp expected.' 72 380 780 45 20 $gray $false 1 | Out-Null
AddFooter $s; AddNotes $s 'Giải thích theo chiều trái sang phải. Điểm quan trọng là khóa danh sách mẫu trước khi so sánh để tránh cherry-pick kết quả.'

# 5
$s = $pres.Slides.Add($pres.Slides.Count + 1, 12); $s.Background.Fill.ForeColor.RGB=$white; AddTitle $s 'Quy tắc mapping lớp'
$rows = @(
  @('KITTI nguồn','Lớp đích','Xử lý'),
  @('Car / Van / Truck','vehicle','converted'),
  @('Pedestrian','person','converted'),
  @('Cyclist','cyclist','converted'),
  @('DontCare','review','ignore = true'),
  @('Tram / Misc','review','cần review')
)
$ys=142
for($r=0;$r -lt $rows.Count;$r++) {
  if($r -eq 0){$fill=$navy}else{if($r % 2 -eq 0){$fill=$light}else{$fill=$white}}
  if($r -eq 0){$textColor=$white}else{$textColor=$navy}
  $rect=$s.Shapes.AddShape(1,72,$ys,810,42); $rect.Fill.ForeColor.RGB=$fill; $rect.Line.ForeColor.RGB=0xDDE3EA
  AddText $s $rows[$r][0] 88 ($ys+8) 250 24 16 $textColor ($r -eq 0) 1 | Out-Null
  AddText $s $rows[$r][1] 365 ($ys+8) 230 24 16 $textColor ($r -eq 0) 1 | Out-Null
  AddText $s $rows[$r][2] 625 ($ys+8) 230 24 16 $textColor ($r -eq 0) 1 | Out-Null
  $ys += 45
}
AddFooter $s; AddNotes $s 'Nói rõ: nhóm không ép các lớp không chắc chắn thành lớp đích. Tram và Misc chuyển sang review để giữ an toàn dữ liệu.'

# 6
$s = $pres.Slides.Add($pres.Slides.Count + 1, 12); $s.Background.Fill.ForeColor.RGB=$white; AddTitle $s 'Kết quả hiện tại'
AddText $s 'Baseline' 90 160 180 30 22 $red $true 1 | Out-Null
AddText $s '0 / 60' 90 205 180 54 38 $red $true 1 | Out-Null
AddText $s '0%' 90 270 180 38 25 $gray $true 1 | Out-Null
AddText $s 'Proposed' 430 160 180 30 22 $green $true 1 | Out-Null
AddText $s '60 / 60' 430 205 220 54 38 $green $true 1 | Out-Null
AddText $s '100%' 430 270 180 38 25 $gray $true 1 | Out-Null
$b1=$s.Shapes.AddShape(1,90,350,140,38);$b1.Fill.ForeColor.RGB=$red;$b1.Line.Visible=0
$b2=$s.Shapes.AddShape(1,430,350,700,38);$b2.Fill.ForeColor.RGB=$green;$b2.Line.Visible=0
AddText $s '+100 điểm phần trăm' 90 420 520 34 24 $navy $true 1 | Out-Null
AddText $s 'Đây là độ chính xác mapping annotation, không phải mAP hay độ chính xác detector.' 90 462 760 26 16 $gray $false 1 | Out-Null
AddFooter $s; AddNotes $s 'Đọc số liệu: baseline giữ tên lớp nguồn nên không khớp expected trong 60 ca. Proposed áp dụng đúng mapping và đạt 60 trên 60 annotation.'

# 7
$s = $pres.Slides.Add($pres.Slides.Count + 1, 12); $s.Background.Fill.ForeColor.RGB=$white; AddTitle $s 'Bằng chứng trực quan: overlay bbox'
$s.Shapes.AddPicture($overlay, 0, -1, 70, 135, 820, 247) | Out-Null
AddText $s 'Đỏ: baseline giữ lớp nguồn · Xanh: proposed sau mapping' 72 405 760 30 18 $navy $true 1 | Out-Null
AddText $s 'Overlay được sinh từ ảnh KITTI 000003 và bbox trong annotations.csv.' 72 445 760 25 16 $gray $false 1 | Out-Null
AddFooter $s; AddNotes $s 'Dùng slide này để chỉ vào bbox xe và vùng DontCare. Hai box có thể chồng lên nhau vì cùng dùng tọa độ nguồn; điểm khác nằm ở lớp và trạng thái.'

# 8
$s = $pres.Slides.Add($pres.Slides.Count + 1, 12); $s.Background.Fill.ForeColor.RGB=$light; AddTitle $s 'Giới hạn và bước tiếp theo'
AddText $s 'Điều đã hoàn thành' 56 140 340 30 22 $green $true 1 | Out-Null
AddBulletList $s @('Dữ liệu nguồn thật và có nguồn truy vết', 'Mapping có quy tắc rõ ràng', 'Đã xác minh kích thước ảnh và bbox', 'Đã có overlay cho QA') 56 180 380 170 20
AddText $s 'Điều chưa tuyệt đối' 520 140 340 30 22 $red $true 1 | Out-Null
AddBulletList $s @('Điểm đo phụ thuộc guideline mapping', 'share_allowed vẫn cần Lab Coach xác nhận', 'Chưa phải đánh giá chất lượng detector', 'Thư cần rà overlay trước khi nộp') 520 180 370 190 20
AddText $s 'Thông điệp chốt: nhóm đã xây dựng được một pipeline mapping có thể kiểm tra, nhưng cần trình bày đúng phạm vi của kết quả.' 56 410 830 55 22 $navy $true 1 | Out-Null
AddFooter $s; AddNotes $s 'Kết luận trung thực: kết quả hiện tại tốt cho mục tiêu đề E, nhưng chưa nên gọi là accuracy của mô hình nhận diện vật thể.'

$pres.SaveAs($out, 24)
$pres.Close(); $ppt.Quit()
Write-Output $out
