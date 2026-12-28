# Điểm Danh · Ca trực đêm

[![Màn hình tựa game Điểm Danh với một bóng người đứng cuối hành lang A11](Photorealistic/QA/release/A_Title.png)](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/tag/v1.0.0)

**[Tải game cho Windows 64-bit · ZIP 154,5 MiB](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.0/DiemDanh-v1.0.0-Windows-x64.zip)** &nbsp; · &nbsp; [Chỉ lấy EXE](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.0/DiemDanh.exe) &nbsp; · &nbsp; [Tải video gameplay 28 giây](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.0/DiemDanh-v1.0.0-Gameplay.mp4)

> “Lấy giúp chú cuốn sổ trên bàn giáo viên phòng 101. Chú đếm mãi vẫn dư một người.”

**02:17.** Bạn nhận ca trực tại cổng Võ Văn Ngân. Lớp có 41 sinh viên. Ai đó vừa viết thêm dòng thứ 42.

*Điểm Danh* là game kinh dị sinh tồn góc nhìn thứ nhất bằng tiếng Việt, chơi đơn và ngoại tuyến. Từ sân trường mưa đêm, hãy lên thang máy ở A1, tìm ba cuộn băng trong tám căn phòng và quyết định điều sẽ được phát qua loa. Có ba kết thúc.

## Khám phá trường sau 02:17 · nhánh main

Mở [dự án](Photorealistic/Game/project.godot) bằng **Godot 4.8 stable**, chờ nhập tài nguyên và nhấn **F5**. Bản Windows v1.0.0 phía trên vẫn dùng sân trường cũ.

Trước khi quẹt thẻ vào A1, bạn có thể đi vòng ra sau hội trường, băng qua sân A11 đến thư viện hoặc rẽ sang khu xưởng và ký túc xá. Nhấn **M** khi ở ngoài trời, chọn một trong 20 điểm bằng chuột hoặc phím mũi tên rồi nhấn **Enter**. Chọn dòng **Mục tiêu** để quay về nhiệm vụ. **Tab** mở sổ tay và sơ đồ thu nhỏ. Khi chuông cuối vang, chỉ dẫn tập trung vào lối thoát ở cổng A.

| Sơ đồ cơ sở chính | Lối vào thư viện |
| :---: | :---: |
| ![Bản đồ và 20 điểm dẫn đường](Photorealistic/QA/campus/Grounds_Map.png) | ![Bóng người dưới đèn thư viện](Photorealistic/QA/campus/Grounds_Library.png) |

[Phạm vi bản đồ, nguồn tham khảo và kiểm thử](Photorealistic/CAMPUS.md)

## Bắt đầu ca trực

1. Tải gói ZIP ở trên, giải nén rồi mở **DiemDanh.exe**. Nếu chỉ tải EXE, bạn có thể mở trực tiếp. Hai bản đều chạy độc lập. Mục **Code → Download ZIP** của GitHub dành cho mã nguồn.
2. Chọn **Ca trực mới**. Đi qua cổng, rẽ phải về phía chiếc đài trên bàn có đèn vàng và nhấn **E** để nhận thẻ.
3. Mở **Tab** để xem đường hoặc nghe lại cuộn băng đã nhặt. Tiếng chạy sẽ thu hút thứ đi tuần ngoài hành lang. Dùng **R** để chớp đèn vào mặt nó rồi tìm đường cắt tầm nhìn.

| Cổng Võ Văn Ngân | Tầng A11 |
| :---: | :---: |
| ![Mưa đêm ngoài cổng chính](Photorealistic/QA/release/B_Main_gate.png) | ![Cửa thang máy mở ra hành lang](Photorealistic/QA/release/Cab3_Opening.png) |
| **Phòng học** | **Hành lang** |
| ![Bàn giáo viên và bảng lớp](Photorealistic/QA/release/H_Class.png) | ![Tủ sắt và các phòng học dọc dãy A11](Photorealistic/QA/release/G_Corridor.png) |

**Lưu ý về hiệu ứng** — Có tiếng động bất ngờ, truy đuổi và đèn chớp. Có thể chọn **Giảm rung và chớp sáng** trong thiết lập. Một số thay đổi ánh sáng vẫn còn.

[Điều khiển, lưu game và xử lý lỗi hình ảnh](Photorealistic/README.md) · [Có gì trong phiên bản 1.0.0](CHANGELOG.md) · [Báo lỗi](https://github.com/dangminhtai/diem-danh-hcm-ute/issues/new?template=bug.yml)

## Kiểm tra bản tải

Bản Windows chưa ký số. Trong PowerShell, chạy lệnh tương ứng với tệp bạn vừa tải và đối chiếu với [SHA256SUMS.txt](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.0/SHA256SUMS.txt). Mã của EXE trong gói ZIP trùng với mã của EXE tải riêng.

```powershell
Get-FileHash .\DiemDanh-v1.0.0-Windows-x64.zip -Algorithm SHA256
Get-FileHash .\DiemDanh.exe -Algorithm SHA256
```

## Mở dự án

Dùng Godot **4.8 stable** để mở [Photorealistic/Game/project.godot](Photorealistic/Game/project.godot), chờ nhập tài nguyên rồi nhấn **F5**. Hai khu vực, ánh sáng và giao diện được tạo lúc chạy. Toàn bộ mô hình, vật liệu, phông chữ và 39 tệp âm thanh để chơi đã có trong kho.

| Muốn xem | Bắt đầu từ |
| --- | --- |
| Logic trò chơi, thực thể và lưu tiến độ | [Scripts](Photorealistic/Game/Scripts) |
| Dựng lại cảnh, xuất EXE và đóng gói | [Hướng dẫn build](Photorealistic/BUILD.md) |
| Lượt chơi tự động từ cổng tới kết thúc và giới hạn kiểm thử | [Báo cáo QA](Photorealistic/QA/report.md) · [Kết quả 11 nhóm](Photorealistic/QA/release/verification.json) |
| Bộ mô hình nền, 130 mẫu FBX và mã Blender | [Hướng dẫn bộ mô hình](HUONG_DAN.txt) · [Mã tạo cảnh](Source) · [Nguồn đối chiếu](NGUON.md) |

Đây là dự án game độc lập. Nhân vật, sự kiện và sơ đồ phòng đều hư cấu. Sân trường được phỏng dựng để khám phá bằng chân. Cốt truyện vẫn đi qua cổng, A1 và tám phòng ở A11. Phần lớn tòa nhà ngoài tuyến truyện chỉ có ngoại thất.

Xem [ghi công và giấy phép bên thứ ba](Photorealistic/Game/Credits), [phông chữ](Photorealistic/Game/Typography) và [nguồn của bộ mô hình](Source/LICENSE-blender-anything.txt).
