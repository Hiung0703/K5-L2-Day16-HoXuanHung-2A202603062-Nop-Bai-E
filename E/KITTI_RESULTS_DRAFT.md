# Đề E - Kết quả dữ liệu thật KITTI (bản nháp)

## Trạng thái

Đã tải và giải nén training labels KITTI Object Detection v2012 và development kit chính thức. Đã chọn 10 annotation thật từ các file label `000003`, `000005`, `000018`, `000021`, `000035`, `000064`, `000067`, `000075` và `000091`.

Chưa tải gói ảnh 12 GB. Vì vậy nhóm đã có label thật và bounding box thật, nhưng cần xác minh kích thước ảnh/overlay trước khi đổi trạng thái bài sang `completed`.

## Các lớp và ca kiểm thử

- Lớp thường: `Car`, `Pedestrian`, `Cyclist`.
- Lớp cần gộp: `Van`, `Truck`.
- Vùng bỏ qua: `DontCare`.
- Lớp chưa có đích rõ: `Tram`, `Misc`.
- Ca biên: cyclist có box chạm biên phải/dưới.

## Kết quả hiện tại

Trên quy tắc expected đã chốt:

| Phương pháp | Đúng | Tổng | Tỷ lệ |
|---|---:|---:|---:|
| Baseline | 2 | 10 | 20% |
| Proposed | 10 | 10 | 100% |

Đây là kết quả trên 10 annotation thật của KITTI, không phải kết quả detector. Chỉ số đo là tỷ lệ annotation khớp expected về `status`, `target_class`, `ignore` và tọa độ box. Proposed tăng **80 điểm phần trăm** so với baseline.

## Hạn chế cần xử lý trước khi nộp

1. Xác minh `width,height` bằng ảnh KITTI tương ứng, không chỉ dùng kích thước quy ước.
2. Nếu chia sẻ được, tải hoặc chụp overlay box của một số ảnh làm bằng chứng.
3. Ghi rõ trạng thái quyền chia sẻ sau khi Lab Coach xác nhận.
4. Không dùng test set hoặc leaderboard; bài sinh viên chỉ đánh giá trên training split.
