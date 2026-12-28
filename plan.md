# Sửa khởi động Android 14 của v1.2.3

Run 52368919658 có Windows và Android build thành công, launch thất bại. Log tiến trình 4062 ghi Destroying GodotActivity, cleanup !_start_success và Force quitting Godot instance trước DD_TITLE. Bài kiểm tra thử lại tối đa ba lần chỉ khi khớp cả ba dấu hiệu và chưa vào tựa game. Lỗi script và crash vẫn dừng. Giữ startup-N.log. PASS cú pháp Bash và sáu tình huống mô phỏng healthy, recreation, script, crash, unknown, persistent. Chưa xác minh trên giả lập ở local.

# v1.2.3 · Từ cổng A đến ghế 04

- [x] Nối cả ba lựa chọn ở phòng 107 qua cổng và thư viện, giữ quyền điều khiển và mốc lưu.
- [x] Dùng lại màn hình A11, tùy chọn, vật liệu và chỉ đường trong thư viện. Thêm các dấu hiệu theo cử động của người chơi.
- [x] PASS local trên Godot 4.8 với 8 bộ kiểm tra A11, 4 bộ thư viện, ba nhánh called, signed, witness trên desktop và dự án ghép Android. Route và resume kiểm tra mở lại gần cửa sau khi đi bộ từ cổng.
- [x] Đã xem ảnh Vulkan của quầy, tạm dừng, thiết lập, sổ tay, bản đồ, ô cửa và phòng 107. Chạy lại cả hai tuyến sau khi cho phép đi trong lúc bộ đàm phát trên sân ở desktop.
- [ ] Bản đóng gói cuối và thiết bị Android thật chưa được xác minh ở local. Chủ dự án theo dõi GitHub Actions.

# v1.2.2 · Đối chiếu hai đường đi

Nền da57746. Đưa tủ 18 vào sát cửa, giữ hệ quả của chữ ký khi quay về sân. Mở rộng Season2/continuity.gd để điều khiển nhân vật từ cửa thư viện qua từng câu đố, chạy cả hai cách trả phòng. Bài thử dựng mốc A11, đi ra vào hai lần và tải lại. Chạy từ gốc repo.

```bash
for route in signed witness; do
  godot --headless --path Photorealistic/Game --fixed-fps 60 --quit-after 18000 --script "$PWD/Season2/continuity.gd" -- --qa=check "--$route"
done
```

Cả hai lần phải in CONTINUITY PASS. Kịch bản cũng chạy trên dự án Android trước khi xuất APK. Không dùng thời gian mô phỏng làm thời lượng chơi tay.

# Điểm Danh · Ca trực liên tục v1.2.1

Nền d98eb54578d310b9d5ec678364d3720e2e857c34. Yêu cầu mới nối truyện A11, bỏ menu mùa và tiếp tục phát hành từ main. Phần bên dưới là lịch sử của bản trước.

- [x] Kết quả A11 ghi nhánh vào mốc lưu. Cửa thư viện ở sân tại (1.8, -161.08), hướng vào -Z. Trở ra sân cũ để nghe bộ đàm. Nội thất tải riêng, lối vào hư cấu.
- [x] Dùng lại nhân vật, Người Gọi Tên, giao diện mục tiêu, ngắm, phím tắt, điều khiển Android, môi trường và vật liệu A11. Mesh không có UV dùng phép chiếu theo mặt.
- [x] Chạy 8 bộ hồi quy, 4 bộ thư viện, kiểm tra cảm ứng và chuyển khu trên desktop và project Android. Chạy kiểm tra nối cảnh từ thư mục gốc bằng `godot --headless --path Photorealistic/Game --fixed-fps 60 --quit-after 3000 --script "$PWD/Season2/continuity.gd" -- --qa=check`. Tìm dòng CONTINUITY PASS. Bài này giả lập kết quả A11 và trả chìa, các câu đố được kiểm tra riêng.
- [x] Đối chiếu ảnh X11 OpenGL ở cửa, quầy, lúc dừng và khi về sân. Có cảnh báo giải phóng texture khi thoát trình thử. Chưa thử tay bản đóng gói trên điện thoại thật. Chưa mở lớp học sau cửa sổ.

## Lịch sử v1.2.0

### Người ký thay

Nhánh cục bộ feature/nguoi-ky-thay. Nền v1.1.1, 7f97815b13689c233bc7377d1db7caf121599c92. Không push, tag hoặc phát hành.

- [x] Clone mới sau khi kiểm tra workspace trống. Xác nhận origin, main sạch, fetch --tags, pull --ff-only, tạo nhánh. Godot 4.8 stable. SHA-256 template khớp BUILD.md. Không có AGENTS.md, Rebuilt/refs hay Rebuilt/HCM-UTE_Field.blend trên máy.
- [x] Đọc luồng A11, ghi cửa, nguồn và đề cương năm tập trước khi dựng.
- [x] Tạo cảnh Blender theo mét, xuất GLB cùng dữ liệu va chạm, tương tác và điểm vào.
- [x] Hoàn thiện Tập 1, lưu riêng, chơi lại, điều khiển PC và chạm.
- [x] Hồi quy, hai lối ra, đồ họa đóng gói, APK nếu khả thi. Ghi mức kiểm chứng thực tế.
- [x] Đóng gói nội bộ.
- [ ] Nghiệm thu thời lượng, giọng địa phương và chạy trực tiếp Windows. Chưa mở Tập 2–5.
  - Xem Season2/CUA.md, MUA_2.md. Dữ liệu theo thứ tự góc tour từ 0 như bản nền.
- Blender 4.3.2 đã xuất Borrow.glb, Borrow.json và Build/NguoiKyThay.blend. Nhật ký đầu ra ghi 23 mesh, 133 hộp tĩnh, 29 điểm tương tác gồm 5 cửa. Chưa dùng số đo thực địa.
- Cửa mới dùng ID độc lập, vị trí qua lại liên tục và điểm hồi sinh riêng từng khu. Hồ sơ borrow.cfg tách night.cfg. Tọa độ và cửa trong Models/Borrow.json.
- Đã xuất thử EXE và APK ARM64. Tám nhóm hồi quy v1.1.1 qua 214 kiểm tra. Cả hai tuyến điều khiển nhân vật đi hết, dùng bản PCK nhúng EXE chạy qua Godot Linux với hình ảnh. Sửa lưới AI bị trễ khi di chuyển ghế. Nhập tay đến quầy, mở sổ và bản đồ, tạm dừng, thoát về tựa và tiếp tục thành công. Chi tiết và lần chạy sau ở Season2/QA.md.
- 28/12/2026. Xuất 1.1.1-s2-test. Thêm ba bước điều tra ẩn, hộc tủ, lối sảnh và bóng phụ thuộc quyết định. Đối chứng có đồ họa 46/46, ký thay 53/53, lưu và cửa 48/48, âm thanh 8/8. APK có 6 clip mono và bản vá qua kiểm tra.
- 29/12/2026. Chơi qua giao diện Có mặt từ menu tới hết tập, một lần bị bắt sau khi trả chìa. Đồng hồ trong game 248,27 giây, khoảng 5 phút 21 giây tính cả đọc và tạm ngưng. Bằng chứng và giới hạn tại Season2/QA.md. kiem_tra.py chạy lại bốn bộ không cửa sổ từ dữ liệu nhúng trong EXE ở thư mục trống.
