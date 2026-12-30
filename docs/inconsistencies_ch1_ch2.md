# Báo cáo rà soát các điểm không nhất quán khi nối Chương 1 sang Chương 2 (`v1.0.5` / commit `46445fd`)

Tài liệu này tổng hợp toàn bộ những điểm **thực sự không đồng nhất** giữa **Chương 1** (`D1-104 → Cửa sổ tầng 4 A5`, `stage 0..15`) và **Chương 2 — Kẻ theo sau** (`Cú rơi cửa sổ → Sân mái vòm`, `ritual.gd` + `ritual_set.gd` + `chapter2.txt`), đối chiếu trực tiếp trên mã nguồn và 9 ảnh render thực tế từ engine Godot 4.8.

---

## 1. Thiết lập người chơi (Settings & Accessibility) bị lệch hoặc vô hiệu hóa

### 1.1. Cài đặt `Phụ đề: Tắt` (`settings.subtitles`) bị bỏ qua hoàn toàn ở Chương 2
- **Chương 1** (`Photorealistic/Game/Scripts/interface.gd:821`): Hàm `subtitle()` kiểm tra `if not game.settings.subtitles or text.is_empty(): return`. Khi người chơi tắt **Thiết lập → Âm thanh → Phụ đề**, toàn bộ chữ thoại biến mất đúng như cài đặt.
- **Chương 2** (`Photorealistic/Game/Scripts/ritual.gd:556-618`): `draw_hud()` tự vẽ hộp thoại riêng từ biến `caption` mà **không kiểm tra `g.settings.subtitles`**. Dù người chơi đã chuyển `Phụ đề` sang **Tắt**, toàn bộ 17 phân cảnh hội thoại của Chương 2 vẫn hiện hộp chữ cứng trên màn hình (và trong menu `Âm thanh` không hề có chú thích rằng phần sau bắt buộc hiện chữ do chưa thu âm).

### 1.2. Cài đặt `Giọng nói` (`settings.voice`) vô tác dụng ở Chương 2
- **Chương 1**: Thanh trượt **Thiết lập → Âm thanh → Giọng nói (`0% – 100%`)** điều khiển trực tiếp bus `Dialogue` cho 100% lời thoại.
- **Chương 2**: Toàn bộ thoại không có âm thanh nên thanh trượt này hoàn toàn không có tác dụng sau khi qua cửa sổ tầng 4 — kể cả ở câu kết `[17]` *"Còn ai chưa nộp bài không?"* vốn **đã có sẵn file thu âm `Audio/Voice/teacher.ogg`** trong bộ cài nhưng `ritual.gd` không gọi phát tiếng.

### 1.3. Cài đặt `Giảm rung và chớp sáng` (`settings.reduced`) bị bỏ sót ở nhiều hiệu ứng Chương 2
- **Chương 1**: Mọi hiệu ứng rung lắc camera (`shake`), chớp mắt (`blink`), nghiêng đầu khi ngã (`catching`), bập bềnh thang máy (`ride_loop`) và nháy đèn đều kiểm tra chặt `settings.reduced`.
- **Chương 2** (`Photorealistic/Game/Scripts/ritual.gd`) chỉ kiểm tra `settings.reduced` ở 3 chỗ (`fall` xoay 180°, `tear` shock/fade, và hạt lửa bùa cháy), nhưng **bỏ sót** hàng loạt hiệu ứng rung và xoay camera cưỡng bức khác:
  - `ritual.gd:376`: Rung màn hình `h.shake = .039` khi dán lá bùa thứ 3 (`count == 3`) — vẫn rung khi đã bật *Giảm rung*.
  - `ritual.gd:543`: Rung màn hình `h.shake = .023` khi ngón tay móc vào ngón út (`section == 10`) — vẫn rung khi đã bật *Giảm rung*.
  - `ritual.gd:318`: Rung màn hình mạnh `h.shake = .043` khi bàn tay thò ra từ gầm ghế đá (`section == 16`) — vẫn rung khi đã bật *Giảm rung*.
  - `ritual.gd:508`: Cú xoay camera cưỡng bức 180° ngoái ra sau rồi xoay ngược lại ở ghế đá (`phase == "turn"`) **không kiểm tra `g.settings.reduced`** (trong khi cú xoay 180° ở cửa sổ `ritual.gd:462` lại tắt khi `reduced == true`).
  - `ritual.gd:539`: Khi ngồi giữa trận (`phase == "mind"`), camera tự đảo ngang liên tục theo hàm sin (`look := .21*sin(t*.24)+.17`) bất kể `settings.reduced`.

