# Day 16 — Đề E: Chuẩn hóa nhãn KITTI và kiểm chứng bounding box

Repo nộp bài của nhóm Hồ Xuân Hùng — Nguyễn Xuân Anh — Nguyễn Anh Thư.

> **Hồ sơ nộp bài đầy đủ:** [Mở toàn bộ thư mục E](E/)

## 1. Mục tiêu bài toán

Xây dựng một PoC chuyển nhãn từ bộ dữ liệu KITTI sang quy tắc nhãn đích của nhóm, đồng thời kiểm tra:

- lớp nguồn có được ánh xạ đúng sang lớp đích hay không;
- vùng `DontCare` và các lớp chưa rõ có được đưa vào diện xem xét hay không;
- bounding box có nằm trong kích thước ảnh và giữ nguyên tọa độ pixel hay không;
- phương pháp đề xuất có tốt hơn baseline đơn giản hay không.

Đây là bài toán chuẩn hóa và kiểm định annotation, không bắt buộc phải huấn luyện lại mô hình nhận diện vật thể hoặc dùng GPU.

## 2. Nghiên cứu và phương pháp

Nhóm sử dụng định dạng annotation Object Detection của KITTI và tài liệu/devkit chính thức làm cơ sở kỹ thuật. Phương pháp đề xuất là mapping tất định, có quy tắc rõ ràng:

| Lớp KITTI nguồn | Lớp đích | Hành động |
|---|---|---|
| `Car`, `Van`, `Truck` | `vehicle` | `converted` |
| `Pedestrian` | `person` | `converted` |
| `Cyclist` | `cyclist` | `converted` |
| `DontCare` | — | `review`, `ignore=true` |
| `Tram`, `Misc` | — | `review` |

Chi tiết nghiên cứu nằm trong [E/TECHNICAL_NOTE.md](E/TECHNICAL_NOTE.md) và quy tắc mapping nằm trong [E/evidence/mapping.csv](E/evidence/mapping.csv).

## 3. Dữ liệu và quyền sử dụng

- Nguồn: [KITTI Object Detection](https://www.cvlibs.net/datasets/kitti/eval_object.php).
- Tập sử dụng: 60 ảnh KITTI training và 60 annotation tương ứng.
- Đơn vị đánh giá: annotation.
- Tọa độ box: `xyxy_pixel`.
- `tolerance_px`: 0.
- Dữ liệu gốc chỉ dùng cục bộ để tạo minh chứng; dataset lớn không được commit vào repo.
- Quyền chia sẻ dữ liệu gốc cần tuân theo điều khoản KITTI và phê duyệt của Lab Coach.

Manifest và bằng chứng quyền sử dụng: [E/data_manifest.csv](E/data_manifest.csv).

## 4. Thiết kế kiểm chứng

Mỗi annotation được chạy qua ba dòng:

1. `baseline`: giữ lớp nguồn hoặc đổi tên trực tiếp, không xử lý ngữ nghĩa vùng bỏ qua;
2. `proposed`: áp dụng mapping và quy tắc `review/ignore` của nhóm;
3. `expected`: kết quả kỳ vọng đã chốt trước để đối chiếu.

Pipeline kiểm tra lớp, trạng thái, cờ `ignore`, tọa độ box, kích thước ảnh và giới hạn box. Ảnh overlay được tạo cục bộ để QA.

## 5. Kết quả

| Phương pháp | Đúng | Tổng | Tỷ lệ |
|---|---:|---:|---:|
| Baseline | 0 | 60 | 0% |
| Proposed mapping | 60 | 60 | 100% |

Không có bounding box nào vượt kích thước ảnh. Kết quả chi tiết: [E/evidence/metrics.json](E/evidence/metrics.json) và [E/PIPELINE_REPORT.md](E/PIPELINE_REPORT.md).

### Thử nghiệm mở rộng YOLO

Nhóm chạy thêm YOLO11n pretrained trên COCO với 10 ảnh để kiểm tra khả năng dùng model có sẵn. Kết quả smoke test là 0/26 đối tượng khớp IoU@0.5. Điều này cho thấy model COCO dùng trực tiếp chưa phù hợp với domain KITTI; không dùng kết quả này thay cho kết quả mapping chính. Xem [E/YOLO_SMOKE_REPORT.md](E/YOLO_SMOKE_REPORT.md).

## 6. Cách chạy lại

Từ thư mục repo:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/prepare_kitti_evidence.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/extract_kitti_selected.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/create_overlays.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/run_e_pipeline.ps1
```

Kết quả được ghi vào thư mục [E/evidence](E/evidence).

## 7. Hồ sơ nộp bài

- Cấu hình nộp: [E/submission.json](E/submission.json)
- Manifest dữ liệu: [E/data_manifest.csv](E/data_manifest.csv)
- Annotation đối chứng: [E/evidence/annotations.csv](E/evidence/annotations.csv)
- Mapping: [E/evidence/mapping.csv](E/evidence/mapping.csv)
- Báo cáo cuối: [E/FINAL_REPORT.md](E/FINAL_REPORT.md)
- Slide trình bày: [E/Day16_E_KITTI_Presentation.pptx](E/Day16_E_KITTI_Presentation.pptx)
- Tự audit và tự chấm: [E/AUDIT_AND_SCORE.md](E/AUDIT_AND_SCORE.md)

## 8. Phân công nhóm

- **Hồ Xuân Hùng (2A202603062) — Lead:** chốt phạm vi, thiết kế protocol, tích hợp pipeline, báo cáo và thuyết trình.
- **Nguyễn Xuân Anh (2A202603117) — Dữ liệu và mapping:** chuẩn bị manifest, kiểm tra nguồn KITTI, xây dựng và rà soát bảng mapping.
- **Nguyễn Anh Thư (2A202603084) — QA:** kiểm tra schema CSV/JSON, box bounds, overlay, kết quả baseline/proposed và các ca biên.

## 9. Hạn chế và bước tiếp theo

Kết quả 100% là độ chính xác của mapping annotation trên 60 mẫu, không phải mAP hay độ chính xác của detector. Nếu cần phát triển thành hệ thống nhận diện vật thể, bước tiếp theo là chuyển annotation KITTI sang format huấn luyện, chia train/validation độc lập và fine-tune một detector trên chính domain KITTI.
