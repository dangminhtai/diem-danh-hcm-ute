# Điểm Danh

**v1.0.9 (`v1.0.9-d1-104`)** · [Windows x64 · EXE](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.9-d1-104/DiemDanh.exe) · [Windows x64 · ZIP](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.9-d1-104/DiemDanh-v1.0.9-d1-104-Windows-x64.zip) · [Mở mã nguồn và build](BUILD.md)

Liên thứ hai · Ba tiếng gõ

Cả hai lựa chọn trong vòng son đều đưa Tài tới chiếc bàn dưới mái vòm.
Gõ theo một nhịp bạn nhớ được. Khi tiếng gõ vọng về từ F1, lần theo
dây loa để tìm người mắc kẹt. Nhịp của bạn sẽ còn trở lại ở nhà xe.

Giải nén ZIP rồi mở Choi-ngay.cmd để chơi từ ghế đá với bản lưu riêng.
Dùng E để nâng kích, F để lật giấy ở bàn trộn, 1–3 để rút giắc.
Nhấn R trên bộ đàm để nhử kẻ bám theo. Dùng WASD hoặc phím mũi tên
để ráp vé rồi nhấn E. Mở M để xem đường, H để xem gợi ý.
Cổng F có mốc lưu riêng. Bạn vẫn đi lại và tương tác được ở đó.

**22:00 · Ngày 01/04.** Tài tỉnh dậy trên giường tầng phòng **D1-104** khi tiếng đồng hồ báo thức vang lên giữa căn phòng cúp điện. 14 cuộc gọi nhỡ, loạt tin nhắn từ *"Kẻ phiền phức"*, và tờ thời khóa biểu treo tường nhắc buổi kiểm tra giữa kỳ môn **Machine Learning** tại **A5-401**. Trong cơn vội vã sợ rớt môn, Tài lấy đèn pin và áo mưa lao ra mưa — bỏ quên điện thoại trên bàn.

Đây là game kinh dị sinh tồn góc nhìn thứ nhất, chơi đơn bằng tiếng Việt trên Windows 64-bit. Mọi nhân vật, sự kiện và nội thất từng phòng đều hư cấu.

## Chơi trên Windows

1. Mở **DiemDanh.exe** vừa tải (hoặc giải nén gói **ZIP** trước khi mở). Trò chơi chạy ngoại tuyến, không cần cài Godot hay Python.
2. Chọn **Bắt đầu cùng Tài**. Lượt chạy đầu có thể cần vài giây để tạo bộ nhớ đệm shader.
3. Sau khi bước xuống giường, nhìn vào đồng hồ báo thức trên bàn và nhấn **E** để tắt, xem điện thoại rồi nhấn **E** để đặt máy xuống. Lấy **đèn pin** trên bàn và **áo mưa** cạnh cửa.

Mở **Thiết lập**, chọn **Âm thanh** để chỉnh riêng giọng nói và phụ đề. Phụ đề mặc định bật. Chữ viết trên bàn và màn hình điện thoại vẫn nhìn thấy khi tắt phụ đề.

Game có máu, tiếng động đột ngột, cảnh truy đuổi và đèn chớp. Có thể chỉnh âm lượng hoặc bật **Giảm rung và chớp sáng** trong **Thiết lập**.

Khi mở tủ điện, đối chiếu phiếu bảo trì với sơ đồ ngoài hành lang. Nhấn **Tab** để xem lại sơ đồ. Sau khi nhìn kỹ đồng hồ trên bảng, thử đọc lại ghi chú của Tài ở những chỗ khác nhau.

## Sân mái vòm · 1.0.6

Ngay sau cú rơi từ cửa sổ A5, tìm đèn pin và dõi theo ánh đèn dầu ở hông nhà. Phụ đề chạy trong lúc chơi. Dùng **E** hoặc chuột trái để nhặt đồ, nắm tay và dán bùa. **F** bật tắt đèn, **H** xem gợi ý.

