> **v1.2.0 công khai** dùng hiệu ứng nhiễu không lời do Tools/radio_noise.py tạo và phụ đề. Các đánh giá giọng nói và mức âm dưới đây chỉ áp dụng cho bản thử nội bộ trước đó.

# Phòng đã có người · Bản thử nội bộ 1.1.1-s2-test

Thử ngày 28–29/12/2026, giờ Việt Nam. Bản nền 7f97815b13689c233bc7377d1db7caf121599c92, Godot 4.8 stable 6b1d9928d, Blender 4.3.2. Nhánh feature/nguoi-ky-thay cục bộ. Không có tag hoặc bản phát hành.

## Chơi

Mở DiemDanh-NguoiKyThay.exe trên Windows x64, hoặc cài APK ARM64. Chọn **Mùa 2 · Người ký thay** ngay phía trên **Thoát**, rồi chọn **Ca trực độc lập** hoặc một hồi ức. Khi có lượt chơi dở, nút Tiếp tục xuất hiện đầu danh sách. Chơi lại bắt đầu lượt mùa 2 mới, giữ kết quả hoàn thành gần nhất cho tới khi lại kết tập. Chơi được Tập 1 từ sân đến khi trả chìa và trở về trình đơn. Không có nút vào Tập 2–5.

WASD đi, Shift chạy, chuột xoay, E hoặc chuột trái dùng, F bật đèn pin, Tab xem phiếu và lời đã nghe, Q hoàn tác ghế, H tăng gợi ý, M mở bản đồ và hỗ trợ, Esc tạm dừng. Chạm cần trái để đi, kéo bên phải để nhìn, chạm Dùng để tương tác. Tăng thời gian giữ chốt trong bản đồ. Giảm rung và chỉnh âm lượng thoại trong tạm dừng.

Vào cửa rồi tiến gần máy in giữa quầy. Lùi một bước. Có thể thử khe trả chìa trước khi tra sổ. Khi mục tiêu yêu cầu soi phiếu, tìm bảng kẹp trên bàn dài đối diện từng công tắc. Bản đồ vẽ đường vàng, chấm trắng chỉ người, cửa đỏ còn khóa. Xem CUA.md và MUA_2.md nếu cần lời giải. Âm thanh có tiếng bất ngờ.

Windows dùng thư mục %APPDATA%/HCM-UTE/DiemDanh. Mùa 2 chỉ đọc night.cfg qua profile cũ. Tiến độ, bằng chứng, hồ sơ hoàn thành, đèn và ghế nằm ở borrow.cfg riêng, có .bak. Lưu theo mốc an toàn khi vào phòng. Bản APK dùng mã gói riêng com.dangminhtai.diemdanh.nguoikythay, không tự nhập dữ liệu cũ của ứng dụng khác. Có thể chọn trực tiếp hồi ức. Không gỡ ứng dụng cũ để thử bản này.

## Kiểm thử có hình ảnh

EXE có PCK nhúng. Tệp Test.pck dùng cho lượt chơi trỏ đến chính DiemDanh-NguoiKyThay.exe. Chạy bằng mẫu Godot Linux release cùng phiên bản qua Xvfb, OpenGL Compatibility, Mesa llvmpipe. Không đọc thư mục dự án. Kiểm tra được nội dung đóng gói, chưa kiểm tra khởi động, Direct3D hay Vulkan của Windows. Tệp video dùng âm thanh Godot ghi nội bộ. Lượt X11 tương tác chạy đầu ra Dummy.