### 1.4. Cài đặt `Chỉ dẫn mục tiêu` (`settings.assist`) & nhịp ẩn/hiện HUD Mục tiêu khác hẳn Chương 1
- **Chương 1** (`interface.gd:851-862`):
  - Khung mục tiêu góc trái trên chỉ hiện vài giây khi nhận nhiệm vụ mới (`objective_time > 0.`), khi bấm `H`, hoặc khi người chơi đứng kẹt lâu >28 giây (`automatic`), sau đó **tự ẩn đi** để giữ khung hình sạch.
  - Từ `stage >= 4` trở đi (trừ lúc đi bộ sân trường/cầu thang), chấm vàng dẫn đường `waypoint` được giấu đi trừ khi người chơi chủ động nhấn `H`.
- **Chương 2** (`ritual.gd:565-575`):
  - Trong mọi pha đi bộ (`movable()`), khung mục tiêu góc trái trên **treo cứng vĩnh viễn 100% thời gian** (không đọc `g.objective_time` để ẩn đi).
  - Nếu `settings.assist == true`, chấm vàng `waypoint` kèm khoảng cách mét **luôn hiện 100% thời gian** ngay giữa màn hình, kể cả khi 4 cây cột có dấu son phát sáng chỉ cách nhau vài mét trong cùng một mái vòm.

### 1.5. Cài đặt `Mức độ` (`settings.difficulty`) không còn ý nghĩa ở Chương 2
- Chương 1 thay đổi tốc độ thực thể theo 3 mức *Cốt truyện / Sinh tồn / Ác mộng*. Sang Chương 2 hoàn toàn không có cơ chế thất bại, sát thương hay áp lực thời gian khi dán bùa / làm lễ, khiến thiết lập độ khó không ảnh hưởng gì.

### 1.6. Lối tắt `Choi-tu-cua-so.cmd` (`--sau-cua-so`) làm mất toàn bộ Settings người chơi đã chỉnh
- Khi mở bằng `Choi-tu-cua-so.cmd`, `main.gd:118` đổi đường dẫn lưu sang `user://tai-d104-san.cfg` thay vì `user://tai-d104.cfg`.
- Hệ quả: mọi thiết lập mà người chơi đã chỉnh trong game chính (Đồ họa, Độ sáng, Âm lượng, Phụ đề, Độ nhạy chuột, Toàn màn hình, Giảm rung) **đều bị reset về mặc định `DEFAULTS`** khi mở lối tắt này.

---

## 2. Âm thanh, Giọng thoại & Xử lý không gian âm thanh (Audio Bus / Zones)

### 2.1. Đứt gãy đột ngột từ "100% Lồng tiếng" sang "100% Câm thoại"
- **Chương 1**: Toàn bộ 31 câu thoại và hơi thở của Tài, giọng nữ và cô Trang đều có file `.ogg` lồng tiếng, đến tận câu cuối cùng ở khung cửa sổ (*"Cao quá…"*).
- **Chương 2**: Vừa bước qua bệ cửa sổ, hơn 90 lượt thoại của cả 17 phân cảnh (Tài, Giọng con gái, Cô gái, Thầy pháp, Cả lớp, Giọng phụ nữ) **im lặng hoàn toàn**, không có cả tiếng thở hay âm sắc giọng nhân vật.
- Đặc biệt ở cảnh kết `[17] Điểm danh`: câu *"Giọng phụ nữ — Còn ai chưa nộp bài không?"* trùng khớp từng chữ với `Case.LINES.teacher` (`Audio/Voice/teacher.ogg` đã nạp sẵn trong RAM), nhưng `ritual.gd` chỉ hiện chữ chứ không phát file âm thanh này.