Khi nắm tay thầy, đi lùi qua vệt son. Giữ **E** rồi buông để thả, hoặc nhấn **E** một lần để nắm và một lần nữa để thả. Trong vòng son, rọi xuống cả hai phía. Khi quyết định, giữ chuột phải ở bên trái hoặc phải màn hình để soi lại. Chọn **1**, **2**, chuột trái hoặc phím mũi tên rồi nhấn **E**. Có thể suy nghĩ bao lâu tùy ý.

Bản thử Windows có lối vào nhanh **Choi-tu-cua-so.cmd**. Lối này dùng bản lưu riêng trong `tai-d104-san.cfg`. Để xem lại từ đầu đoạn rơi, mở danh sách mốc và chọn **Sau lớp kính**. Để chơi trọn tuyến, mở **DiemDanh.exe** bình thường.

### Sửa phụ đề khi chơi thử

Bản nguồn dùng [chapter2.txt](Game/Story/chapter2.txt) và [chapter3.txt](Game/Story/chapter3.txt). Khi chạy lối vào nhanh, có thể sửa bản UTF-8 cùng tên cạnh EXE. Giữ nguyên tiêu đề có số trong ngoặc vuông, tên người nói, dấu « — » và số lượt thoại mỗi cảnh. Sửa lời sau dấu gạch dài rồi nạp lại mốc. Nếu cấu trúc lệch, game báo và đọc bản nhúng. Các đoạn miêu tả dành cho biên kịch. Câu ở khung cửa thuộc phần đã thu âm.

Dựng lại trang phục và các sinh viên từ thư mục `Photorealistic` bằng `blender -b -P Tools/ritual_cast.py`. Tệp GLB đã có trong kho. Lệnh `godot --headless --path Game --fixed-fps 60 -- --qa=tai-court` thử riêng đoạn sân. Đổi thành `--qa=tai` để chạy từ ký túc xá tới cổng F hoặc `--qa=tai-carbon` để thử riêng Liên thứ hai, bao gồm thử sai và khôi phục bản lưu.

### Viết tiếp tại cổng F

Trong bản nguồn, đoạn [14] của `Game/Story/chapter3.txt` là điểm nối. Cảnh cổng F dùng mốc 22. Trong `Game/Scripts/relay.gd`, hàm `live_gate()` tăng `rattles` khi phía bên kia đã đáp xong. Có thể dùng lần đáp đầu tiên để dẫn sang một hành động mới. Biến `r.kept` ghi lựa chọn ở vòng son, `c.intervals` lưu hai khoảng nghỉ giữa ba tiếng gõ. Thêm hành động mới cần sửa mã và xuất lại game.

Chạy `blender -b -P Tools/relay_cast.py` từ thư mục `Photorealistic` để dựng lại Nhân, áo mưa, bộ đàm, loa và xe máy. Vị trí, chuyển động và tương tác nằm trong `Game/Scripts/relay_set.gd` và `Game/Scripts/relay.gd`.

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

Nhấn **F3** để xem GPU, FPS, trình kết xuất và mức thu phóng. Bản hiện tại dùng Godot 4.8 và ưu tiên Vulkan. Trên Forward+, chế độ **Hiệu năng** dựng cảnh ở 72%, **Cân bằng** 86% rồi dùng FSR để phóng lên. Chế độ **Cao** dùng 100% và TAA. Chữ và giao diện giữ nguyên độ phân giải.

Nếu máy không hỗ trợ Vulkan, mở PowerShell tại thư mục chứa `DiemDanh.exe` và chạy:

```powershell
.\DiemDanh.exe --rendering-method gl_compatibility
```

## Lưu và chơi lại

