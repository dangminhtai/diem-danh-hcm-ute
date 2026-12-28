# Điểm Danh · Đối chiếu cơ sở 01 Võ Văn Ngân

Bản dựng ngoại cảnh của Trường Đại học Công nghệ Kỹ thuật TP. Hồ Chí Minh dùng chung hình học chính giữa Blender và Godot. Đây là bản v1.1.1. Bản trước được giữ trong [HCM_UTE.blend](../../HCM_UTE.blend). [Hồ sơ cũ](../../Evidence.md) ghi 522 đối tượng ước lượng, 677 đối tượng phỏng đoán và 0 đối tượng đo trực tiếp. Các số này chỉ áp dụng cho mô hình cũ.

## Xem trên máy dựng

- Mở `Rebuilt/Doi-chieu.html` để kéo vạch giữa ảnh A1 và cảnh Blender, chọn chín cặp ảnh ban ngày và ca đêm. Thư mục `Rebuilt/refs/` chứa chỉ mục và ảnh đối chiếu. Giữ nó cạnh file Blender.
- Trong `Rebuilt/HCM-UTE_Field.blend`, dùng Numpad 7 để xem mặt bằng. Trong Outliner, mở Filter → Restriction Toggles → biểu tượng màn hình. Bật từng nhóm REF. Nhóm 1 hiển thị đường bao, tim đường và hình chiếu nhà. Nhóm 2 là Hình 1 đặt trên mặt bằng, xem trong Material Preview. Nhóm 3 nối hai vị trí dự kiến của mỗi cổng. Nhóm 4 chứa ảnh thực địa, cần bật Extras trong Overlays. Các nhóm này tắt khi kết xuất.
- Chọn camera 02 để xem A1, bật Background Images trong Camera Data để chồng ảnh thật. Các camera 03–09 là góc gợi ý. Các vật thể có thuộc tính reference ghi nguồn tạo hình. Tệp không chứa toàn bộ các tòa nhà xung quanh khuôn viên.
- Mở `Photorealistic/Build/DiemDanh-Field.exe`. Chọn **Ca trực mới** và nhấn **M** trước khi vào A1 để đi theo một trong 20 tuyến. Chọn **Mục tiêu** để về nhiệm vụ. Tựa game dùng chung hồ sơ người chơi trên Windows với bản cũ. Bài kiểm thử dùng hồ sơ QA riêng.

## Căn cứ và các quyết định