### 2.2. Nhận nhầm nửa bên phải Sân mái vòm thành... "Cầu thang bộ trong nhà A5" (`zone = "stairs"`)
- Xem `main.gd:1497-1504` và `ritual.gd:564`:
  1. Ở `ritual.gd:564`: `g.audio.is_outside` chỉ được đặt `true` cho các pha `["fall","wake","torch","call","approach","talk","escort"]`. Ngay khi chuyển sang pha dán bùa `posts`, ngồi trận `seat`/`mind`/`choice` và ghế đá `bench`, `audio.is_outside` bị gán về `false`.
  2. Ở `main.gd:1502`: vùng âm thanh được tính bằng công thức cũ của tòa A5:
     ```gdscript
     elif player.position.x > 53. and player.position.z < -8.: zone = "stairs"
     ```
  3. Hai cây cột bên phải Sân mái vòm có tọa độ `POSTS[2] = (61.72, 1.53, -64.143)` và `POSTS[3] = (61.72, 1.53, -47.857)` — thỏa mãn cả `x > 53` lẫn `z < -8`!
- **Hệ quả thực tế**:
  - Khi Tài đi sang nửa phải Sân mái vòm (cột 3 và cột 4), game **áp hiệu ứng vang dội của buồng thang bộ kín (`room_size = 0.93, wet = 0.34`)** và hạ trầm pitch tiếng bước chân xuống `0.83` y hệt đang leo cầu thang bê tông trong nhà. Còn nửa trái Sân mái vòm thì áp âm thanh hành lang kín (`zone = "hall"`).
  - Ngay khoảnh khắc kết thúc cảnh `[05]` ở cổng sân mái vòm (`GATE = (46, 0.063, -41)`), dù Tài vẫn đứng nguyên trên một nền sân ướt, tiếng bước chân đột ngột đổi từ tiếng giẫm nước (`wet0..5`) sang tiếng đế giày khô trong phòng (`step0..5`).

---

## 3. Giao diện (UI/UX), Điều khiển & Hệ thống Túi đồ / Sổ tay

### 3.1. Hai phong cách hộp thoại và nhịp tương tác hoàn toàn khác nhau
| Đặc điểm | Chương 1 (`interface.gd`) | Chương 2 (`ritual.gd`) |
|---|---|---|
| Di chuyển & xoay chuột khi có thoại | Tự do đi lại và xoay camera bình thường | **Khóa cứng cả chân lẫn chuột xoay camera** (`not movable()` chặn `InputEventMouseMotion`) |
| Hình thức hộp phụ đề | Khung tối bo tròn (`radius = 9`), không ghi tên người nói | Khung vuông kiểu Visual Novel (`radius = 5`), có thanh màu dọc bên trái + nhãn tên nhân vật viết hoa ở trên (`TÀI`, `THẦY PHÁP`, `GIỌNG CON GÁI`) |
| Nhịp qua câu | Chạy khớp độ dài file thu âm thật | Tính theo độ dài ký tự (`1.15 + len * 0.061` giây) kèm chữ `E  Đọc tiếp` để bấm bỏ qua |
| Suy nghĩ nội tâm vs lời nói | Không phân biệt nhãn | Ghi trực diện nhãn `TÀI (NGHĨ)` trên đầu hộp thoại (`[10]`, `[11]`) |

