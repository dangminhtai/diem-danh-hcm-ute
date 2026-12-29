# Danh sách lỗi đã xử lý · Điểm Danh v1.0.0 (D1-104)

## 1. Biển tên tòa nhà bị dầm ban công cắt ngang (`THƯ VIỆN`, `KHU A`, `KHU B`, ...)
- **Nguyên nhân:** Trong hàm `gallery()` tại `Photorealistic/Tools/field_site.py`, dầm ban công tầng 2 (`g.box('stucco', 0, y+step-.085, outer-.84, w, .32, 2.52)`) nhô ra tới mặt ngoài `Z = outer + 0.42` (cao độ `Y = 3.365 .. 3.685`), trong khi tấm biển (`outer + 0.29`, mặt trước `outer + 0.375`) và chữ (`outer + 0.39`) đều nằm **lùi vào trong dầm**, khiến dầm cắt ngang qua giữa chữ của toàn bộ các tòa nhà dùng `gallery()`.
- **Cách sửa:**
  1. Đẩy đồng bộ tấm biển, chữ và đèn chiếu biển ra phía trước mặt dầm (`outer + 0.42`) trong `Photorealistic/Tools/field_site.py`:
     - Tấm biển (`file`): `Z = outer + 0.51` (mặt sau `outer + 0.425`, áp sát mặt trước dầm).
     - Chữ (`g.sign`): `Z = outer + 0.61`.
     - Đèn (`lampcold` / `light`): `Y = 3.00`, `Z = outer + 0.49` / `outer + 0.62`.
  2. Mở rộng biên lọc `replaced()` trong `Photorealistic/Game/Scripts/world.gd` (`z` của `Dorm_D` và `B_Cross` thêm `±0.5 m`) để không bị lọt lại biển `KHU B` / `KÝ TÚC XÁ D` cũ từ `Grounds.json` đè lên biển mới của `NightCampus.json`, đồng thời đẩy biển `B 109 → 106` trong `Source/tai/geometry.py` ra `Z = 7.58 / 7.63` để không bị cột cắt ngang.
  3. Chạy `python Photorealistic/Tools/field_site.py`, rebuild `NightCampus.glb` bằng Blender 5.1, chạy `python Photorealistic/Tools/run.py import` và xuất lại `Build/DiemDanh-D1-104.exe`.

## 2. Xác minh & hiển thị GPU NVIDIA RTX 3050 Ti
- **Kiểm tra thực tế:**
  - Bản export template Windows của Godot 4.8 đã xuất sẵn cờ `NvOptimusEnablement` và `AmdPowerXpressRequestHighPerformance`.
  - Khi chạy kiểm tra với `--verbose`, Godot Vulkan tự chọn đúng card rời:
    `Vulkan 1.4.341 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3050 Ti Laptop GPU`.
- **Cách sửa / hiển thị rõ:**
  - Cập nhật overlay **F3** trong `Photorealistic/Game/Scripts/interface.gd` để hiển thị trực tiếp tên GPU đang render (`RenderingServer.get_video_adapter_name()`) ngay cạnh số FPS.
  - Lưu ý: trên laptop 2 GPU (Intel Iris Xe + NVIDIA RTX 3050 Ti), Windows vẫn dùng Intel để xuất hình ra màn hình trong khi NVIDIA dựng khung hình 3D.

## 3. Đồ họa chế độ "Hiệu năng" bị mờ
- **Nguyên nhân:** `Photorealistic/Game/Scripts/main.gd` đặt `viewport.scaling_3d_scale = [.68, .852, 1.0][int(settings.detail)]`, khiến mức **Hiệu năng** render 3D ở 68% độ phân giải rồi phóng to bằng FSR + FXAA.
- **Cách sửa:** Giữ `viewport.scaling_3d_scale = 1.0` ở cả ba mức đồ họa và chỉ dùng `SCREEN_SPACE_AA_FXAA` từ mức **Cân bằng** trở lên; mức **Hiệu năng** tối ưu bằng cách tắt SSAO, SSR, Volumetric Fog, bóng đèn và giảm hạt mưa trong `atmosphere.gd`.

## 4. Intro KTX D1-104 & đèn pin che đồng hồ `22:00`
- **Nguyên nhân:** Đèn pin (`PickupTorch`) đặt ở `z = -307.39` trùng trục nhìn ngay trước đồng hồ báo thức (`z = -307.33`); cảnh mở đầu chưa có hoạt cảnh dậy từ giường và tương tác trực tiếp tắt báo thức.
- **Cách sửa:**
  - Dời `PickupTorch` sang `z = -307.98`, thêm điểm tương tác `alarm` / `phone` / `schedule` và làm rõ chữ tờ Thời khóa biểu (`01/04 · Machine Learning · A5-401`) trong `Source/tai/geometry.py`, dựng lại bằng Blender 5.1 (`Source/tai/build.py`).
  - Thêm chế độ `wake` (`wake_loop`) trong `Photorealistic/Game/Scripts/main.gd`: mở mắt trên giường tầng → ngồi dậy → bước xuống sàn → người chơi tự bấm `E` tắt đồng hồ báo thức đang reo 3D trên bàn rồi xem điện thoại / thời khóa biểu.
