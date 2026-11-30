# Day 16 - Đề E: Báo cáo pilot

## Vấn đề và mục tiêu

Nhóm kiểm tra việc chuyển annotation từ quy ước lớp nguồn sang quy ước lớp đích. Giả thuyết là cách chỉ đổi tên lớp sẽ không xử lý tốt các lớp cần gộp, vùng bỏ qua và bounding box không hợp lệ; một pipeline có mapping và kiểm tra chất lượng sẽ cho kết quả nhất quán hơn.

## Dữ liệu và giới hạn

Pilot dùng 10 annotation mô phỏng trong `day16-e-synthetic-v1`, do nhóm tự tạo để bao phủ ca thường và ca biên. Dữ liệu không lấy từ người thật hay nguồn bên ngoài, quyền sử dụng cho pilot là `allowed` và được phép chia sẻ trong nhóm. Đây là benchmark kiểm thử quy tắc, chưa phải bằng chứng về khả năng tổng quát trên một bộ dữ liệu thực lớn.

## Hai phương pháp

- **Baseline**: chỉ đổi tên lớp, không kiểm tra hình học box và không xử lý đầy đủ các ca đặc biệt.
- **Proposed**: dùng mapping v1, kiểm tra `x1 < x2`, `y1 < y2`, kiểm tra giới hạn ảnh, gộp `car/van/truck` thành `vehicle`, đưa `DontCare` về `review + ignore=true` và chặn lớp không biết.

Expected được chốt trước khi so sánh hai phương pháp.

## Kết quả pilot

| Phương pháp | Đúng | Tổng số | Tỷ lệ |
|---|---:|---:|---:|
| Baseline | 4 | 10 | 40% |
| Proposed | 10 | 10 | 100% |

Proposed cải thiện **60 điểm phần trăm** trên bộ kiểm thử mô phỏng.

Baseline đúng ở 4 ca cơ bản và thất bại ở các ca `DontCare`, lớp không rõ, box lỗi và lớp cần gộp. Proposed khớp expected ở cả 10 ca.

## Ca lỗi tiêu biểu

Ở `ann-07`, box có `x1=200` và `x2=150`, nên không hợp lệ. Baseline vẫn chuyển thành `person`, trong khi proposed đưa về `review`. Đây là lỗi nguy hiểm vì chỉ đổi tên lớp có thể tạo ra annotation nhìn có vẻ hợp lệ nhưng không dùng được khi huấn luyện.

## Hạn chế và bước tiếp theo

Kết quả 100% chỉ phản ánh 10 ca mô phỏng được thiết kế để kiểm tra quy tắc. Trước khi nộp chính thức, nhóm nên thay hoặc bổ sung bằng annotation từ một nguồn có quyền sử dụng, giữ nguyên cùng schema và thêm ảnh minh họa nếu được phép chia sẻ. Khi đó cần chạy lại toàn bộ bảng và không được giữ số liệu pilot làm kết quả cuối.

## Phân công

- Hồ Xuân Hùng (2A202603062): thiết kế thí nghiệm, chốt quy tắc, tổng hợp và trình bày.
- Nguyễn Xuân Anh (2A202603117): manifest, mapping và quyền sử dụng dữ liệu.
- Nguyễn Anh Thư (2A202603084): annotations, expected, QA và tính tỷ lệ.