| Kiểm tra | Trạng thái | Dữ liệu |
|---|---|---|
| Nhập bàn phím và chuột trong bản thường, không cờ QA | PASS | Mở tựa, chọn Có mặt, đọc thẻ, ghi nhận phiếu 812, phục hồi đèn, chỉnh ba ghế, mở chốt trong lượt đầu, đối chứng, thả chìa, bị bắt, thử lại, hết tập, mở màn chơi lại rồi quay về tựa |
| Thời lượng mục tiêu 20–30 phút | NOT TESTED với người mới | Lượt điều khiển có biết lời giải mất khoảng 321 giây tính tới ảnh kết, gồm dừng đọc và điều khiển từ xa. Đồng hồ chơi lưu 248,27 giây. Lượt này ngắn hơn mục tiêu |
| Cảnh mở | PASS | Lúc chọn Có mặt tới ảnh đầu máy in khoảng 39,5 giây. Lùi rồi lấy sổ. Ảnh QA/hands/11.png và 12.png |
| Bản đóng gói, chạy EXE trực tiếp trên Windows | BLOCKED | Linux không có máy ảo Windows. Wine 10 dừng ở cả lệnh kiểm tra môi trường với free(): invalid pointer. Không phải lỗi game đã xác định |
| APK cài và chạy, tải asset trên máy thật, cảm ứng đa điểm, loa và tai nghe | BLOCKED | Không có thiết bị Android kết nối hoặc KVM cho AVD. Chưa đo trên Redmi Note 14 5G |
| Ảnh ngày và đêm | PASS về chụp ảnh | 6 cặp ở QA/s2review. Cùng chân máy trong game. Chưa đủ dữ liệu đo hoặc chụp lại góc tour chính xác |
| Lời thoại đúng chất giọng miền Nam | FAIL | Nghe thiên Bắc. Thu lại tên và số phòng để duyệt phát âm, xem THU_AM.md |

Phân loại lượt nhập. Agent quan sát từng ảnh, quyết định thao tác, dùng xdotool gửi phím và chuột theo từng cụm vào cửa sổ thật, có định thời giữ nút. Không đặt tọa độ, chèn đồ hay thay save. Đây không phải lượt của người chơi độc lập. QA/hands/events.txt có giờ thao tác, borrow.cfg là kết quả của hồ sơ thử cô lập. Thời gian ngoài đo từ khi bấm bắt đầu đến khi chụp được màn kết, có vài giây đệm cuối. Lượt đầu trước khi sửa sảnh kiểm tra sổ, bản đồ, tạm dừng, về menu, nạp lại ở quầy. Ảnh nằm riêng trong QA/manual.

## Tự động

| Bộ thử | Kết quả | Phạm vi |
|---|---|---|
| Tám bộ cũ trên PCK | PASS 214/214 | storage 16, navigation 14, controls 24, systems 14, route 40, resume 3, cinema 8, grounds 95 |
| s2 | PASS 48/48 | Bốn lựa chọn mở đầu, khứ hồi cửa, va chạm, sáu điểm hồi, hồ sơ v1.1.1 nhánh Tan học không đổi, lưu ghế và chốt, pause, bị bắt, thử lại, file dự phòng, nối thoại cuối |
| s2walk | PASS 53/53 | Vắng mặt, ký thay, cả tuyến bí mật, 215,05 m. Mô phỏng 103,77 giây, thời gian ngoài 114,42 giây |
| s2audit | PASS 46/46 | Tan học, đối chứng, 167,59 m. Mô phỏng 86,38 giây, thời gian ngoài 87,87 giây |
| s2sound | PASS 8/8 | Vị trí và mức phát bốn hướng, cảm nhận trái phải và trước sau được đo riêng trong Audio/stereo.csv |
| s2touch | PASS 46/46 | Sự kiện chạm vào các nút trên đường đối chứng. Di chuyển bằng vectơ mô phỏng. Không xác nhận được tương tác hai ngón ngoài đời |
| Bản vá và đóng gói Android | PASS | patch --fuzz=0 có dịch số dòng. TOUCH PASS của bản cũ, 46/46 trên dự án tạm. Mã 112, min SDK 24, target 36. apksigner v2/v3, kiểm tra nén APK, kiểm tra có đủ sáu clip cùng Borrow.glb và JSON |
| Dựng lại nội thất | PASS | 23 mesh, 133 hộp tĩnh, 29 điểm dùng gồm năm cửa. Mở lại .blend thành công, hệ mét và sáu camera |
| Số đo khuôn viên hoặc nội thất thật | NOT TESTED | Không có đo đạc đủ cho việc xác nhận tỉ lệ và mặt bằng |

Bộ journey đi bằng vật lý và tác động vào xử lý input. Kịch bản biết tuyến đi và tọa độ vật. Chỉ các ca thử đơn lẻ và chụp đối chiếu đặt lại vị trí. s2review không tính là bộ kiểm tra điều kiện. Video QA/movie/DoiChung.mp4 dài 90,67 giây, là ghi hình một lần chạy s2audit có menu, chuyển cảnh và khung chờ. Không dùng video này để kết luận thời lượng chơi tay. Không cộng dồn các lần chạy lặp.