### 3.2. Túi đồ & Sổ tay (`Tab / J`) bị "đóng băng" ở trạng thái tầng 4
- Khi rơi từ tầng 4 xuống sân ở `[02]`, Tài bị **văng mất đèn pin** (`phase == "torch"`, tay không có đèn, phải đi tìm nhặt lại). Sau đó ở `[05]`, thầy pháp trao cho Tài **4 lá bùa vàng** để đi dán, và cây búa thoát hiểm ở tầng 4 cũng không còn dùng.
- Tuy nhiên `ritual.gd` không hề cập nhật `game.items` hay danh sách `docs` trong `interface.gd:565-620`:
  - Ngay lúc đang mò mẫm tìm đèn pin dưới đất, nếu người chơi bấm `Tab` mở **Túi đồ**, màn hình vẫn báo đang cầm đủ **5 vật dụng**: `Đèn pin`, `Áo mưa`, `Bút bi dính máu`, `Điện thoại vỡ`, `Búa thoát hiểm (TẦNG 4)`.
  - Lúc cầm 4 lá bùa đi dán cũng không có vật phẩm lá bùa trong Túi đồ (chỉ vẽ 4 icon nhỏ trên góc trái HUD), và mục **Ghi chép** trong Sổ tay không có thêm bất kỳ ghi chép nào suốt Chương 2.

### 3.3. Lỗi chớp đèn pin (`R` / Chuột phải) và thanh hiển thị phím tắt
- Ở `main.gd:1132`: Hàm `flash()` chỉ chặn khi `not ritual.movable() or ritual.phase == "torch"`.
- Tức là trong các pha đi bộ của Chương 2 (`approach`, `escort`, `posts`, `seat`), người chơi bấm **`R` hoặc Chuột phải** vẫn kích hoạt tiếng nổ chớp đèn trắng lóa và tụt pin chờ nạp 15 giây (hiện thông báo *"Đèn chưa nạp xong."*), **nhưng** thanh UI chỉ báo nạp pin `R  CHỚP ĐÈN` ở góc trái dưới lại bị ẩn hoàn toàn vì `interface.gd:790` chỉ vẽ khi `game.stage in [13, 14]`.

### 3.4. Bẫy thao tác Chuột trái ở bảng lựa chọn `Gỡ bùa / Giữ nguyên`
- Suốt các cảnh thoại `[02]`–`[12]`, người chơi có thể bấm **Chuột trái** (tương đương `E`) để qua nhanh từng câu thoại.
- Ngay khi vừa hết câu cuối của cảnh `[12]`, game chuyển thẳng sang `phase == "choice"` (mặc định con trỏ chọn sẵn `0 = Gỡ bùa`, chuột vẫn bị ẩn `MOUSE_MODE_CAPTURED`, không thể rê chuột chọn ô `1` hay `2`). Nếu người chơi lỡ tay click Chuột trái theo quán tính đọc thoại (sau `0.2s` cooldown), game sẽ **chốt chọn luôn `Gỡ bùa`** mà không có bước xác nhận.

### 3.5. Tính năng sửa lời thoại `chapter2.txt` cạnh file `.exe` không hoạt động ở game chính
- Trong `ritual.gd:56`: `if not g.at_window: return` — game **chỉ đọc file `chapter2.txt` bên ngoài khi chạy qua tham số `--sau-cua-so`** (`Choi-tu-cua-so.cmd`). Nếu người chơi sửa `chapter2.txt` rồi mở `DiemDanh.exe` bình thường để chơi liền mạch từ Chương 1 sang Chương 2, mọi chỉnh sửa trong `chapter2.txt` đều bị bỏ qua.

---

## 4. Đồ họa 3D, Tạo hình nhân vật & Bố cục cảnh

