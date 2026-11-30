# Day 16 - Đề E: Kế hoạch nhóm

## 1. Thông tin nhóm

- **Hùng**: Lead, thiết kế thí nghiệm và tổng hợp báo cáo.
- **Xuân Anh**: Phụ trách dữ liệu và mapping.
- **Thư cute**: QA, kiểm tra annotation và tính kết quả.

## 2. Mục tiêu bài E

Nhóm cần chứng minh rằng việc chuyển nhãn từ bộ dữ liệu nguồn sang bộ dữ liệu đích phải kiểm tra đủ ba yếu tố:

1. Tên lớp có được ánh xạ đúng không.
2. Bounding box có còn hợp lệ và giữ đúng tọa độ không.
3. Các trường hợp đặc biệt như `DontCare`, lớp không rõ, box chạm biên hoặc box lỗi có được xử lý đúng không.

Nhóm sẽ so sánh hai phương pháp trên **cùng một tập annotation**:

- **Baseline**: chỉ đổi tên lớp.
- **Proposed**: ánh xạ lớp, kiểm tra box, xử lý vùng bỏ qua và đánh dấu các ca cần `review` hoặc `blocked`.

Kết quả của mỗi phương pháp sẽ được so với dòng `expected`, tức là kết quả đúng đã được nhóm chốt trước khi đánh giá.

## 3. Ví dụ quy tắc chuyển nhãn ban đầu

Nhóm có thể bắt đầu bằng quy tắc sau và chỉ thay đổi nếu dữ liệu thực tế yêu cầu:

| Lớp nguồn | Lớp đích | Trạng thái | Quy tắc |
|---|---|---|---|
| `pedestrian` | `person` | `converted` | Giữ nguyên bounding box hợp lệ |
| `car` | `vehicle` | `converted` | Giữ nguyên bounding box hợp lệ |
| `DontCare` | để trống | `review` | Đặt `ignore=true`, không gán lớp đích |
| `unknown_class` | để trống | `blocked` | Không có quy tắc chuyển an toàn |

Các ca nên có trong bộ kiểm thử:

- ít nhất 2 lớp nguồn;
- ca bình thường;
- ca `DontCare`;
- ca box chạm biên ảnh;
- ca box vượt kích thước ảnh;
- ca box sai, ví dụ `x1 >= x2`;
- ca lớp không biết;
- ca cần xem xét thủ công.

## 4. Cách tính kết quả

Với mỗi `annotation_id`, cần có:

- một dòng `method=baseline`;
- một dòng `method=proposed`;
- một dòng `method=expected` cho các ca biên hoặc các ca cần đáp án chuẩn.

Chỉ số chính:

```text
tỷ lệ khớp = số annotation có kết quả giống expected / tổng số annotation
```

Ngoài tỷ lệ khớp, báo cáo cần có:

- số annotation `converted`;
- số annotation `review`;
- số annotation `blocked`;
- số lỗi bounding box;
- tỷ lệ ca biên khớp expected;
- ít nhất một ví dụ sai của baseline hoặc proposed;
- tử số và mẫu số, không chỉ ghi phần trăm.

Ví dụ cách báo cáo:

```text
Baseline: 6/10 ca đúng = 60%.
Proposed: 9/10 ca đúng = 90%.
Cải thiện: +30 điểm phần trăm.
```

Đây chỉ là format minh họa; nhóm phải thay bằng số liệu thật.

## 5. Phân công công việc

### Hùng - Lead

Hùng chịu trách nhiệm giữ mục tiêu chung và ghép kết quả của hai bạn còn lại.

Việc cần làm:

1. Đọc lại [README đề E](./README.md) và các tiêu chí trong PDF.
2. Chốt hai lớp đích, ví dụ `person` và `vehicle`.
3. Chốt định nghĩa của `converted`, `review`, `blocked`.
4. Chốt dung sai pixel trong `tolerance_px`.
5. Chốt danh sách ca kiểm thử trước khi chạy baseline/proposed.
6. Kiểm tra Xuân Anh lập mapping đúng với quy tắc đã thống nhất.
7. Kiểm tra Thư cute tính điểm đúng.
8. Điền và hoàn thiện [submission.json](./submission.json).
9. Viết phần mục tiêu, phương pháp, kết quả, hạn chế và đóng góp thành viên.
10. Chuẩn bị phần thuyết trình: nhóm đang giải quyết vấn đề gì, baseline là gì, proposed tốt hơn ở đâu.

