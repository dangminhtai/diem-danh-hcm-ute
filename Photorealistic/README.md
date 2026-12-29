# Điểm Danh

**v1.0.1 (`v1.0.1-d1-104`)** · [Windows x64 · EXE](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.1-d1-104/DiemDanh.exe) · [Windows x64 · ZIP](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.1-d1-104/DiemDanh-v1.0.1-d1-104-Windows-x64.zip) · [Mở mã nguồn và build](BUILD.md)

**22:00 · Ngày 01/04.** Tài tỉnh dậy trên giường tầng phòng **D1-104** khi tiếng đồng hồ báo thức vang lên giữa căn phòng cúp điện. 14 cuộc gọi nhỡ, loạt tin nhắn từ *"Kẻ phiền phức"*, và tờ thời khóa biểu treo tường nhắc buổi kiểm tra giữa kỳ môn **Machine Learning** tại **A5-401**. Trong cơn vội vã sợ rớt môn, Tài lấy đèn pin và áo mưa lao ra mưa — bỏ quên điện thoại trên bàn.

Đây là game kinh dị sinh tồn góc nhìn thứ nhất, chơi đơn bằng tiếng Việt trên Windows 64-bit. Mọi nhân vật, sự kiện và nội thất từng phòng đều hư cấu.

## Chơi trên Windows

1. Mở **DiemDanh.exe** vừa tải (hoặc giải nén gói **ZIP** trước khi mở). Trò chơi chạy ngoại tuyến, không cần cài Godot hay Python.
2. Chọn **Bắt đầu cùng Tài**. Lượt chạy đầu có thể cần vài giây để tạo bộ nhớ đệm shader.
3. Sau khi bước xuống giường, nhìn vào đồng hồ báo thức trên bàn và nhấn **E** để tắt, xem điện thoại rồi nhấn **E** để đặt máy xuống. Lấy **đèn pin** trên bàn và **áo mưa** cạnh cửa.

Game có máu, tiếng động đột ngột, cảnh truy đuổi và đèn chớp. Có thể chỉnh âm lượng hoặc bật **Giảm rung và chớp sáng** trong **Thiết lập**.

Khi mở tủ điện, đối chiếu phiếu bảo trì với sơ đồ ngoài hành lang. Những gì Tài đã chép lại nằm trong **Sổ tay**.

## Điều khiển

| Phím | Thao tác |
| --- | --- |
| W A S D hoặc phím mũi tên | Di chuyển |
| Chuột | Nhìn quanh |
| Giữ Shift | Chạy, tiêu hao thể lực |
| Giữ Ctrl hoặc C | Cúi người |
| E hoặc chuột trái | Tương tác, đọc và đóng ghi chú |
| F | Bật hoặc tắt đèn pin |
| R hoặc chuột phải | Chớp đèn cản thực thể khi bị đuổi (hồi sau 15 giây) |
| H | Xem gợi ý |
| M | Mở bản đồ khu vực |
| Tab hoặc J | Sổ tay và túi đồ |
| 1–4 và Enter | Gạt cầu dao tủ điện và cấp điện |
| Esc | Tạm dừng hoặc quay lại |
| F11 và F3 | Đổi toàn màn hình và hiện FPS |

## Đồ họa và GPU

Game chạy bằng **Godot 4.8 (Forward+ / Vulkan)** và tự ưu tiên GPU rời (NVIDIA Optimus / AMD) trên máy có hai card đồ họa. Cả ba mức **Hiệu năng**, **Cân bằng** và **Cao** đều giữ nguyên độ phân giải render 100% sắc nét, chỉ thay đổi hiệu ứng ánh sáng/bóng đổ và mật độ mưa.

Nếu máy không hỗ trợ Vulkan, mở PowerShell tại thư mục chứa `DiemDanh.exe` và chạy:

```powershell
.\DiemDanh.exe --rendering-method gl_compatibility
```

## Lưu và chơi lại

Game tự lưu khi tìm được manh mối hoặc sang chặng mới. Khi tải lại, các cảnh thoáng qua đã gặp sẽ không lặp lại. Một cuộc truy đuổi đang diễn ra vẫn tiếp tục. Tệp lưu nằm tại `%APPDATA%\HCM-UTE\DiemDanh\tai-d104.cfg` (bản dự phòng `tai-d104.cfg.bak`). Chọn **Chơi từ đầu** và xác nhận sẽ thay thế mốc lưu hiện tại.

## Nguồn và giấy phép

Ảnh kỷ niệm trong phòng D1-104 được dựng và kết xuất bằng Blender Cycles. Hai giọng nhân vật hư cấu được tổng hợp bằng Sound và biên tập cho trò chơi.

- Engine: [Godot Engine 4.8](Game/Credits/Godot-LICENSE.txt) (MIT)
- Vật liệu & đạo cụ bổ sung: [Poly Haven CC0](Game/Credits/DiemDanh.txt)
- Dữ liệu bản đồ: © OpenStreetMap contributors (ODbL 1.0)
- Phông chữ: Be Vietnam Pro, Literata, Oswald ([Typography](Game/Typography))
