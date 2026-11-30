# Audit hồ sơ nộp bài và tự chấm

Đây là tự đánh giá theo yêu cầu trong README của đề E; điểm chính thức vẫn do Lab Coach/người chấm quyết định.

## Kiểm tra bắt buộc

| Hạng mục | Trạng thái | Nhận xét |
|---|---|---|
| README và mô tả vấn đề | Đạt | Có README cấp repo và README trong E; README cấp repo hiển thị trực tiếp trên GitHub. |
| Nghiên cứu kỹ thuật | Đạt | Có `TECHNICAL_NOTE.md`, dẫn nguồn KITTI chính thức và giải thích vì sao mapping tất định phù hợp. |
| Dữ liệu 60–200 ảnh | Đạt | Có 60 ảnh/60 annotation, manifest ghi nguồn, phiên bản, ngày kiểm quyền và mục đích dùng. |
| Ít nhất 2 lớp đích | Đạt | Tập thực nghiệm hiện có `vehicle` và `person`. |
| Mapping table | Đạt | Có các quy tắc Car/Van/Truck, Pedestrian, Cyclist, DontCare, Tram, Misc. |
| Baseline/proposed/expected | Đạt | Có 180 dòng cho 60 annotation, mỗi ID có đủ ba phương pháp. |
| PoC chạy lại | Đạt | Có PowerShell pipeline đọc ảnh, kiểm tra kích thước, box bounds và ghi metrics. |
| Định lượng và lỗi | Đạt một phần | Có 0/60 baseline và 60/60 proposed; lỗi baseline được mô tả, nhưng chưa có mẫu Cyclist/DontCare hoặc ca biên trong tập 60. |
| Demo/đóng góp | Đạt | Có slide, phân công nhóm và hướng dẫn chạy lại. |
| Quyền chia sẻ | Cần xác nhận | `rights_status=allowed` nhưng `share_allowed=review`; dataset gốc không được commit. |

## Ước tính điểm nghiêm túc

| Tiêu chí | Điểm tối đa | Tự chấm |
|---|---:|---:|
| Nghiên cứu và lý do chọn phương pháp | 20 | 18 |
| Dữ liệu, manifest và quyền sử dụng | 25 | 21 |
| Triển khai PoC và khả năng chạy lại | 25 | 23 |
| Kiểm chứng, đối chứng, lỗi và minh chứng | 25 | 19 |
| Demo và phân công nhóm | 5 | 5 |
| **Tổng** | **100** | **86** |

## Điểm có thể bị trừ

- 60 mẫu thực nghiệm chỉ chứa `Car` và `Pedestrian`; chưa chứng minh bằng mẫu thật cho `Cyclist`, `DontCare`, `Tram` hoặc `Misc`.
- Tất cả mẫu đang mang `case_tag=normal`, nên phần ca biên còn yếu.
- Ảnh overlay và dataset gốc bị loại khỏi GitHub vì quyền chia sẻ vẫn đang `review`; người chấm cần chạy lại hoặc xem slide để kiểm tra trực quan.
- Kết quả 100% là mapping annotation, không phải mAP/độ chính xác của detector.

## Muốn nâng lên khoảng 90+

1. Xin xác nhận `share_allowed=yes` hoặc cung cấp link nguồn để người chấm tự tải ảnh.
2. Bổ sung một nhóm mẫu có `Cyclist` và `DontCare`, kèm `case_tag` như `vung-bo-qua` hoặc `sat-bien`.
3. Đưa 2–3 overlay đại diện được phép chia sẻ vào phần minh chứng.
4. Chạy lại pipeline và cập nhật metrics sau khi bổ sung mẫu.
