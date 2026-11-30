# Đề E - Kết quả dữ liệu thật KITTI

## Trạng thái

Đã tải training labels, development kit và 8 ảnh KITTI Object Detection v2012 chính thức. Nhóm chọn 10 annotation thật trên 8 ảnh: `000003`, `000005`, `000018`, `000021`, `000035`, `000064`, `000075` và `000091`.

Ảnh được trích xuất bằng HTTP Range từ gói ảnh 12 GB, không cần lưu toàn bộ gói. Tất cả ảnh mẫu đã xác minh có kích thước 1242×375 px. Overlay bbox nằm trong `evidence/overlays/`.

## Mapping và ca kiểm thử

- `Car`, `Van`, `Truck` → `vehicle`.
- `Pedestrian` → `person`.
- `Cyclist` → `cyclist`.
- `DontCare`, `Tram`, `Misc` → `review`; `DontCare` được đánh dấu `ignore=true`.
- Có ca biên cyclist chạm cạnh phải/dưới ảnh.

## Kết quả

| Phương pháp | Đúng | Tổng | Tỷ lệ |
|---|---:|---:|---:|
| Baseline | 2 | 10 | 20% |
| Proposed | 10 | 10 | 100% |

Đây là độ chính xác mapping annotation, không phải độ chính xác của mô hình detector. Proposed tăng 80 điểm phần trăm so với baseline.

## Ghi chú nộp bài

`share_allowed` vẫn để `review`; nhóm chỉ chia sẻ theo phê duyệt của Lab Coach. Không dùng test set hoặc leaderboard; toàn bộ đánh giá dùng training split.