| Hạng mục | Nguồn | Xử lý |
|---|---|---|
| Đường bao và tim đường | [OpenStreetMap, way 218273808](https://www.openstreetmap.org/way/218273808) và [62 đối tượng trong trích xuất](footprints.json) | Đặt tâm A1 làm gốc, chiếu WGS84 lên mặt phẳng tiếp tuyến, xoay tọa độ 6°. Trong Blender dùng X, Y, Z hướng lên. Godot dùng X, −Y làm mặt đất. |
| Vị trí các cổng | [Hình 1, Tạp chí Xây dựng 2025](https://tapchixaydung.vn/cai-thien-chat-luong-khong-gian-mo-hoc-duong-huong-den-suc-khoe-tinh-than-sinh-vien-truong-hop-nghien-cuu-truong-dai-hoc-su-pham-ky-thuat-tphcm-20201224000034633.html), [hướng đi qua Việt Đức](https://fas.hcmute.edu.vn/?ArticleId=f86f4200-1386-412d-a603-abb8a53b8418), [thông tin bãi xe của trường](https://pr.hcmute.edu.vn/?ArticleId=bdcda9cf-36e0-4e3a-b55e-b5c72ea93f2e) | Đặt cổng chính và E ở Võ Văn Ngân. Ở phía Lê Văn Chí, F gần nhà xe, Kỹ Xưởng gần xưởng, B gần KTX D. Hình 1 ghi cổng phụ ở nhiều vị trí. Việc gán tên dựa thêm vào đường nội bộ và các mốc lân cận. |
| Mặt tiền cổng và A1 | [Ảnh cổng 2026](https://images2.thanhnien.vn/528068263637045248/2026/1/14/img9144-1768375170672172888142.jpg), [ảnh trên cao 2024](https://images2.thanhnien.vn/528068263637045248/2024/5/20/dji0020-17162164717411201814899.png), [VR360](https://vr360.com.vn/dai-hoc-su-pham-ky-thuat-tp-ho-chi-minh), các góc 008, 011, 023, 079 | Tận dụng chi tiết cổng, tháp, sân, mô-đun hai cánh, cây và xe đã có. Đặt lại cổng, hai cánh, bổ sung mái lấy sáng và bàn dài. Biển dùng tên mới. |
| Giảng đường | [Tour chính thức](https://360.hcmute.edu.vn/), các góc 015, 038, 070, 103, 110, 115 | Khối B chữ H, sân giữa dãy A, các hành lang và khoảng tự học. Không coi đồ nội thất và nhịp cột là số liệu đo. |
| Khu E và F | Tour 003, 053, 092, 099, 101, 111, 132, 134 và Hình 1 | Mặt đứng E1 có lam trắng và tường cam, F1 có dải kính, phía trước là khối mái cong. Gọi sân tròn theo khu E vì mã E9 cũ khác E.4 trong Hình 1. Bỏ hai khối KTX B/C của bản cũ tại vị trí không khớp sơ đồ. |
| Thiết kế kinh dị | Tình tiết và âm thanh của Điểm Danh | Ca đêm đóng các cổng phụ. Lối vào A1, tám phòng tuyến truyện A11, các câu đố và kết thúc là hư cấu. Phần lớn tòa nhà chỉ có ngoại cảnh, không có bản vẽ từng tầng. |

Chỉ mục dùng số thứ tự bắt đầu từ 0 của 135 mục Panorama trong bản lưu tour. Đã chọn 38 điểm với 153 góc, gồm 9 ảnh khớp ngay trên máy và 144 ảnh bổ sung từ máy chủ của tour. Không đưa ảnh tour, ảnh báo, video hoặc âm thanh của tour vào bản EXE. Đường dẫn cũ của một số PDF và ảnh khoa đã trả 404 khi kiểm tra, nên chỉ dùng tệp thực sự mở được để căn mặt bằng.

**Video tham khảo** gồm [UTE-TV 2025](https://www.youtube.com/watch?v=PXlK5z4uuo8), [School Tour của Quốc Halo](https://www.youtube.com/watch?v=VdCQLfXYfuI) và [tour khu ăn uống](https://www.youtube.com/watch?v=L0VjYlaHqj0). Đã tìm và lập chỉ mục liên kết, chưa dùng khung hình video để đo hoặc giải camera.

## Độ khớp và phần chưa xác minh

[Phép căn sơ đồ](alignment.json) dùng 10 cặp mốc, có sai lệch RMS trên chính các mốc đó khoảng 4,10 m. Kiểm riêng các ký hiệu cổng trên hình với trục đường và hàng rào cho chênh lệch A 0,92 m, E 3,48 m, B 2,18 m, Kỹ Xưởng 3,85 m và F 12,04 m. A dùng điểm đường ở làn phía đông, không phải tâm cổng. F dùng vị trí cắt hàng rào, còn tim đường tiếp tục đến Lê Văn Chí. Các số trên chỉ diễn tả khác biệt giữa các nguồn. Diện tích trong đường bao OSM khoảng 164.490 m², khác con số khoảng 174.247 m² của nghiên cứu. Chưa có ranh đo đạc để phân xử.

[Camera A1](aerial.json) khớp 16 điểm ảnh dựa trên các mốc kiến trúc trong mô hình. RMS khoảng 15,56 px ở ảnh rộng 800 px. Không thể quy đổi thành độ chính xác toàn khuôn viên. Các mặt khuất, cao độ mái, mặt trong cổng E/F, vị trí quán gần B và vị trí cây vẫn cần đo. Ưu tiên lấy bản vẽ hoàn công có thước tỉ lệ và ảnh hai chiều tại cổng F, B, Kỹ Xưởng. Khi có khảo sát, căn lại lớp tham chiếu trước khi cập nhật tường, lối đi, bản đồ và vùng sự kiện.

## Dựng lại

Từ gốc dự án trong PowerShell, Python cần NumPy. Tour cần requests và thư mục 360 đã cung cấp. SciPy chỉ cần nếu tính lại camera. Giữ [trích xuất hiện có](footprints.json) để tái hiện cùng phiên bản dữ liệu. Script survey.py chỉ dùng khi muốn thay số liệu bản đồ.

```powershell
python Source/field/tour.py
python Photorealistic/Tools/campus.py
python Source/field/compare.py
python Source/field/fit_camera.py
& 'C:/Program Files/Blender Foundation/Blender 5.1/blender.exe' --background --factory-startup --python-exit-code 1 --python Source/field/build_blender.py
& 'C:/Program Files/Blender Foundation/Blender 5.1/blender.exe' --background Rebuilt/HCM-UTE_Field.blend --python-exit-code 1 --python Source/field/check_scene.py
$env:DIEMDANH_OUT = Join-Path $PWD 'Photorealistic/Build/DiemDanh-Field.exe'
python Photorealistic/Tools/run.py build
```

[Trình dựng](../../Photorealistic/Tools/field_site.py) sinh Grounds.glb và Grounds.json cùng lúc. Godot đọc dữ liệu cho va chạm, vùng mái và bản đồ. Blender nhập hai GLB, đặt gốc chỉnh sửa cho từng khối và thêm các lớp REF, camera, vật liệu và đèn. Chỉnh trực tiếp Blender cần xuất lại hình học và cập nhật dữ liệu va chạm tương ứng. Ảnh minh họa trong trang so sánh được chụp riêng bằng bài kiểm tra grounds của EXE, lưu trong Photorealistic/QA/field/visual.

Dữ liệu bản đồ phái sinh © OpenStreetMap contributors, [ODbL 1.0](https://www.openstreetmap.org/copyright). Hình chụp trong Rebuilt/refs dùng cục bộ để đối chiếu, tác quyền thuộc nguồn tương ứng.
