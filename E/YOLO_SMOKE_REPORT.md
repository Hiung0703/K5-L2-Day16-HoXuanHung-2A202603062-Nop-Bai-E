# YOLO smoke test

## Mục đích

Chạy nhanh YOLO11n pretrained trên 10 ảnh KITTI để kiểm tra liệu mô hình COCO có thể dùng trực tiếp cho dữ liệu KITTI hay không. Đây là phép thử mở rộng, không thay thế pipeline mapping và kiểm chứng chính của đề E.

## Thiết lập

- Model: YOLO11n pretrained trên COCO.
- Không huấn luyện lại, chạy CPU.
- 10 ảnh đầu trong tập 60 ảnh đã chọn.
- Ngưỡng confidence 0.25; ghép dự đoán với nhãn KITTI bằng IoU >= 0.5.
- Ánh xạ gần đúng: car/truck/bus -> vehicle; person -> person; bicycle/motorcycle -> cyclist.

## Kết quả

| Chỉ số | Giá trị |
|---|---:|
| Ảnh chạy thử | 10 |
| Đối tượng KITTI dùng đối chiếu | 26 |
| Đối tượng được ghép đúng IoU@0.5 | 0 |
| Coverage IoU@0.5 | 0% |

Kết quả cho thấy model COCO dùng trực tiếp chưa phù hợp với ảnh KITTI trong smoke test này. Các ảnh dự đoán đã lưu trong `evidence/yolo_smoke/`; số liệu đầy đủ nằm ở `evidence/yolo_smoke_metrics.json`.

## Diễn giải đúng

Kết quả 0% không chứng minh YOLO là model kém. Nó phản ánh domain shift, khác biệt nhãn COCO/KITTI và việc dùng model pretrained mà không fine-tune trên KITTI. Vì vậy không được thay kết quả mapping 60/60 bằng kết quả model này.

## Kết luận cho bài E

Pipeline chính vẫn là chuẩn hóa annotation KITTI và kiểm chứng dữ liệu: 60/60 mẫu đúng. YOLO11n được trình bày như thử nghiệm mở rộng để chứng minh vì sao một detector cần được đánh giá hoặc fine-tune riêng trên KITTI trước khi dùng làm kết luận chính.

## Chạy lại

```powershell
& D:\Vin\Day16\python312\python.exe D:\Vin\Day16\E\tools\run_yolo_smoke.py
```
