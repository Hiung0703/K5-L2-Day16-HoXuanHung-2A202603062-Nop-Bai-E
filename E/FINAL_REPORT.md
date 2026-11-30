# Đề E - Báo cáo triển khai hoàn chỉnh

## Vấn đề và nghiên cứu

Phạm vi của bài là chuẩn hóa annotation object detection từ KITTI sang guideline lớp đích của nhóm, không huấn luyện lại detector. Giả thuyết là mapping có quy tắc và kiểm tra hình học bbox sẽ đáng tin cậy hơn việc chỉ đổi tên lớp. Nhóm tham khảo [KITTI Object Detection](https://www.cvlibs.net/datasets/kitti/eval_object.php), định dạng label của KITTI và devkit chính thức. Lý do chọn phương pháp được giải thích trong [TECHNICAL_NOTE.md](./TECHNICAL_NOTE.md): giữ nguyên tọa độ nguồn, chỉ đổi lớp khi có quy tắc, còn lớp không chắc chắn chuyển sang `review`.

## Dữ liệu và quyền sử dụng

Nhóm sử dụng 60 ảnh và 60 annotation từ KITTI Object Detection training split, mỗi ảnh có kích thước 1242×375 px. `sample_id` là mã nội bộ nối manifest với evidence; `source_item_id` là mã ảnh KITTI. Tất cả mẫu được dùng ở vai trò `pool`, không dùng test set và không chia train/validation để huấn luyện. Nguồn, URL, phiên bản, ngày kiểm tra, điều khoản KITTI, mục đích dùng và trạng thái chia sẻ được ghi trong [data_manifest.csv](./data_manifest.csv). `rights_status=allowed` cho mục đích lab và `share_allowed=review`, nên repo chỉ chứa bảng minh chứng/overlay, không commit bộ ảnh KITTI gốc. Nhóm không dùng nhãn do tự thu thập và không phát hành model; thử nghiệm YOLO pretrained chỉ là phần mở rộng được ghi tại [YOLO_SMOKE_REPORT.md](./YOLO_SMOKE_REPORT.md).

## Cài đặt và chạy lại

Pipeline chính dùng PowerShell 5.1+ và các script trong repo; không yêu cầu GPU hay cài thêm thư viện cho bước mapping. Có thể chạy lại từ thư mục repo bằng thứ tự:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/prepare_kitti_evidence.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/extract_kitti_selected.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/create_overlays.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File E/tools/run_e_pipeline.ps1
```

Pipeline đọc label KITTI, chọn cố định 60 ảnh, tạo baseline/proposed/expected, tải đúng ảnh, tạo overlay và kiểm tra bbox trong biên ảnh. Cấu hình đầy đủ của protocol nằm trong [submission.json](./submission.json). Bước demo tối thiểu có thể chạy là `run_e_pipeline.ps1`; đầu ra là [metrics.json](./evidence/metrics.json).

## Đối chứng và kết quả

Hai phương pháp dùng đúng cùng 60 annotation và cùng tọa độ nguồn. Baseline chỉ giữ/đổi tên trực tiếp lớp KITTI; proposed áp dụng mapping, kiểm tra bbox, `status`, `ignore` và guideline `review`. Đơn vị đếm là annotation ID.

| Phương pháp | Đúng | Tổng | Tỷ lệ |
|---|---:|---:|---:|
| Baseline giữ tên lớp nguồn | 0 | 60 | 0% |
| Proposed mapping theo guideline | 60 | 60 | 100% |

Kết quả đo mapping annotation, không phải mAP hoặc độ chính xác detector. Pipeline ghi kết quả chi tiết trong [metrics.json](./evidence/metrics.json), [annotations.csv](./evidence/annotations.csv) và [PIPELINE_REPORT.md](./PIPELINE_REPORT.md). Tỷ lệ được tính bằng số annotation khớp expected chia cho tổng số annotation: baseline `0/60`, proposed `60/60`.

## Phân tích lỗi và bước tiếp theo

Ví dụ sai của baseline là annotation `kitti-ann-001`: source class `Car` bị giữ thành target `Car`, trong khi expected là `vehicle`; proposed chuyển đúng sang `vehicle`. Đây là lỗi ngữ nghĩa lớp, không phải lỗi tọa độ. Không có bbox ngoài ảnh trong 60 ca đã kiểm tra. Giới hạn là 60 mẫu hiện chỉ có `case_tag=normal`, chưa có ca `DontCare`/`blocked` thực tế; vì vậy bước tiếp theo là bổ sung các ca biên thật và kiểm tra riêng `review`, box sát biên, box lỗi và lớp chưa rõ. Kết quả 100% không được diễn giải thành mAP detector.

## Demo và đóng góp

- Hồ Xuân Hùng (2A202603062): lead, chốt protocol, theo dõi quyền dữ liệu, tổng hợp và trình bày.
- Nguyễn Xuân Anh (2A202603117): chuẩn bị dữ liệu, mapping lớp và manifest.
- Nguyễn Anh Thư (2A202603084): QA bbox, overlay, ca biên và kiểm tra kết quả.

Demo gồm chạy pipeline, mở [overlay 000003](./evidence/overlays/000003_baseline_vs_proposed.png), đối chiếu annotation `kitti-ann-001` và trình bày bảng baseline/proposed. Ca sai được giải thích ở mục trên; các minh chứng bổ sung gồm [mapping.csv](./evidence/mapping.csv), [annotations.csv](./evidence/annotations.csv) và [metrics.json](./evidence/metrics.json).
