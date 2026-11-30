# Đề E - Kế hoạch chuyển sang dữ liệu thật KITTI

## Quyết định chọn dữ liệu

Nhóm chọn **KITTI Object Detection training set** cho bản dữ liệu thật.

KITTI phù hợp hơn COCO cho đề E vì bộ nhãn có nhiều lớp xe/người và có `DontCare`, nhờ đó nhóm có thể kiểm tra cả:

- đổi tên lớp;
- gộp nhiều lớp nguồn vào một lớp đích;
- xử lý vùng bỏ qua;
- kiểm tra bounding box theo pixel;
- xử lý lớp không dùng hoặc chưa có quy tắc.

Trang chính thức: https://www.cvlibs.net/datasets/kitti/

Theo trang chính thức, KITTI cho phép sử dụng cho mục đích học thuật và công bố dữ liệu theo CC BY-NC-SA 3.0. Người tải dữ liệu phải đăng ký và nêu mục đích sử dụng. Nhóm phải xác nhận Lab cho phép nguồn này trước khi nộp chính thức.

## Quy tắc đích đề xuất

| Lớp KITTI nguồn | Lớp đích | action | Giải thích |
|---|---|---|---|
| `Car` | `vehicle` | `converted` | Gộp xe con vào lớp vehicle |
| `Van` | `vehicle` | `converted` | Gộp van vào lớp vehicle |
| `Truck` | `vehicle` | `converted` | Gộp xe tải vào lớp vehicle |
| `Pedestrian` | `person` | `converted` | Đổi lớp người đi bộ |
| `Person_sitting` | `person` | `converted` hoặc `review` | Chỉ converted nếu guideline đích cho phép |
| `Cyclist` | `cyclist` | `converted` | Giữ lớp cyclist riêng |
| `DontCare` | để trống | `review` | Giữ tọa độ, đặt `ignore=true` |
| `Tram` | để trống | `review` | Chưa có lớp đích tương ứng |
| `Misc` | để trống | `review` | Chưa xác định chắc ngữ nghĩa |

Để làm nhanh, nhóm chỉ cần chọn ba lớp đích `vehicle`, `person`, `cyclist` và các ca `DontCare`/`Tram` để kiểm tra review.

## So sánh hai phương pháp

### Baseline

Chỉ đổi tên trực tiếp hoặc giữ nguyên tên nguồn:

```text
Car -> Car
Van -> Van
Truck -> Truck
Pedestrian -> Pedestrian
Cyclist -> Cyclist
DontCare -> DontCare
```

Baseline không gộp lớp và không kiểm tra đầy đủ trạng thái `ignore` hoặc hình học box.

### Proposed

1. Đọc `source_class` từ file label KITTI.
2. Tra cứu `mapping.csv`.
3. Chuyển sang `target_class`.
4. Kiểm tra `x1 < x2`, `y1 < y2`.
5. Kiểm tra box nằm trong kích thước ảnh.
6. Xử lý `DontCare` thành `review` và `ignore=true`.
7. Đưa lớp không có quy tắc vào `review` hoặc `blocked`.

## Mẫu lấy dữ liệu trong 30 phút

Không cần dùng toàn bộ KITTI. Chỉ chọn **10 annotation từ 5-10 ảnh training**:

- 2 `Car`;
- 1 `Van`;
- 1 `Truck`;
- 2 `Pedestrian`;
- 1 `Cyclist`;
- 1 `DontCare`;
- 1 `Tram` hoặc `Misc`;
- 1 box chạm biên hoặc cần review.

Nếu 10 annotation đầu tiên không đủ các ca trên, tìm thêm file label trong thư mục training. Không tự sửa nhãn gốc.

## Các bước cần làm tiếp theo

### Hồ Xuân Hùng

1. Gửi Lab Coach câu hỏi xác nhận KITTI có được phép dùng không.
2. Đăng ký/tải KITTI nếu Lab đồng ý.
3. Chốt target guideline `vehicle/person/cyclist`.
4. Chọn 5-10 ảnh và khóa danh sách trước khi đánh giá.
5. Sau khi Nguyễn Xuân Anh và Nguyễn Anh Thư hoàn thành, đổi `status` trong [submission.json](./submission.json) thành `completed` cho bản KITTI.

### Nguyễn Xuân Anh

1. Tạo `data_manifest.csv` mới từ các ảnh KITTI đã chọn.
2. Ghi `source_name=KITTI Object Detection`.
3. Ghi URL chính thức, phiên bản/tập `training`, ngày truy cập và license.
4. Đặt `rights_status=review` cho tới khi Lab xác nhận; sau đó mới đổi thành `allowed`.
5. Cập nhật [evidence/mapping.csv](./evidence/mapping.csv) theo bảng mapping KITTI ở trên.

### Nguyễn Anh Thư

1. Đọc label KITTI và ghi từng object thành một dòng.
2. Lấy width/height từ ảnh PNG tương ứng.
3. Điền các dòng `baseline`, `proposed` và `expected`.
4. Kiểm tra box và `DontCare`.
5. Tính lại tỷ lệ khớp trên dữ liệu thật.

## Điều kiện hoàn thành bản KITTI

- [ ] Lab xác nhận được dùng KITTI.
- [ ] Có ít nhất 5 ảnh KITTI thật trong manifest.
- [ ] Có ít nhất 2 lớp đích.
- [ ] Có ít nhất một `DontCare` hoặc ca review.
- [ ] Có URL và license chính thức.
- [ ] Có baseline/proposed/expected cho cùng annotation.
- [ ] Kết quả không còn dùng các sample `img-01` đến `img-10` mô phỏng.
- [ ] Báo cáo phân biệt rõ pilot mô phỏng và kết quả KITTI thật.

## Kết luận lựa chọn

KITTI là lựa chọn phù hợp nhất cho nội dung đề E. Tuy nhiên, trạng thái quyền sử dụng phải được Lab xác nhận trước. Bộ pilot hiện tại trong [REPORT_DRAFT.md](./REPORT_DRAFT.md) chỉ dùng để kiểm tra quy trình; không được coi là kết quả KITTI thật.

