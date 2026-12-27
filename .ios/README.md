# Điểm Danh trên iPhone và iPad

Bản thử nghiệm cho thiết bị ARM64, đặt phiên bản hệ điều hành tối thiểu là iOS hoặc iPadOS 15.0. Cấu hình này chưa bảo đảm tốc độ chơi trên mọi máy. Trên thiết bị cũ, hãy bắt đầu ở mức **Hiệu năng**.

## Cài thử trên thiết bị cá nhân

1. Đăng nhập GitHub, mở [các lượt build iOS](https://github.com/dangminhtai/diem-danh-hcm-ute/actions?query=branch%3Aios) và chọn lượt **Điểm Danh iOS** có dấu tích xanh gần nhất.
2. Trong **Artifacts**, tải **DiemDanh-Xcode.zip** về Mac. Giải nén cả thư mục và mở **DiemDanh.xcodeproj**. Giữ tệp `.pck` và thư viện cạnh dự án.
3. Trong Xcode, thêm tài khoản Apple ở **Settings → Accounts**. Chọn target **DiemDanh**, mở **Signing & Capabilities**, bật **Automatically manage signing** và chọn **Team** của bạn. Nếu Apple báo trùng mã ứng dụng, đổi **Bundle Identifier** thành mã duy nhất của bạn.
4. Kết nối iPhone hoặc iPad, chọn máy làm đích chạy, bật **Developer Mode** nếu hệ thống yêu cầu và nhấn **Run**. Nếu dùng Personal Team miễn phí, bạn cần ký và cài lại khi hồ sơ hết hạn sau 7 ngày.

**DiemDanh-unsigned.ipa** là gói ứng dụng ARM64 chưa ký. Mở liên kết tải trên iPhone sẽ không tự cài game. GitHub Actions không có khóa cá nhân, chứng chỉ hay hồ sơ cấp phép của bạn. Để chia sẻ qua TestFlight, dùng tài khoản thuộc Apple Developer Program, chọn **Product → Archive** trong Xcode rồi tải bản đã ký lên App Store Connect.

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
