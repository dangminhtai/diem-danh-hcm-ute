# Điểm Danh trên iPhone và iPad

Bản thử nghiệm dành cho iPhone và iPad ARM64 chạy iOS hoặc iPadOS từ 15.0. Đây là phiên bản tối thiểu đặt trong gói ứng dụng. Hiệu năng còn tùy vào CPU, GPU và dung lượng RAM của máy. Trên thiết bị cũ, hãy bắt đầu ở mức **Hiệu năng**.

## Cài thử trên thiết bị cá nhân

1. Đăng nhập GitHub, mở [các lượt build iOS](https://github.com/dangminhtai/diem-danh-hcm-ute/actions?query=branch%3Aios) và chọn lượt **Điểm Danh iOS** gần nhất có cả hai bước **export** và **device** thành công. Bước **simulator** kiểm tra riêng việc vào menu trên máy ảo.
2. Trong **Artifacts**, tải **DiemDanh-Xcode.zip** về Mac. Giải nén cả thư mục và mở **DiemDanh.xcodeproj**. Giữ tệp `.pck` và thư viện cạnh dự án.
3. Trong Xcode, thêm tài khoản Apple ở **Settings → Accounts**. Chọn target **DiemDanh**, mở **Signing & Capabilities**, bật **Automatically manage signing** và chọn **Team** của bạn. Nếu Apple báo trùng mã ứng dụng, đổi **Bundle Identifier** thành mã duy nhất của bạn.
4. Dự án đã chọn **Debug** cho lệnh **Run** để ký bằng chứng chỉ phát triển và giữ **Release** khi lưu bản phân phối bằng **Archive**. Nếu dùng gói cũ, đặt **Product → Scheme → Edit Scheme… → Run → Info → Build Configuration** thành **Debug**. Nếu Xcode báo xung đột khi tự quản lý chữ ký, kiểm tra **Build Settings → Code Signing Identity** và chọn **Apple Development** cho cấu hình dùng để chạy thử.
5. Kết nối iPhone hoặc iPad, chọn máy làm đích chạy, bật **Developer Mode** nếu hệ thống yêu cầu và nhấn **Run**. Nếu dùng Personal Team miễn phí, bạn cần ký và cài lại khi hồ sơ hết hạn sau 7 ngày.

**DiemDanh-unsigned.ipa** là gói ứng dụng ARM64 chưa ký. Mở liên kết tải trên iPhone sẽ không tự cài game. GitHub Actions không có khóa cá nhân, chứng chỉ hay hồ sơ cấp phép của bạn. Để chia sẻ qua TestFlight, dùng tài khoản thuộc Apple Developer Program, chọn **Product → Archive** trong Xcode rồi tải bản đã ký lên App Store Connect.

## Thử trên trình giả lập

Với Mac Intel có Xcode, tải **iOS-simulator** trong cùng lượt build, giải nén gói ngoài rồi giải nén **DiemDanh-Simulator.zip**. Mở **Xcode → Open Developer Tool → Simulator**, khởi động một iPhone và kéo **DiemDanh.app** vào cửa sổ máy ảo. Tác vụ lưu ảnh **Title.png** sau khi có dấu `DD_TITLE` và kiểm tra được các điểm màu đỏ, trắng của menu để tránh chụp nhầm logo Godot. Ảnh **Attempt-*.png** chỉ dùng chẩn đoán khi chưa xác nhận được menu.

Gói giả lập chỉ dùng cho Simulator x86_64. Thư viện Godot 4.8 cho Simulator trong bộ xuất này chứa mã Intel, còn AccessKit chỉ có ARM64. [Script kiểm thử](simulator.sh) biên dịch lại AccessKit 0.23.1 từ mã nguồn cố định cho x86_64 trong thư mục tạm. Thao tác này không thay đổi thư viện dùng trên iPhone và iPad thật. Trên Mac Apple Silicon, dùng dự án Xcode và chọn thiết bị iOS thật để chạy.

## Chơi ngang màn hình

- Kéo cần trái để đi, kéo ra ngoài vòng để chạy. Vuốt bên phải để nhìn. Chạm **Dùng** để lấy thẻ, đọc, vào tủ hoặc mở cửa.
- Chạm **Chớp** để cản thực thể, **Đèn** để bật tắt đèn pin và **Cúi** để đổi tư thế.
- **Sổ tay** mở sơ đồ và gợi ý. **Dừng** mở menu tạm dừng. Game tự lưu khi đạt mốc, dữ liệu lưu cục bộ trên từng thiết bị.
- Mức **Hiệu năng** giới hạn ở 30 khung hình/giây. **Cân bằng** và **Cao** nâng giới hạn lên 60. Nếu giật, giảm mức đồ họa. Khi báo lỗi tải cảnh, ghi lại số bước và thời gian trên màn hình.

## Dựng lại từ nguồn

Trên macOS đã có Xcode và Python 3.9 trở lên, dùng nhánh `ios` và chạy từ gốc kho.

```sh
bash .ios/build.sh
```

Kết quả nằm trong `dist/ios/`. Lệnh tải Godot 4.8 stable và export templates, xác minh SHA-256, chạy kiểm thử rồi gọi Xcode. Cấu hình iOS dùng Compatibility để tránh yêu cầu chip A12 của trình kết xuất Mobile. Trò chơi xử lý vùng an toàn của màn hình, hỗ trợ cả hai chiều ngang và giữ tâm ngắm giữa khung hình.

Muốn chỉnh sửa trong Godot, chạy `python3 .ios/stage.py /tmp/DiemDanhIOS` với đường dẫn chưa tồn tại. Mở `project.godot` ở đó. Đổi Team ID tạm thời `UNASSIGNED` thành Team ID của bạn nếu tự xuất bản từ editor.

[stage.py](stage.py) lấy game từ [Photorealistic/Game](../Photorealistic/Game) và tái sử dụng điều khiển cảm ứng, menu nhẹ cùng bộ tải cảnh trong [.apk](../.apk). Chỉ sửa bản nguồn và các tệp cấu hình đã đưa vào Git. Thư mục dựng tạm được tạo lại mỗi lần chạy.

[Hướng dẫn của Godot về iOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) · [Tài khoản nhà phát triển Apple](https://developer.apple.com/help/account/basics/about-your-developer-account) · [TestFlight](https://developer.apple.com/testflight/)
