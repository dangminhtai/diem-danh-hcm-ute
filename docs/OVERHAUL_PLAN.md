# Điểm Danh • kế hoạch dựng và kiểm thử

Nguồn là main b07c695, Godot 4.8 stable. Mốc cuối là khung kính vỡ. Bản thảo D1-104 trong Storyboard/COT_TRUYEN_MOI_TAI_D1-104.txt được ưu tiên khi bộ 11 tài liệu cũ khác tuyến. Phạm vi là Photorealistic/Game. Giữ mô hình trường, dữ liệu nguồn, ảnh đôi và các bản phát hành.

## Luồng phụ thuộc

| Chủ sở hữu | Đầu vào | Bên sử dụng và điểm phải bảo vệ |
|---|---|---|
| Main.tscn, main.gd | phím, trạng thái, thời gian | walker, director, guide, interface. Chỉ chuyển mốc khi tương tác hợp lệ |
| world, campus, atmosphere, finishes | GLB, vật liệu và tọa độ | va chạm, ánh sáng, góc nhìn, bàn và điểm tương tác |
| case, interface, handset | lời, chứng cứ, mức trợ giúp | sổ tay, trang đọc, HUD, phụ đề, accessibility |
| director, presence | tư thế, vị trí và trí nhớ | tiếng động, lần nhìn thấy đầu, truy đuổi |
| soundscape, thoại | mức ưu tiên, ngữ cảnh | loa riêng, âm không gian, phát lại, tạm dừng |
| lift_cabin và bộ điều khiển | nút bấm, thời gian, số chuyến | cổng ghế nghỉ, lưu sau khi ra cabin |
| story_memory, profile | trạng thái sau hành động | lưu schema 1, bản dự phòng, mốc chơi lại tách biệt |
| check | phím giả lập, vật lý, bus âm thanh | hồi quy cho mỗi thay đổi, test trên profile riêng |

## Nhật ký

- [x] Audit. Hai checkout cũ giữ nguyên. Nhánh cục bộ overhaul/diem-danh. Banc thử gốc riêng. 37 tệp, nghe đối chiếu cả b632387. Lỗi biển quá tải tái hiện ở 60 fps. Bố cục 2899, âm thanh 15.
- [x] Cabin, recovery, thử pause và ổn định số tầng.
- [x] Tiếng Tài, hàng đợi, phản ứng đầu tiên và không gian.
- [x] Điều tra, nhịp kinh dị, tủ điện, bút và truy đuổi.
- [ ] Hồi quy, đóng gói và bàn giao. Đẩy nhánh riêng theo yêu cầu mới, giữ nguyên main và release.