Sản phẩm Hùng bàn giao:

- quy tắc mapping đã chốt;
- danh sách ca kiểm thử;
- [submission.json](./submission.json) hoàn chỉnh;
- phần kết luận và báo cáo cuối.

### Xuân Anh - Dữ liệu và mapping

Xuân Anh chịu trách nhiệm đảm bảo dữ liệu có nguồn gốc rõ và quy tắc chuyển nhãn có thể giải thích.

Việc cần làm:

1. Xác định các sample được dùng trong thử nghiệm.
2. Kiểm tra nguồn, quyền sử dụng và quyền chia sẻ dữ liệu.
3. Điền [data_manifest.csv](./data_manifest.csv).
4. Lập [evidence/mapping.csv](./evidence/mapping.csv).
5. Ghi rõ phiên bản quy tắc, ví dụ `v1`.
6. Kiểm tra tất cả `source_class` trong annotations đều có trong mapping hoặc được đánh dấu là `review/blocked`.
7. Gửi cho Hùng danh sách mapping cuối cùng.

Sản phẩm Xuân Anh bàn giao:

- [data_manifest.csv](./data_manifest.csv);
- [evidence/mapping.csv](./evidence/mapping.csv);
- bảng giải thích ngắn cho từng quy tắc mapping;
- danh sách các lớp chưa xử lý được.

### Thư cute - QA và tính điểm

Thư cute chịu trách nhiệm kiểm tra annotation độc lập và tính kết quả.

Việc cần làm:

1. Tạo hoặc kiểm tra các ca bình thường và ca biên.
2. Chốt dòng `expected` trước khi xem kết quả của baseline/proposed.
3. Điền [evidence/annotations.csv](./evidence/annotations.csv).
4. Tạo đủ dòng `baseline` và `proposed` cho từng `annotation_id`.
5. Kiểm tra các điều kiện box:
   - `x1 < x2`;
   - `y1 < y2`;
   - box không vượt ảnh nếu trạng thái là `converted`;
   - `width` và `height` đúng với ảnh.
6. Kiểm tra `ignore`, `target_class` và `status` có nhất quán.
7. Tính tỷ lệ đúng của baseline và proposed.
8. Ghi ít nhất một ca sai và giải thích nguyên nhân.
9. Gửi bảng kết quả cho Hùng kiểm tra lần cuối.

Sản phẩm Thư cute bàn giao:

- [evidence/annotations.csv](./evidence/annotations.csv);
- bảng tính kết quả;
- danh sách lỗi phát hiện được;
- một ví dụ minh họa cho điểm mạnh hoặc điểm yếu của proposed.

## 6. Quy trình làm việc chung

### Giai đoạn 1 - Chốt thiết kế

Hùng đưa ra quy tắc ban đầu. Xuân Anh kiểm tra mapping có phù hợp dữ liệu không. Thư cute kiểm tra các quy tắc đó có tạo ra ca kiểm thử đo được không.

Không được điền kết quả trước khi thống nhất `expected`.

### Giai đoạn 2 - Chuẩn bị bằng chứng

Thứ tự nên làm:

1. Xuân Anh hoàn thành manifest và mapping.
2. Thư cute lập annotations và expected.
3. Hùng kiểm tra tính nhất quán giữa ba file.

### Giai đoạn 3 - Chạy và tính điểm

1. Chạy baseline.
2. Chạy proposed.
3. So sánh cả hai với expected.
4. Tính số đúng, số sai và tỷ lệ.
5. Ghi lại một ca sai cụ thể.

### Giai đoạn 4 - Hoàn thiện bài nộp

Kiểm tra bốn phần:

- JSON có đúng `track=E`, `status` và protocol không.
- Manifest có đủ sample được dùng không.
- Mapping có bao phủ các lớp nguồn không.
- Annotations có đủ baseline/proposed/expected và tọa độ hợp lệ không.

## 7. Checklist trước khi nộp