### 4.1. Đứt gãy phong cách mỹ thuật (PBR chân thực vs Ghép khối hình học đơn sắc)
- **Chương 1**: Sử dụng tài nguyên PBR có normal/roughness texture (`Props/`, `NightCampus.glb`, `AfterHours.glb`, `Caller.glb`).
- **Chương 2** (`Photorealistic/Tools/ritual_cast.py`): Thầy pháp và 32 sinh viên trong `Lantern.glb` được dựng hoàn toàn bằng các khối cầu và hình nón/trụ trơn màu đơn sắc (`Principled BSDF` không texture). Khi lên hình (đặc biệt dưới đèn đỏ của trận pháp), các sinh viên lộ rõ hai quả cầu ở khớp vai và khuôn mặt phẳng như mô hình khối cơ bản, lệch hẳn chất liệu "Photorealistic" của Chương 1.

### 4.2. Lỗi 32 sinh viên đeo ba lô... ngược ra đằng trước ngực
- Kịch bản `[09]` mô tả: *"Hàng chục sinh viên đứng quanh vòng tròn, lưng quay vào trong... Giây thứ tư. Từng cái đầu quay về phía Tài. Vai họ vẫn hướng ra ngoài."*
- Thực tế trong `ritual_set.gd:115` và `ritual_set.gd:296`: góc xoay gốc của `student` hướng phần đeo `Schoolbag` quay thẳng vào tâm vòng tròn, sau đó `faces[i].rotation.y = PI` lại xoay đầu thêm 180°. Kết quả trên hình render thực tế (`court-9.png`, `court-10.png`): toàn bộ sinh viên đứng đối diện Tài với **chiếc ba lô đeo ngay trước ngực/bụng**.

### 4.3. Tạo hình cô gái ngồi ghế đá cuối game bị lỗi xuyên cắt mesh và sai cảm xúc
- Kịch bản `[15] Ghế đá` xây dựng không khí trầm buồn, gần gũi (*"Một cô gái ngồi bó gối ngay cạnh cậu. Nước từ mái tóc dài nhỏ từng giọt xuống đầu gối... Là em nè… Anh thấy em rồi hả?"*).
- Thực tế trong `ritual_set.gd:301-316`: code nhân bản trực tiếp rig con ma truy đuổi `Caller.glb` (với **mặt trắng bệch, hốc mắt đen, miệng há toác nanh nhọn**), tắt chân váy (`Skirt.hide()`) rồi đặt chồng khối ống trụ màu đen bóng `Curl` lên phía trước để giả làm đầu gối co lại. Trên khung hình thực tế (`court-11.png`), hai khối ống đen bóng nhô cao ngay trước ngực nhân vật, hai cẳng tay đâm xuyên qua nhau, còn gương mặt vẫn giữ nguyên biểu cảm gào thét jumpscare.

### 4.4. Cây đèn pin rơi dưới sân khác hẳn cây đèn pin trên tay Tài
- Đèn pin Tài nhặt ở KTX là model `vintage_flashlight.gltf` và đèn cầm trên tay (`walker.gd:103-147`) là thân trụ tròn nhiều vòng rãnh kim loại.
- Nhưng cây đèn pin nằm dưới đất sau cú rơi (`ritual_set.gd:195-205`) lại được ghép từ vài khối hộp chữ nhật vuông vức `BoxMesh` (`court-1.png`).

### 4.5. Thầy pháp đứng lộ diện ngay trước mặt từ giây đầu tiên Tài tỉnh dậy
- Theo kịch bản `[02] → [03] → [04]`, Tài tỉnh dậy một mình dưới mưa, nhặt đèn pin, định chạy về KTX, bị tiếng bước chân trần bám theo rồi mới nhìn thấy đốm sáng đèn dầu ở đầu lối đi.
- Nhưng trong `ritual_set.gd:110`, mô hình `master` cùng ngọn đèn cam sáng rực (`energy = 2.35`) đã đứng sẵn ở `MEET = (48.6, 0.054, -32.25)` — cách điểm Tài rơi xuống chỉ **10 mét** và lọt thẳng vào giữa khung hình ngay từ lúc Tài vừa mở mắt tìm đèn pin (`court-1.png`).

