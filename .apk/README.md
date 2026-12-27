# Điểm Danh · Android ARM64

Bản thử nghiệm cho điện thoại ARM64, chơi ngoại tuyến ở màn hình ngang. Mã Android nằm ở nhánh `android-apk`. Bản Windows giữ nguyên ở [Photorealistic/Game](../Photorealistic/Game).

## Preview 2

Menu dùng ảnh hành lang trong kho, không dựng tầng A11 khi khởi động. Sau khi chọn ca, màn hình hiển thị bước đang chạy và số giây đã qua. Mô hình nạp ở luồng nền. Bản này giới hạn cạnh dài của các ảnh vật liệu và đạo cụ ở 512 px để giảm bộ nhớ. Nút **Cao** tăng độ phân giải khung hình và hiệu ứng, không khôi phục chi tiết của ảnh gốc.

Tên ứng dụng **Điểm Danh P2** và mã gói riêng cho phép cài song song với Preview 1. Mỗi bản giữ tiến độ riêng.

## Tải về điện thoại

Tìm tệp APK ở [GitHub Releases](https://github.com/dangminhtai/diem-danh-hcm-ute/releases). Để lấy bản kiểm thử từ Actions, làm theo các bước dưới đây.

1. Đăng nhập GitHub trên trình duyệt và mở [các lượt build Android](https://github.com/dangminhtai/diem-danh-hcm-ute/actions?query=branch%3Aandroid-apk).
2. Chọn lượt **Điểm Danh Android** có dấu tích xanh mới nhất. Ở **Summary**, nhấn **Tải Điểm Danh cho Android ARM64** hoặc tìm **DiemDanh-Android-arm64.apk** trong **Artifacts**.
3. Mở APK đã tải để cài thử. Nếu muốn đối chiếu tệp, xem mã SHA-256 trong Summary.

APK được ký bằng khóa thử nghiệm riêng cho mỗi lượt build. Nếu đã cài một bản thử có chữ ký khác, Android có thể từ chối cập nhật. Gỡ ứng dụng sẽ xóa tiến độ cục bộ. Tệp trên Actions có thời hạn lưu. Bản thử chưa qua kiểm tra trên điện thoại thật.

## Điều khiển

- Kéo cần bên trái để đi. Kéo ra ngoài vòng để chạy. Vuốt bên phải để nhìn.
- Chạm **Dùng** khi hướng tâm vào đồ vật. Dùng nút này để vào tủ, chạm **Ra tủ** để ra.
- **Đèn** bật hoặc tắt đèn pin. **Chớp** làm thực thể khựng lại khi chiếu đúng hướng. Chạm **Cúi** lần nữa để đứng lên.
- **Sổ tay** mở sơ đồ và hồ sơ. **Dừng** hoặc nút quay lại của Android để tạm dừng. Chạm trực tiếp vào lựa chọn, công tắc và bàn phím số.
- Mặc định dùng đồ họa **Hiệu năng**. Trong **Thiết lập**, có thể đổi độ sáng, độ nhạy vuốt, mức đồ họa và giảm rung, chớp sáng.

## Dựng lại

Khi đẩy thay đổi vào `.apk/` hoặc `Photorealistic/Game/` trên nhánh `android-apk`, [GitHub Actions](../.github/workflows/android-apk.yml) dựng và kiểm tra tệp, chỉ tải APK lên. Chạy lại bằng **Re-run all jobs**.

Trên Linux x86_64 có Bash, curl, tar, patch, unzip, OpenSSL, JDK 17+ và Android SDK (platform-tools và build-tools), đặt `JAVA_HOME` và `ANDROID_HOME`, rồi chạy từ thư mục gốc:

```sh
bash .apk/build.sh
```

Script tải Godot 4.8 stable và export templates, đối chiếu SHA-256, chạy kiểm thử headless, xuất và xác minh chữ ký của `dist/DiemDanh-Android-arm64.apk`. Để ký các bản cập nhật bằng cùng một khóa trên máy riêng, cung cấp `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` và `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` qua môi trường. Giữ khóa và mật khẩu ngoài kho mã.

Để mở bản Android trong Godot trên Linux, chạy `bash .apk/stage.sh /tmp/DiemDanhMobile` với đường dẫn chưa tồn tại. Mở `project.godot` trong thư mục vừa tạo. Script ghép mã chung với `mobile.patch`, `touch.gd` cơ chế tải cảnh trong `level_load.gd` và preset Android. Nếu sửa logic chung, kiểm tra lại patch trước khi build.
