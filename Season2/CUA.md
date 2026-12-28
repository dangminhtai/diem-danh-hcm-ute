# Kiểm kê cửa và tuyến

Bản nền 7f97815. Mã ở cột ID là khóa logic hoặc tên kiểm kê theo khu. Tám phòng A11 có hình học, có thể đi bộ. Các điểm ngoài trời trong campus.gd chỉ cho biết đích dẫn đường. Những lối mở tự do trong cùng phòng không tự sinh sự kiện.

| Khu / ID | Trạng thái và căn cứ | Bên trong và lý do vào | Mở / thoát | Tập |
|---|---|---|---|---|
| Cổng A / guard, exit | Campus.json, story | Chốt, thẻ, sổ | Đi bộ, thoát sau 107 | A11 |
| A1 / entrance, lift | Campus + elevator.gd | Cabin riêng, không có toàn bộ tầng | Thẻ / gọi thang sau quyết định | A11 |
| 101, 102, 103, 104 | A11.glb, world.gd | Giảng đường, trực, máy, điện | Lối thông, quay hành lang | A11 |
| 105, 106, 108 | A11.glb | Lưu trữ, lớp, y tế | Lối thông, quay hành lang | A11 |
| 107 / keypad, deck | A11.json, routes.door | Phòng thu | Ba nhãn / cửa cũ | A11 |
| Sân A / Library | Grounds, field_site.teaching | Vỏ hai tầng, sân, nhịp cầu. Đích guide 7,−158 | Không có chuyển cảnh thư viện trong ca cũ | A11 |
| Sân / entry | Mô-đun mới. Sân và hành lang mô phỏng góc 103, 115 | Đi thẳng tới máy in | Dùng cửa, quay qua cùng ngưỡng | 1 |
| Quầy / read | 034, 065, 094 | Phòng đọc, đèn từng dãy | Kiểm ba vật tại quầy / đi ngược | 1 |
| Đọc / one | Công năng công bố, mặt bằng hư cấu | Ghế, số và chỗ trống | Khôi phục chữ, xem thử ký / ngược cửa | 1 |
| Nhóm 01 / two | Hư cấu | Nút nhấn và kính đối diện quầy | Lấy hai bằng chứng / ngược cửa | 1 |
| Nhóm 02 / cut | Hư cấu | Chốt về quầy | Bản sao giữ nút / qua lại tự do sau khi gài | 1 |
| Nhóm 03, 04 | Có thông tin phòng, chưa có lối chơi | Ngoài phạm vi hình học | Đóng | — |
| Lớp đối diện sân | Mặt dựng, ô sáng | Hai mạch đèn | Chưa mở | 2 |
| Hầm A1 | Tour 095, 123. Chưa có mesh chơi trong bản nền | Beehive | Chưa mở | 3 |
| KTX D, khu B–F, cổng B, E, F, Kỹ Xưởng | Grounds.glb, campus.gd | Vỏ, nhà xe và mái che có lối đi. Cửa mặt đứng trang trí | Chưa mở nội thất | 4 hư cấu riêng |
| Sân cây, miếu | Hư cấu | Điểm trả quyền ký | Chưa mở | 5 |

Luồng cũ đi từ interface.zone qua main._input, command, find_target và interact. stage điều khiển switch_level, elevator và world.build(Campus hoặc A11). routes dùng cùng hộp solid với va chạm. presence kiểm tra tầm nhìn, đường đi và tiếng động. haunting chỉ chạy ở sân. profile lưu night.cfg cùng bản dự phòng. Mùa 2 vào bằng scene độc lập để gỡ toàn bộ world cũ, giữ profile chỉ đọc. Mỗi cánh trượt có một mã, ô chắn và hai phía. Qua ngưỡng bằng chính CharacterBody3D. Vị trí quay lại an toàn là neo trong vùng, tách khỏi tọa độ cửa.

## Các ngưỡng đã đi qua theo cả hai chiều

Tọa độ cục bộ tính theo mét. Cửa vào rộng 2,6 m, bốn cửa còn lại rộng 2 m. Đứng cách cửa khoảng 1–2 m rồi dùng E. Trạng thái mở được ghi ngay khi trượt, khóa tương tác lại trên cánh đã mở. Vị trí phía sau mốc cố định tránh đặt nhân vật sát cánh cửa đang trượt.

| ID | X, Z | Hướng đi lần đầu | Thay đổi khi rời phòng |
|---|---|---|---|
| entry | 0, 0 | −Z từ sân | Tiếp cận máy in, ra sân phía +Z sau khi trả chìa |
| read | −5, −3.8 | −X từ quầy | Bật và thử đèn, giấy than mất nét chữ của Tú |
| one | −5, −18 | +X từ phòng đọc | Giữ số phiếu, lỗ trống và vị trí ghế vừa dịch |
| two | 5, −18 | +X từ nhóm 01 | Bản sao ở quầy lặp tay chậm 4 giây |
| cut | 5, −4.8 | −X từ nhóm 02 | Gài chốt, mở cả hai chiều, quầy cho ký hoặc đối chứng |

Điểm xuất hiện tách riêng trong Borrow.json mục anchors. Bản đồ trong game phản ánh năm khu của mô-đun. Không mở cửa Library trong ca A11. Lối sang mùa mới ở menu chính. Ở bản nền, phòng hiển thị trong A11 có đường qua hành lang, các bảng hiệu mặt đứng còn lại chưa có cơ chế vào nhà. Không có bằng chứng đủ để xếp một căn phòng nhóm có sẵn nhưng chỉ thiếu cửa. Cả hai phòng nhóm của tập này được dựng mới. Mọi góc tour và phần suy đoán có trong NGUON.md.