Game tự lưu khi tìm được manh mối hoặc sang chặng mới. Khi tải lại, các cảnh thoáng qua đã gặp sẽ không lặp lại. Một cuộc truy đuổi đang diễn ra vẫn tiếp tục. Tệp lưu nằm tại `%APPDATA%\HCM-UTE\DiemDanh\tai-d104.cfg` (bản dự phòng `tai-d104.cfg.bak`). **Chơi lại từ đầu** đưa Tài về lúc thức dậy ở D1-104. **Chọn mốc** mở lại một trong 16 chặng đã đi tới, với vật phẩm và sự kiện ở đầu chặng. Cả hai cách đều giữ bản lưu chính. Trong lượt chơi lại, mốc thử lại gần nhất được giữ đến khi về màn hình chính. Các chặng mới mở được lưu lâu dài. **Tiếp tục cùng Tài** trở lại bản lưu chính.

## Thu và thay thoại

Kịch bản dùng 29 lượt thoại và 2 tiếng thở. Khi thu lại, nghe câu trước và để nhân vật phản ứng theo tình huống. Thu riêng giọng khô, giữ hơi thở có chủ đích. Game tự thêm tiếng vọng cho tiếng gọi và làm giọng ngoài thang máy nghẹt dần khi cửa đóng.

| Tên tệp | Cách diễn |
| --- | --- |
| `missed.wav` | Vừa tỉnh ngủ, đếm lại số cuộc gọi. Đến chữ “nhỡ” mới nhận ra có chuyện. |
| `plea.wav` | Nói nhẹ “Nếu là anh…”, nghỉ một nhịp, rồi nói liền “cứu em” nhỏ dần. |
| `answer.wav` | Vừa nghe tiếng bút rơi. Hỏi khẽ “Ai vậy?” về phía bàn trống. |
| `hold_door.wav`, `inside.wav` | Một lần gọi với theo người sắp đóng cửa. Lần sau nói sát bên vai, bình thản. |
| `run.wav`, `window.wav` | Bật tiếng lúc bị túm. Khi nhìn xuống sân, đợi vài nhịp thở mới thốt ra “Cao quá…”. |

Đặt WAV đã chọn vào `Rebuilt/VoiceLab/dry`, đặt tên theo `LINES` trong [case.gd](Game/Scripts/case.gd). Từ thư mục gốc, chạy lệnh sau với Python có NumPy, SciPy và SoundFile.

```powershell
python Source/tai/prepare_dialogue.py Rebuilt/VoiceLab/dry Rebuilt/VoiceLab/mix
```

Nghe thử trong `mix`, rồi chỉ chép tệp OGG đã chọn vào `Photorealistic/Game/Audio/Voice`. Giữ nguyên tệp `.import`. Nếu nhịp câu thay đổi, chỉnh `CUES` theo tỉ lệ thời điểm bắt đầu cụm tiếp theo trên tổng thời lượng. Kiểm tra cả ở bàn học và khi nghe lại trong sổ tay. Giữ mẫu giọng và các lần thu thử ở thư mục riêng ngoài game.

## Nguồn và giấy phép

Ảnh kỷ niệm trong phòng D1-104 được dựng và kết xuất bằng Blender Cycles. Bút bi, điện thoại, đồng hồ kim và lớp kính nứt được dựng bằng Blender. Game phát thoại ngoại tuyến. Hai vai sinh viên dùng các bản thu dựng bằng [VieNeu-TTS](https://github.com/pnnbao97/VieNeu-TTS) và Sound, được biên tập theo từng cảnh. Tại bàn học và trong sổ tay, lời cầu cứu khớp với hai dòng chữ trên bàn. Tắt phụ đề vẫn giữ nguyên nét chữ và âm thanh.

- Engine: [Godot Engine 4.8](Game/Credits/Godot-LICENSE.txt) (MIT)
- Vật liệu & đạo cụ bổ sung: [Poly Haven CC0](Game/Credits/DiemDanh.txt)
- Dữ liệu bản đồ: © OpenStreetMap contributors (ODbL 1.0)
- Phông chữ: Be Vietnam Pro, Literata, Oswald ([Typography](Game/Typography))
