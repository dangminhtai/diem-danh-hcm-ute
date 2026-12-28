# Điểm Danh

**v1.1.1** · [Windows x64 · EXE](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.1.1/DiemDanh.exe) · [Android ARM64 · APK](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.1.1/DiemDanh-v1.1.1-Android-arm64.apk) · [Mở mã nguồn và build](BUILD.md) · [Video v1.0.0](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.0/DiemDanh-v1.0.0-Gameplay.mp4)

02:17. Cổng trường vẫn mở, đài ở chốt bảo vệ vẫn rè. Trong sổ của một lớp có 41 sinh viên, ai đó vừa viết thêm dòng thứ 42.

Đây là game kinh dị sinh tồn góc nhìn thứ nhất, chơi đơn bằng tiếng Việt. Một ca trực đưa người chơi qua cổng Võ Văn Ngân, sân trước, sảnh A1, thang máy và tám phòng ở dãy A11. Những nhân vật, biến cố và vị trí phòng trong câu chuyện đều hư cấu.

Trước khi quẹt thẻ ở A1, nhấn **M** hoặc chạm **Bản đồ** để [khám phá sân trường](CAMPUS.md). Xem [hướng dẫn Android](../.apk/README.md) để cài APK và chơi bằng cảm ứng.

## Chơi trên Windows

1. Mở **DiemDanh.exe** vừa tải. Với [bản ZIP](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.1.1/DiemDanh-v1.1.1-Windows-x64.zip), giải nén trước khi mở. Nếu tự dựng từ mã nguồn, tệp nằm trong `Photorealistic\Build`. Game chơi ngoại tuyến, không cần cài Godot, Python hay tải thêm dữ liệu.
2. Chọn **Ca trực mới**. Lượt đầu có thể cần thêm thời gian để tạo bộ nhớ đệm đồ họa.
3. Đi qua lối rộng dưới cổng, rẽ phải, tìm chiếc đài trên bàn có đèn vàng. Nhìn vào bàn và nhấn **E** để lấy thẻ. Mở **Tab** khi cần xem đường.

Game có tiếng động đột ngột, cảnh bị truy đuổi và đèn chớp. Có thể chỉnh âm lượng hoặc bật **Giảm rung và chớp sáng** trong **Thiết lập** trước khi chơi. Tùy chọn này giảm cường độ hiệu ứng, vẫn còn một số thay đổi ánh sáng.

## Điều khiển

| Phím | Thao tác |
| --- | --- |
| W A S D hoặc phím mũi tên | Di chuyển |
| Chuột | Nhìn quanh |
| Giữ Shift | Chạy, tiêu hao thể lực |
| Giữ Ctrl hoặc C | Cúi và bước nhẹ |
| E hoặc chuột trái | Tương tác, vào và rời tủ |
| F | Bật hoặc tắt đèn pin |
| R hoặc chuột phải | Chớp đèn về phía thực thể, hồi sau 15 giây |
| M | Ngoài trời, chọn điểm đến hoặc trở về mục tiêu ca trực |
| Tab hoặc J | Xem sơ đồ, mục tiêu, hồ sơ và nghe lại băng đã nhặt |
| 1–4 và Enter | Gạt từng cầu dao và thử cấp điện |
| 0–9, Backspace và Enter | Nhập, xóa và xác nhận mã cửa |
| Esc | Tạm dừng hoặc quay lại |
| E, Esc, Enter hoặc Space khi đi thang máy | Bỏ qua cảnh chuyển sau nửa giây đầu |
| F11 và F3 | Đổi toàn màn hình và hiện số khung hình mỗi giây |

Menu dùng chuột hoặc các phím mũi tên và Enter. Dùng trái/phải để đổi giá trị trong Thiết lập. Khi đọc tài liệu, mở sổ hoặc giải đố, hoạt động truy đuổi tạm dừng.

## Mẹo sống sót

- Để ý tiếng bước chân, các biển phòng, tủ có nhãn ẨN NẤP và cửa thứ hai của phòng học. Chạy nhanh cũng gây nhiều tiếng động.
- Nếu bị phát hiện, chớp đèn thẳng vào thực thể rồi cắt tầm nhìn. Tủ không thể bảo vệ người chơi khi bị nhìn thấy ở cự ly quá gần hoặc trong cuộc rượt đuổi cuối.
- Đọc nhãn băng trong sổ tay. Mã cửa thay đổi mỗi ca mới. Có **ba nhánh ở A11** cùng dẫn đến thư viện. Tìm đủ hồ sơ sẽ mở thêm lựa chọn.
- Có thể đổi giữa **Cốt truyện**, **Sinh tồn** và **Ác mộng** ngay trong ván. **Sinh tồn** là mặc định. Nếu máy giật, chọn **Hiệu năng**. Nếu muốn hình ảnh rõ hơn, chọn **Cao**.

## Nếu gặp lỗi đồ họa

Game ưu tiên Vulkan. Nếu không lên hình, đóng game rồi mở PowerShell tại thư mục chứa `DiemDanh.exe` và thử lệnh dưới đây. Chế độ OpenGL có thể làm ánh sáng, sương và khử răng cưa khác hình mặc định.

```powershell
.\DiemDanh.exe --rendering-method gl_compatibility
```

## Lưu và chơi lại

Game tự lưu khi hoàn thành mục tiêu, nhặt băng hoặc tìm hồ sơ. **Tiếp tục** và **Thử lại** đưa người chơi về điểm an toàn của chặng gần nhất. Mã khóa, đồ đã nhặt và các hồ sơ A11 đã mở được giữ lại. Qua cổng A, nhiệm vụ tiếp tục ngay trên sân. Trả chìa ở thư viện rồi tìm ô cửa sáng để điều tra mặt B của cuộn băng.

Tệp lưu nằm trong `%APPDATA%\HCM-UTE\DiemDanh\night.cfg`. Bản dự phòng là `night.cfg.bak`. Chọn **Ca trực mới** và xác nhận sẽ thay tiến độ hiện tại, vẫn giữ các hồ sơ A11. Các lượt kiểm thử tự động dùng tên tệp riêng.

## Phạm vi và nguồn

Bản **Photorealistic** giữ kiến trúc nhận diện của [bộ mô hình gốc](../HCM_UTE.glb), bổ sung vật liệu PBR, bề mặt ướt, đèn động, sương, mưa và nội thất. Hình học ở xa vẫn có những phần giản lược. Bản chơi tập trung vào tuyến ca trực, chỉ mở các khu vực phục vụ cốt truyện. Sơ đồ không dùng để chỉ đường ngoài đời.

Mã chạy bằng [Godot Engine](https://godotengine.org/license/). Vật liệu và đạo cụ bổ sung sử dụng [tài nguyên CC0 của Poly Haven](https://polyhaven.com/license). Danh mục từng tài nguyên nằm trong [ghi công](Game/Credits/DiemDanh.txt), cùng [giấy phép Godot](Game/Credits/Godot-LICENSE.txt) và [thông báo bên thứ ba](Game/Credits/Godot-COPYRIGHT.txt). Âm nhạc, môi trường và hiệu ứng gốc được tạo bằng Sound, biên tập và phối cùng âm thanh tổng hợp. Các đoạn băng có tiếng động và giọng méo, phần lời kể được thể hiện bằng văn bản.

Bản Windows x64 chưa ký chứng thư phát hành. Đối chiếu mã SHA-256 của phiên bản 1.1.1 với [SHA256SUMS.txt](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.1.1/SHA256SUMS.txt). Xem [báo cáo thử nghiệm phiên bản 1.0.0](QA/report.md) để biết cấu hình đã chạy bản trước.