## Vấn đề đã phát hiện

- Đã sửa vách chắn sảnh, tầm nhìn ở trụ kính, lưới tìm đường sau khi dịch ghế, vị trí khớp tay, mốc nghe lại sau khi thoát, hiệu ứng định hướng phía sau. Chạy lại hai nhánh sau khi xuất.
- Ghế ở bàn C có thể cản bước ngang. Lùi một bước để đi vòng. Ở góc quá sát cửa chính cần lùi lại hoặc ngắm đúng tay nắm. Không kẹt ở hai vị trí này trong lượt kiểm tra.
- Nếu bị bắt sau khi đã thả chìa, thử lại đứng bên ngoài ngưỡng với chìa đã trả. Màn hình chết nói chung là thử lại từ quầy, chưa chỉ rõ vị trí ngoài cửa trong tình huống này.
- Có cảnh báo V-Sync và khử răng cưa với OpenGL software. Blender thiếu Draco, dùng GLB thường. aapt2 báo tham chiếu themed_icon.xml tùy chọn, chưa kiểm tra hiển thị biểu tượng thích ứng trên máy. APK dùng khóa thử tạm, không cung cấp khóa ký. EXE chưa có chữ ký nhà phát hành.
- Hồi ức Tan học giữ tên Nguyễn An Linh trên nhãn. A11 không sửa kịch bản, 41 sinh viên, dòng 42, ba băng và ba kết thúc. Hai phòng nhóm và hành lang nối là bản sáng tác có tham khảo. Chưa có nội thất chơi được ở các tập sau.

## Chạy lại

Trong Windows với Python 3, đặt file EXE ở thư mục hiện tại, chọn thư mục kết quả mới chưa tồn tại. Từ thư mục đã giải nén hồ sơ hoặc gốc repo chạy lệnh sau. Kịch bản tạo bản sao tạm của EXE, chạy QA qua hồ sơ qa-* của game. Có thể thêm --compat để thử OpenGL.

```powershell
python Season2/kiem_tra.py .\DiemDanh-NguoiKyThay.exe --out .\qa-win
```

Từ thư mục gốc mã nguồn, có thể chạy riêng kiểm tra và tạo lại bản dựng. Dùng Blender 4.3.2 và Godot 4.8 stable kèm mẫu xuất cùng phiên bản. Nếu không đổi hình học, bỏ qua lệnh Blender.

```powershell
blender -b --factory-startup --python-exit-code 1 -P Photorealistic/Tools/borrow.py
godot --headless --path Photorealistic/Game --import
godot --headless --path Photorealistic/Game --fixed-fps 60 -- --qa=s2
godot --path Photorealistic/Game -- --qa=s2walk --out=./ky-thay
godot --path Photorealistic/Game -- --qa=s2audit --out=./doi-chung
New-Item -ItemType Directory -Force Photorealistic/Build
godot --headless --path Photorealistic/Game --export-release Windows ../Build/DiemDanh-NguoiKyThay.exe
```

Máy Linux có SDK Android và JDK có thể dùng bash .apk/build.sh. Lần dựng nội bộ dùng cùng bản vá và preset với SDK đặt sẵn, mẫu xuất chính thức, khóa tạm và công cụ kiểm tra chữ ký. Không dùng quy trình phát hành.

## Tiếp tục

Chạy kiem_tra.py trên Windows rồi đo một lượt người chưa biết lời giải, ghi riêng thời gian ở quầy, đọc, nhóm 01, nhóm 02 và chạy ra. Ưu tiên sửa nhịp suy luận và thiếu dấu mốc nhận biết. Không tăng thời lượng bằng khóa chờ. Sau khi duyệt Tập 1 mới dựng lớp ở trục cửa sổ (0, 5.3, 13.58), dùng ảnh 006 để dựng hai mạch đèn. Kết quả mùa trước lấy ở record.last.decision và record.last.proof, kể cả khi run đã bắt đầu lại. Không lấy quyết định từ ô chơi dở. Dùng signed để đổi lời chỉ sai của loa. Luôn để dấu phấn đọc được khi tắt tiếng. Chưa gắn đích đến này vào menu.
