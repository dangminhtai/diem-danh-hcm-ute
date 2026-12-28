# Mùa 2 · Người ký thay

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
