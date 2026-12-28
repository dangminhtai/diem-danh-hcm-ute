# Điểm Danh · Khuôn viên sau 02:17

> **v1.1.1** · [Nguồn, sai khác và cảnh Blender](../Source/field/README.md). Bản này đặt cổng E ở Võ Văn Ngân, cổng F, Kỹ Xưởng và B ở Lê Văn Chí. Trong game, chọn Ca trực mới và nhấn M ngoài trời để xem sơ đồ. Chỉ cổng A mở trong ca đêm.

## Bản phát hành v1.1.0

Các ảnh chụp, tuyến gợi ý và hướng dẫn biên dịch bên dưới mô tả bản phát hành v1.1.0 tại tag cùng tên.

**Trường Đại học Công nghệ Kỹ thuật TP. Hồ Chí Minh** · Cơ sở chính, 01 Võ Văn Ngân.

![Sơ đồ từ bản chạy Godot](QA/campus/Grounds_Map.png)

## Đi một vòng trường

Chọn **Ca trực mới**. Sau khi qua cổng A, có thể đi ngay hoặc nhận thẻ ở chốt bảo vệ trước. Khi muốn tiếp tục câu chuyện, quay về sảnh A1 và quẹt thẻ. Thang máy đưa bạn vào phần chơi A11 như cũ.

- **M** mở bản đồ ngoài trời. Nhấp một dòng bên phải hoặc dùng ↑ ↓ và Enter để dẫn đường. Khoảng cách bên phải tính theo đường thẳng. Vạch trên bản đồ đi vòng qua chướng ngại. Trên màn hình chơi, con số cạnh mũi tên là khoảng cách đến điểm rẽ tiếp theo.
- **Tab** hoặc **J** mở sổ tay, vẫn cho phép xem hồ sơ và nghe lại băng đã nhặt. Trên sơ đồ, chấm đỏ và mũi trắng cho biết vị trí và hướng nhìn.
- Chọn **Mục tiêu** để bỏ ghim. Khi đến nơi, chỉ dẫn tự chuyển về nhiệm vụ. Ghim không được ghi vào bản lưu. Trong lượt chạy cuối, cổng A vẫn là lối thoát duy nhất.
- Có thể giảm rung và chớp sáng trong Thiết lập. Một số tiếng động và thay đổi ánh sáng vẫn còn.

| Tuyến gợi ý | Khu vực |
| --- | --- |
| Sau tháp A1 | Hai cánh A2–A5, hội trường A6, nhà vòm, sân trong A11 và mặt tiền thư viện A12 |
| Dọc hai dãy điện | Khu D, C, cụm B, trạm y tế và ký túc xá D |
| Phía khu E | Căn tin, siêu thị, sân tròn E9, các xưởng, sân quần vợt, cổng B và ký túc xá C |
| Phía khu F | Việt Đức, nhà xưởng, cổng F, sân bóng, nhà xe và ký túc xá B |

![Sân A11 nhìn về phía thư viện trong game](QA/campus/Grounds_Library.png)

Bản đồ phỏng dựng ngoại cảnh cơ sở chính. Có thể đi qua sân, đường nội bộ, nhà xe, khu bàn ăn, lối giữa các kệ siêu thị và một số hành lang có mái. Phần lớn khối giảng đường, xưởng, thư viện và ký túc xá chỉ có mặt ngoài. Cổng B và F đóng trong ca đêm. Tám phòng trong tuyến truyện được dựng riêng. Không có nhiệm vụ thu thập mới. Mười ba cảnh kinh dị tùy vị trí chỉ diễn ra trên đường khám phá, không khởi động cuộc săn.

## Nguồn và phạm vi

- [Tour 360° của trường](https://360.hcmute.edu.vn/) và bản lưu của tour do chủ dự án cung cấp giúp đối chiếu các mốc A2–A5, hội trường, thư viện, y tế, khu tự học C–D, E1, F1 và ba cổng. Game chạy ngoại tuyến, không cần ổ F hay kết nối đến tour.
- [Sơ đồ các dãy phòng học, trang 2](https://feee.hcmute.edu.vn/Resources/Docs/SubDomain/feee/2020/TKB_2020_KhoaDDT.pdf) và [hướng dẫn khóa 2020 của Khoa Xây dựng](https://fce.hcmute.edu.vn/Resources/Docs/SubDomain/fce/%C4%90%C3%A0o%20t%E1%BA%A1o/HuongDanKhoa2020.pdf) dùng để đối chiếu vị trí tương đối. [Thông tin cơ sở của trường](https://pr.hcmute.edu.vn/?ArticleId=4a610fa0-2eec-4bb8-af43-b847352a7932) dùng tên mới.
- Hình học và tọa độ lấy từ [bộ mô hình trong kho](../NGUON.md). Tỉ lệ và các công trình được giản lược. E10, E11 và E15 được dịch vào trong 5 m để tránh hàng rào. Sơ đồ không dùng cho chỉ đường thực tế. Các nhân vật và sự kiện kinh dị đều hư cấu.

## Dựng và kiểm tra

Mở [project.godot](Game/project.godot) với Godot 4.8 stable, chờ nhập xong rồi nhấn F5. Khi cần dựng lại bằng Python, [campus.py](Tools/campus.py) đồng bộ bản GLB gốc vào thư mục Game. Hai đường dẫn dùng chung một đối tượng Git. [Bộ lọc nhập](Game/Scripts/import_grounds.gd) giữ lại những phần còn thiếu và bỏ hàng rào tạm trong mô hình cũ. Khi thay đổi bộ lọc, nhập lại cả Campus.glb và Grounds.glb trong Godot.

[Hình học và va chạm](Game/Scripts/campus.gd) dùng chung dữ liệu với sơ đồ và lưới tìm đường. [Hiệu ứng](Game/Scripts/haunting.gd) không lưu tiến độ. [Kiểm thử](Game/Scripts/tests.gd) dùng ô lưu QA riêng. Chạy trong thư mục Photorealistic với Godot có trong PATH.

```sh
godot --headless --path Game --import
godot --headless --path Game --fixed-fps 60 -- --qa=grounds
godot --headless --path Game --fixed-fps 60 -- --qa=route
```

[Nhật ký kiểm tra khuôn viên](QA/campus/grounds.json) ghi đường từ cổng tới 20 mốc và đường về A1, giới hạn ngoài hàng rào, điều khiển, lượt đi bộ nối các khu, 13 hiệu ứng và đặt lại ca. Chạy chế độ đồ họa với `-- --qa=grounds --out=<thư_mục_tuyệt_đối>` để chụp các góc cố định. Ảnh trong trang này chụp bằng Godot OpenGL trên Linux, tắt HUD khi chụp cảnh 3D. Bản thử OpenGL bằng llvmpipe báo hai texture chưa giải phóng khi thoát, cũng xuất hiện khi chạy mã cũ trên cùng môi trường.
