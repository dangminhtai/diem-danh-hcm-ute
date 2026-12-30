# Đêm ở A5 · v1.0.2-d1-104

Phạm vi là tuyến D1-104 đến cửa sổ tầng bốn trên Windows. Giữ bí mật chủ điện thoại và dừng trước diễn biến tiếp theo. Không ghi đè bản phát hành hay tệp Blender gốc.

## Kiểm tra trước khi phát hành

Godot 4.8 trên Linux, chế độ không cửa sổ, hồ sơ `qa-tai-d104.cfg` riêng. [Lệnh kiểm tra](../Photorealistic/BUILD.md) và [mã kiểm thử](../Photorealistic/Game/Scripts/check.gd). Các nhãn bên dưới phân biệt kết quả tự động và phần cần quan sát trên máy có màn hình.

| Ưu tiên | Cảnh | Kết quả |
|---|---|---|
| P1 | Từ D1-104 qua khu B đến A5-401 | Đã kiểm tra khóa thao tác đến khi đọc điện thoại, ngoái đầu, dấu chân sau khi tải mốc và câu nói trước thư viện. |
| P1 | Đọc sổ ba lần, lấy bút, xem sơ đồ và tủ điện | Đã kiểm tra đếm bài, hai lần đáp, ghế trượt và giữ nguyên sau khi tải mốc. Thử cả chọn sai mạch và cấp điện thành công. |
| P1 | Trở lại lớp, nhìn đồng hồ rồi tìm điện thoại | Đã kiểm tra 39 bóng ở cửa lớp, lớp kính trước kim giây, kim bật về, camera trở lại sau khi tạm dừng. [Ảnh Blender](../Photorealistic/Game/UI/clock_detail.jpg) cho thấy hai kim chỉ 02:14. Nhãn 02:15 biến mất cùng điện thoại. |
| P1 | Nhìn lại nền chiếu nghỉ | Đã thử đi tiếp ngay và dừng xem gót giày. Không thêm món đồ bắt buộc. Lưu rồi tải lại không phát lại tiếng giày. |
| P1 | Giọng nói, phụ đề và sổ tay | Đã thu tín hiệu thực từ bus Dialogue khi phát lời cầu cứu và tiếng đáp gần. Đã thử tắt phụ đề, chỉnh âm lượng, đọc lại khi tạm dừng và tiếp tục câu nói cũ. |
| P1 | Thang máy, ghế, búa và cửa sổ | Đã đi bộ tự động qua năm lượt thang máy, thử bị bắt, tải mốc, lấy búa, đập kính rồi tải lại đủ năm vật dụng. Kiểm tra EXE riêng trong [lần chạy Windows](https://github.com/dangminhtai/diem-danh-hcm-ute/actions/workflows/release.yml) trước khi đăng. |
| P2 | Menu và sổ tay | Đã kiểm tra vùng bấm, chuột và bàn phím ở 1024×768, 1280×720, 1366×768, 1440×900, 1600×900, 1920×1080 và 2560×1080. |
| P2 | Đồ họa | Đã kiểm tra tỷ lệ kết xuất 72%, 86%, 100% trên viewport. Còn cần đánh giá trực tiếp độ nét, ánh sáng, hướng tiếng bằng tai nghe, tên GPU và FPS trên máy Windows có màn hình. |

Không dùng ảnh Blender để đánh giá độ sáng trong Godot. Khi thử trên màn hình, đối chiếu lớp học với khung PXlK5z4uuo8 ở giây 150. Các đạo cụ phục vụ tình tiết do nhóm thiết kế, kích thước ước lượng.