### 4.6. Cú ngoái nhìn trước khi nhảy ở cửa sổ tầng 4 không khớp kịch bản
- Kịch bản `[01]`: *"Trong mảnh kính còn mắc ở khung cửa, một khuôn mặt vừa ghé sát tai Tài. Cậu nhảy."*
- Thực tế (`ritual.gd:457-463`, `court-window.png`): camera quay ngoắt 180° nhìn ngược vào hành lang tối và bật thẳng model con ma đứng chắn giữa hành lang trước mặt, không có phản chiếu trên mảnh kính cửa sổ nào.

---

## 5. Cốt truyện, Nhân vật & Quy luật Lore

### 5.1. Lệch con số biểu tượng `39` (Chương 1) vs `32` (Chương 2)
- Chương 1 cài đặt cực kỳ chặt chẽ phép trừ cốt lõi: **41 sĩ số — 40 có mặt — 39 bài nộp — 39 bóng sinh viên ngồi trong lớp** (`world.gd:600`, được kiểm tra cứng trong `check.gd:344`).
- Sang Chương 2, đám âm hồn cả lớp hiện hình quanh trận pháp (đeo cặp, cầm tờ bài thi, đồng thanh đáp điểm danh *"Dạ."*) lại bị tạo cứng là **32 sinh viên** (`for i in 32:` ở `ritual_set.gd:112`).

### 5.2. Lỗi logic trang phục: "Cúi nhìn thẻ sinh viên trước ngực" dưới lớp áo mưa
- Ở Chương 1 (`22:00` tại phòng KTX `D1-104`), Tài đang ngủ trên giường tầng thì bật dậy vì báo thức, không hề đeo thẻ sinh viên, chỉ vội khoác **áo mưa vàng** bên ngoài rồi chạy đi.
- Ở cảnh `[04]` Chương 2: Thầy pháp vừa cầm góc **áo mưa** sau lưng Tài lên xem vết máu, ngay hai câu sau lại *"cúi xuống nhìn thẻ sinh viên trước ngực cậu"* để đọc tên *"Minh Tài à?"* — xuyên qua cả lớp áo mưa đang mặc dưới trời mưa lớn.

### 5.3. Giọng văn & cách xưng hô của Tài bị lệch nhân vật
- **Chương 1**: Tài nói khẩu ngữ sinh viên miền Nam ngắn gọn, tự nhiên (*"Ủa…"*, *"Chết cha…"*, *"Kịp… kịp mà"*, tự xưng *"mình"*, gọi người lớn là *"con – bác"*, gọi người yêu là *"anh – em"*).
- **Chương 2**: Khi đối đáp với giọng nữ (`[03]`, `[10]`, `[11]`, `[15]`), Tài đột ngột đổi sang xưng **"tôi – cô"** nặng chất văn viết/kịch dịch (*"Cô là ai? Cô muốn chơi đùa với tôi à?"*, *"Cô nghe được tôi nghĩ gì sao?"*, *"Làm sao tôi tin cô được?"*), trong khi cùng lúc đó vẫn xưng *"con – bác"* với thầy pháp.