- [ ] Có ít nhất 2 lớp đích.
- [ ] Có cùng một tập sample cho baseline và proposed.
- [ ] Có ca bình thường và ca biên.
- [ ] Có ít nhất một quy tắc `review` hoặc `blocked` có lý do.
- [ ] Có dòng `expected` cho ca biên.
- [ ] Không có box hợp lệ nào bị thiếu tọa độ.
- [ ] `DontCare` được xử lý nhất quán.
- [ ] Tất cả sample trong evidence có mặt trong manifest.
- [ ] Có quyền sử dụng hoặc trạng thái quyền rõ ràng.
- [ ] Có tử số/mẫu số của từng tỷ lệ.
- [ ] Có ít nhất một ví dụ sai.
- [ ] Có phần phân công đóng góp của Hùng, Xuân Anh và Thư cute.

## 8. Prompt chung cho agent của từng thành viên

Có thể copy prompt tương ứng bên dưới và gửi cho agent riêng.

### Prompt cho agent của Hùng

```text
Tôi là Hùng, lead của nhóm 3 người làm Day 16 - đề E.
Nhóm đang nghiên cứu việc chuyển annotation từ bộ dữ liệu nguồn sang bộ dữ liệu đích.

Mục tiêu là so sánh:
1. Baseline: chỉ đổi tên lớp.
2. Proposed: ánh xạ lớp, kiểm tra bounding box, xử lý DontCare/lớp không rõ và đánh dấu review hoặc blocked.

Nhóm có ba người:
- Hùng: lead, thiết kế thí nghiệm và tổng hợp báo cáo.
- Xuân Anh: dữ liệu và mapping.
- Thư cute: QA, annotation và tính điểm.

Hãy giúp tôi:
- kiểm tra thiết kế thí nghiệm có công bằng không;
- đề xuất 8-12 ca kiểm thử gồm ca thường và ca biên;
- kiểm tra submission.json có đủ mục không;
- gợi ý cách giải thích kết quả và một ca sai;
- không tự bịa số liệu thật khi nhóm chưa cung cấp dữ liệu.

Hãy trả lời bằng checklist hành động cụ thể cho lead.
```

### Prompt cho agent của Xuân Anh

```text
Tôi là Xuân Anh, phụ trách dữ liệu và mapping trong nhóm Day 16 - đề E.

Bài làm chuyển annotation từ lớp nguồn sang lớp đích. Quy tắc dự kiến:
- pedestrian -> person, converted;
- car -> vehicle, converted;
- DontCare -> không có target_class, review, ignore=true;
- unknown_class -> blocked.

Tôi chịu trách nhiệm:
- data_manifest.csv;
- evidence/mapping.csv;
- quyền sử dụng dữ liệu;
- kiểm tra mọi source_class đều có quy tắc hoặc được đánh dấu review/blocked.

Hãy giúp tôi kiểm tra mapping, phát hiện quy tắc mâu thuẫn và đề xuất nội dung cho mapping.csv.
Không tự bịa source_class hoặc sample_id nếu chưa có dữ liệu thật.
```

### Prompt cho agent của Thư cute

```text
Tôi là Thư cute, phụ trách QA cho nhóm Day 16 - đề E.

Nhóm so sánh baseline chỉ đổi tên lớp với proposed có mapping + kiểm tra bounding box + xử lý review/blocked.
Tôi cần lập evidence/annotations.csv với các dòng baseline, proposed và expected.

Hãy giúp tôi:
- thiết kế bộ 8-12 ca kiểm thử;
- kiểm tra x1 < x2, y1 < y2 và giới hạn width/height;
- kiểm tra status, target_class và ignore có nhất quán không;
- tính số đúng/mẫu số và tỷ lệ khớp expected;
- tìm một ca sai để đưa vào báo cáo.

Expected phải được chốt trước khi đánh giá baseline/proposed.
Không tự bịa kết quả thật khi chưa có annotation cụ thể.
```

## 9. Câu giải thích ngắn để cả nhóm cùng nhớ

Nhóm không chỉ đổi tên `pedestrian` thành `person`. Nhóm đang kiểm tra xem một nhãn từ hệ thống nguồn có được chuyển sang hệ thống đích một cách đúng nghĩa hay không: đúng lớp, đúng box, đúng trạng thái bỏ qua và an toàn đối với các trường hợp không rõ.

