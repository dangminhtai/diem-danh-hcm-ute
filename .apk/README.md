# Điểm Danh · Android ARM64

> **Mùa 2 · 1.2.0** dùng com.dangminhtai.diemdanh.nguoikythay, mã 120, khóa thử riêng. Chọn Người ký thay ở tựa game. [Kết quả và giới hạn kiểm tra](../Season2/QA.md). Liên kết tải v1.1.1 trong phần dưới chỉ dành cho bản gốc.

Bản **v1.1.1** cho điện thoại ARM64, chơi ngoại tuyến ở màn hình ngang. Dự án dùng chung [mã nguồn Godot](../Photorealistic/Game) với Windows. Phiên bản này có 20 điểm chọn trên bản đồ và 13 cuộc chạm trán ngoài trời trong ca trực.

## Tải về điện thoại

Cài [DiemDanh-v1.1.1-Android-arm64.apk](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.1.1/DiemDanh-v1.1.1-Android-arm64.apk) từ [GitHub Releases](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/tag/v1.1.1). Mở **Điểm Danh 1.1.1**. Mã gói riêng cho phép cài song song với v1.1.0 và các bản Preview. Mỗi ứng dụng giữ tiến độ riêng. Gỡ ứng dụng sẽ xóa tiến độ cục bộ.

Menu dùng ảnh hành lang trong kho, không dựng tầng A11 khi khởi động. Sau khi chọn ca, màn hình hiển thị bước đang chạy và số giây đã qua. Android dùng OpenGL ES 3 và nạp lần lượt từng mô hình, cập nhật màn hình giữa các lần nạp. Bản này giới hạn cạnh dài của các ảnh vật liệu và đạo cụ ở 512 px để giảm bộ nhớ. Nút **Cao** tăng độ phân giải khung hình và hiệu ứng, không khôi phục chi tiết của ảnh gốc.

Mỗi bản dựng tự động dùng khóa thử nghiệm riêng. Android sẽ từ chối cập nhật cùng mã gói nếu chữ ký thay đổi. Bản thử chưa qua kiểm tra trên điện thoại thật.

## Điều khiển

- Kéo cần bên trái để đi. Kéo ra ngoài vòng để chạy. Vuốt bên phải để nhìn.
- Chạm **Dùng** khi hướng tâm vào đồ vật. Dùng nút này để vào tủ, chạm **Ra tủ** để ra.
- **Đèn** bật hoặc tắt đèn pin. **Chớp** làm thực thể khựng lại khi chiếu đúng hướng. Chạm **Cúi** lần nữa để đứng lên.
- **Bản đồ** mở sơ đồ khuôn viên khi ở ngoài trời. Chạm tên điểm đến để chỉ đường, chuyển trang để xem 10 địa điểm còn lại. Chọn **Mục tiêu** để quay về nhiệm vụ.
- **Sổ tay** mở sơ đồ và hồ sơ. **Dừng** hoặc nút quay lại của Android để tạm dừng. Chạm trực tiếp vào lựa chọn, công tắc và bàn phím số.
- Mặc định dùng đồ họa **Hiệu năng**. Trong **Thiết lập**, có thể đổi độ sáng, độ nhạy vuốt, mức đồ họa và giảm rung, chớp sáng.

## Dựng lại

Chạy [quy trình build](../.github/workflows/release.yml) bằng **Run workflow** để kiểm tra EXE và APK trên GitHub Actions. Bản dựng thủ công chỉ tạo tệp trong mục **Artifacts** của lượt chạy. Khi đẩy ghi chú phát hành mới khớp phiên bản vào nhánh `main`, quy trình tạo GitHub Release sau khi các bài kiểm tra đạt yêu cầu.

Trên Linux x86_64 có Bash, curl, tar, patch, unzip, OpenSSL, JDK 17+ và Android SDK (platform-tools và build-tools), đặt `JAVA_HOME` và `ANDROID_HOME`, rồi chạy lệnh sau từ thư mục gốc.

```sh
bash .apk/build.sh
```

Script tải Godot 4.8 stable và export templates, đối chiếu SHA-256, chạy kiểm thử headless, xuất và xác minh chữ ký của `dist/DiemDanh-Android-arm64.apk`. Để ký các bản cập nhật bằng cùng một khóa trên máy riêng, cung cấp `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` và `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` qua môi trường. Giữ khóa và mật khẩu ngoài kho mã.

Để mở bản Android trong Godot trên Linux, chạy `bash .apk/stage.sh /tmp/DiemDanhMobile` với đường dẫn chưa tồn tại. Mở `project.godot` trong thư mục vừa tạo. Script ghép mã chung với `mobile.patch`, `touch.gd`, cơ chế tải cảnh trong `level_load.gd` và preset Android. Nếu sửa logic chung, kiểm tra lại patch trước khi build.