### 5.4. Giải thích trực diện làm mất tính mơ hồ và mâu thuẫn ghi chú cốt truyện gốc
- File cốt truyện gốc `Storyboard/COT_TRUYEN_MOI_TAI_D1-104.txt` (dòng 3–4 & 75–87) quy định rõ: *"Nội dung hiện tại dừng ở tầng 4 khu A. Không viết tiếp hoặc suy diễn kết quả cảnh cửa sổ"* và giữ mở danh tính người không nộp bài, chủ nhân điện thoại vỡ, kết quả cú nhảy.
- Chương 2 giải thích thẳng bằng thoại dài (`[10]–[12]`, `[15]`):
  - Xác nhận cú nhảy lầu 4 không chết là do hồn cô gái ôm đỡ dưới lưng Tài chịu va đập thay (để lại vệt máu dưới đất và sau áo mưa).
  - Tách bạch có **2 thực thể khác nhau** trên tầng 4: cô gái chân trần chạy theo để kéo Tài lại (bị đèn pin của Tài chớp mù mắt) và thực thể thứ hai đi giày cao gót (`Cộp. Cộp. Cộp.`).
  - Lý giải luôn các hiện tượng ở Chương 1 (tiếng bước chân bám theo ngoài thư viện, tiếng điện thoại rung dù quên máy) là do cô gái muốn Tài quay về KTX.
  - Câu `[15]` *"Dậy đi. Ngủ gì lắm thế…"* nối trực tiếp cô gái với tin nhắn Messenger thứ 1–2 của Trúc đầu game.

---

## 6. Cấu trúc Tiến độ, Lưu mốc (Checkpoints) & Tài liệu phát hành

### 6.1. Lựa chọn "Gỡ bùa / Giữ nguyên" là lựa chọn giả (False Choice)
- Giao diện `[12]` hiện hai nhánh ngang hàng `1  Gỡ bùa` và `2  Giữ nguyên`.
- Nhưng nếu chọn `2  Giữ nguyên` (`section 13`), game chỉ chiếu cảnh giọt mưa bay ngược ~2 giây rồi **đưa thẳng về lại chính bảng chọn đó và tự động gạt sẵn con trỏ về ô `1  Gỡ bùa` (`choice = 0`)** (`ritual.gd:337-341`). Người chơi bắt buộc phải chọn `Gỡ bùa` mới kết thúc được game.

### 6.2. Menu `Chọn mốc` (`Chapters`) không có Chương 2 & Save chính bị kẹt ở đoạn kết
- Bảng `Profile.STARTS` (`profile.gd:13-30`) vẫn chỉ có 16 mốc của Chương 1 (mốc 16 tên *"Sau lớp kính"*). Dù Chương 2 có tới 11 mốc lưu nội bộ (`court = 1..11`), người chơi **không thể chọn nhảy tới bất kỳ phân đoạn nào của Chương 2** (như *Dưới sân A5*, *Gặp thầy pháp*, *Dán bùa sân mái vòm*, *Khai trận*) từ menu `Chọn mốc`.
- Sau khi xem xong cảnh kết `[17]` và bấm `E` về màn hình chính:
  - Màn hình chính vẫn hiển thị cứng `"22 : 00  KÝ TÚC XÁ KHU D"` ở góc dưới phải (`interface.gd:247-248`).
  - File lưu chính giữ `stage = 15, court = 11` (`[15] Ghế đá`). Bấm **Tiếp tục cùng Tài** chỉ phát lại đúng cảnh ngồi ghế đá cuối game chứ không cho chơi lại từ cú rơi hay từ vòng lựa chọn bùa.
  - Nếu vào `Chọn mốc → 16 Sau lớp kính`, game chạy ở chế độ `replay` nên các mốc lưu `court = 1..11` chỉ giữ tạm trong RAM, thoát ra màn hình chính là mất.

### 6.3. Lệch phiên bản và hướng dẫn giữa các file tài liệu trong repo
- `Photorealistic/Game/project.godot`, `export_presets.cfg`, `Photorealistic/README.md` và `Photorealistic/Release/CHOI-NGAY.txt` đã cập nhật lên **`v1.0.5`** (`v1.0.5-d1-104`).
- Nhưng file **[README.md](file:///f:/X-FILE/Code_UNI/HCM-UTE/README.md)** ở thư mục gốc repository vẫn đang ghi cứng **`v1.0.3`**, trỏ toàn bộ link tải EXE/ZIP/SHA256 về `v1.0.3-d1-104` và hoàn toàn chưa đề cập đến phần nối tiếp sau cửa sổ hay `Choi-tu-cua-so.cmd`.
