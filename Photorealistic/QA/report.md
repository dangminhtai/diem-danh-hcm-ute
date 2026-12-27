# Kiểm thử Điểm Danh 1.0

Ngày 27/12/2026 trên Windows x64, NVIDIA GeForce RTX 3050 Ti Laptop GPU 4 GB, RAM 16 GB. Phiên bản dùng Godot 4.8 stable, Vulkan 1.4 và Forward+.

**PASS · 156/156 kiểm tra trong 11 nhóm.** [Bản EXE](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.0/DiemDanh.exe) có kích thước 258.559.048 byte, xấp xỉ 246,6 MiB. SHA-256 `e61a9cfb88b032449b181127a956527d2be2501552cc846b25114f08d782592c`.

Trình kiểm tra chép riêng tệp EXE vào thư mục tạm trống, đối chiếu mã băm và mở tiến trình mới cho từng nhóm. Các tiến trình đều thoát với mã 0, nhật ký của 11 nhóm không báo lỗi hoặc cảnh báo. Sau khi đặt vào Build, tệp được kiểm tra lại mã băm và định dạng PE x64. Xem [bản ghi phát hành](release/verification.json) và [đối chiếu tài nguyên](files.json).

## Kết quả theo trường hợp

Chạy lại theo [hướng dẫn build](../BUILD.md#kiểm-tra). Cột đầu dẫn đến nhật ký có các bước và kết quả từng phép thử. Phân loại P0/P1 thể hiện mức ưu tiên kiểm thử. Mức độ lỗi của các dòng đạt là N/A.

| Nhóm | Kỳ vọng và cách thử | Thực tế | Kết quả |
| --- | --- | --- | --- |
| [Lưu trữ](release/storage.log) · P0 | Ghi, đọc lại, tạo bản lưu thiếu mã, thử dữ liệu sai kiểu hoặc thiếu băng | Khôi phục đúng mốc trước, giữ dự phòng, loại 7 mẫu không hợp lệ | PASS 16/16 |
| [Chỉ đường](release/navigation.log) · P1 | Đặt người chơi ở cổng, trong và ngoài phòng, đổi mục tiêu, kiểm tra đường nhìn | Chọn đúng đích và điểm đi tiếp, bỏ băng đã nhặt | PASS 14/14 |
| [Sinh tồn](release/systems.log) · P0 | Kích hoạt AI, chớp đèn, tạm dừng, để bị bắt, tải mốc và trốn trong tủ | Phát hiện, hồi đèn, dừng AI, chết, hồi sinh, ẩn nấp và hai nhánh kết thúc hoạt động | PASS 14/14 |
| [Đi hết game](release/route.log) · P0 | Bắt đầu ở cổng, lấy thẻ, lên bậc A1, giải hai khóa, nhặt đủ băng và hồ sơ, tới 107 rồi thoát | Đến được kết thúc Tan học. Đi bộ và chạy bằng vật lý qua 6.304 nhịp điều khiển, hai lần trốn và một lần chớp trúng | PASS 40/40 |
| [Mở lại](release/resume.log) · P0 | Đóng tiến trình sau lượt chơi rồi mở EXE mới, đọc mốc từ đĩa | Khôi phục chặng 6, ba băng, ba hồ sơ và kết thúc đã mở | PASS 3/3 |
| [Điều khiển](release/controls.log) · P0 | Gửi sự kiện phím, chuột, đổi tùy chọn, hủy ghi đè, nghe lại băng | Đúng trạng thái giao diện, đèn, cúi/chạy, mốc cũ và thiết lập khi đọc lại | PASS 24/24 |
| [Giao diện](release/review.log) · P1 | Mở từng màn chơi và câu đố, lưu ảnh qua bộ dựng hình | 18 ảnh, tương tác, thứ tự công tắc, mã cửa và lựa chọn cuối hoạt động | PASS 11/11 |
| [Cảnh 3D](release/graphics.log) · P1 | Dựng mức Cao 1600×900, kiểm tra thay đổi trong cảnh và camera | Thẻ biến mất, cần gạt đúng, xe lăn qua cửa, camera bắt và màn thua hoạt động | PASS 5/5 |
| [Thang máy](release/cinema.log) · P1 | Đi vào và quay ra, kiểm tra bảng số, cửa trượt, bóng người, bỏ qua bằng E | Đến đúng khu vực và trả quyền điều khiển ở cả hai chiều | PASS 8/8 |
| [Âm thanh](release/soundcheck.log) · P1 | Bật bộ trộn, phát/dừng ba băng, chạy cảnh bị bắt, thu tín hiệu trong game | Bản thu stereo 44.100 Hz dài 11,889 giây, đỉnh −4,75 dBFS, RMS −25,45 dBFS | PASS 9/9 |
| [Khung hình](release/perf.json) · P1 | Dựng cổng, sân, hành lang và cảnh truy đuổi trên ba mức đồ họa | Thu đủ 12 mẫu, mỗi mẫu 135 khung sau 45 khung làm nóng | PASS 12/12 |

## Kiểm tra bổ sung

Hai lượt sau được ghi riêng, không cộng vào 156 phép thử ở bảng trên.

- **OpenGL 3.3 · PASS 11/11**. Ép chạy chế độ Compatibility trên cùng GPU. Đã kiểm tra tương tác và xuất 18 ảnh, gồm [hành lang](fallback/gl_compatibility/08_Hall.png). [Nhật ký](fallback/gl_compatibility/review.log) ghi một cảnh báo về hiệu ứng khử răng cưa trong không gian màn hình. Hành lang sáng hơn, sương và ánh sáng khác bản Vulkan. Chưa thử cơ chế tự chuyển trình dựng hình khi thiếu Vulkan.
- **[Đoạn chơi thử](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.0/DiemDanh-v1.0.0-Gameplay.mp4) · PASS 5/5 mốc quay**. Quay từ EXE bằng MovieWriter, có chuyển cảnh giữa các địa điểm. Đã giải mã toàn bộ 846 khung hình H.264 ở 1440×810, 30 khung/giây, nghe lại tiếng AAC stereo 48 kHz và kiểm tra đoạn kết. Hình dài 28,2 giây, lệch độ dài tiếng 2 ms. [Thông tin tệp](footage/clip.json) lưu mã băm của clip và EXE. [Ảnh trích đoạn](footage/contact.jpg) có hai khung tối khi chuyển vào thang máy và kết thúc.

## Phạm vi bằng chứng

- Lượt `route` điều khiển hướng chạy và gửi lệnh tương tác qua mã thử, sử dụng cùng va chạm, năng lượng, AI và kiểm tra tầm nhìn trong game. Chỉ các lần chuyển khu vực theo cốt truyện mới đổi khu chơi. Hai nhánh Vắng mặt và Có mặt được kiểm tra riêng từ trạng thái dựng sẵn. Chưa đi toàn tuyến độc lập ba lần.
- Đã chụp 43 khung hình qua Godot. Kho mã nguồn lưu tám ảnh đại diện của bản Vulkan. Đã xem trực tiếp các góc chính gồm [cổng](release/B_Main_gate.png), [sân](release/D_Courtyard.png), [thang máy](release/Cab3_Opening.png), [phòng học](release/H_Class.png), [phòng máy](release/I_Lab.png), [hành lang](release/G_Corridor.png) và [sổ tay](release/T_Labels.png).
- [Tín hiệu stereo](release/mix.wav) lấy từ bus âm thanh của game qua trình âm thanh Dummy. Đã nghe lại mẫu và giải mã 39 tệp OGG, kiểm tra biên độ và cờ lặp. Không thu micro hoặc thử thay đổi âm lượng hệ thống. 118 tệp nguồn tải về được đối chiếu với danh mục tài nguyên.
- Phép đo hiệu năng dùng cửa sổ ngoài màn hình 1440×810, tắt VSync. Tốc độ ghi được thay đổi theo việc Windows giới hạn cửa sổ chạy nền. Ở cùng cảnh hành lang mức Cân bằng, lượt vẽ trung bình từ 3.369 ở [lần đầu](gpu_initial/bench.json) còn 1.776 ở [bản đóng gói](release/perf.json). Phép thử xác nhận thu được khung hình trên cả ba thiết lập. Không dùng kết quả này để cam kết FPS khi chơi ở cửa sổ đang được chọn.

## Lỗi đã xử lý và giới hạn

| Mức | Cách tái hiện, mong đợi và quan sát | Trạng thái |
| --- | --- | --- |
| Cao · P0 | Đi từ đường giữa sân lên sảnh A1. Lượt đầu [mắc ở bậc cuối](ramp-before.log). Thu ngắn tấm va chạm tại chiếu nghỉ, kiểm tra lại lên được sảnh và đi hết game | PASS sau sửa |
| Vừa · P1 | Đứng trong phòng khác bên mục tiêu. Chỉ dẫn thẳng có thể trỏ qua tường. Đã dùng lưới đường đi và kiểm tra khoảng trống hai bên người | PASS sau sửa |
| Vừa · P1 | Khi dữ liệu lưu thiếu mã cửa, cần đọc dự phòng thay vì truy cập trường bị thiếu. Đã thử bằng tệp riêng và đọc lại sau phục hồi | PASS sau sửa |
| Thấp · P2 | Khởi động từ mã nguồn trước khi nhập tệp tiếng nước mới. Godot báo thiếu tài nguyên. Nhập lại, kiểm tra 39 âm thanh, xuất EXE mới | PASS sau sửa |
| N/A | Thiết bị khác, máy không có GPU tương thích, loa/tai nghe vật lý, Alt+Tab, chuột thật bị khóa vào cửa sổ, các tỉ lệ màn hình đặc biệt và toàn bộ tuyến ở hai độ khó còn lại | NOT TESTED |

Bản phát hành chưa ký chứng thư. Chưa có kiểm thử trải nghiệm bởi người chơi độc lập. Đây là game đơn, không có dịch vụ mạng hoặc tính năng nhiều người chơi cần kiểm thử.
