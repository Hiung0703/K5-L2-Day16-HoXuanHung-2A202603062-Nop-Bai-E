# Đề E - Báo cáo triển khai hoàn chỉnh

## 1. Vấn đề và nghiên cứu

Nhóm chuyển nhãn KITTI từ lớp nguồn sang guideline lớp đích, đồng thời giữ nguyên hình học bbox và xử lý các lớp không đủ chắc chắn bằng trạng thái `review`. Nhóm tham khảo [KITTI Object Detection](https://www.cvlibs.net/datasets/kitti/eval_object.php) và devkit chính thức. Chi tiết lý do chọn phương pháp nằm trong [TECHNICAL_NOTE.md](./TECHNICAL_NOTE.md).

## 2. Dữ liệu và quyền sử dụng

Nhóm sử dụng 60 ảnh và 60 annotation từ training split KITTI. Mỗi ảnh có kích thước 1242×375 px. Nguồn, phiên bản, ngày kiểm tra quyền và trạng thái chia sẻ được ghi trong [data_manifest.csv](./data_manifest.csv). `share_allowed` vẫn để `review` theo yêu cầu kiểm tra của Lab Coach.

## 3. Cài đặt và chạy lại

Pipeline có thể chạy lại bằng PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/prepare_kitti_evidence.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/extract_kitti_selected.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/create_overlays.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/run_e_pipeline.ps1
```

Pipeline đọc label KITTI, chọn cố định 60 ảnh, tạo baseline/proposed/expected, tải đúng ảnh, tạo overlay và kiểm tra bbox trong biên ảnh.

## 4. Đối chứng và kết quả

| Phương pháp | Đúng | Tổng | Tỷ lệ |
|---|---:|---:|---:|
| Baseline giữ tên lớp nguồn | 0 | 60 | 0% |
| Proposed mapping theo guideline | 60 | 60 | 100% |

Kết quả đo mapping annotation, không phải mAP hoặc độ chính xác detector. Pipeline ghi kết quả chi tiết trong [metrics.json](./evidence/metrics.json) và [PIPELINE_REPORT.md](./PIPELINE_REPORT.md).

## 5. Phân tích lỗi và giới hạn

Baseline sai vì giữ nguyên các lớp KITTI như `Car`, `Pedestrian`, `Cyclist` thay vì chuyển sang lớp đích. Proposed xử lý các lớp chưa rõ bằng `review`, không tự gán nhãn. Không có bbox ngoài ảnh trong 60 ca đã kiểm tra. Điểm số phụ thuộc vào guideline mapping đã chốt.

## 6. Đóng góp nhóm

- Hồ Xuân Hùng (2A202603062): lead, chốt protocol, theo dõi quyền dữ liệu, tổng hợp và trình bày.
- Nguyễn Xuân Anh (2A202603117): chuẩn bị dữ liệu, mapping lớp và manifest.
- Nguyễn Anh Thư (2A202603084): QA bbox, overlay, ca biên và kiểm tra kết quả.
