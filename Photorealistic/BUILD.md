# Mở dự án và dựng lại game

Chạy các lệnh PowerShell sau trong thư mục `Photorealistic`. Để chơi, [tải DiemDanh.exe](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.1.0/DiemDanh.exe) và mở trực tiếp. Tệp EXE và video được phân phối qua [GitHub Releases](https://github.com/dangminhtai/diem-danh-hcm-ute/releases). Các thư mục `Build`, `Preview`, `Dist` do công cụ tạo ra trên máy.

Để đóng gói đồng thời bản Windows và [Android ARM64](../.apk/README.md), mở [GitHub Actions](../.github/workflows/release.yml) và chọn **Run workflow**. Bước Windows chạy thử tệp EXE tách khỏi thư mục dự án. Bước Android kiểm tra chữ ký, nội dung APK, sau đó thử khởi động và mở bản đồ trên Android 14 giả lập. Một lượt chạy thủ công không công bố bản phát hành.

## Mã nguồn Godot

Mở [Game/project.godot](Game/project.godot) bằng Godot 4.8 stable và nhấn F5. [Main.tscn](Game/Main.tscn) khởi tạo nhân vật, hai khu vực, giao diện và âm thanh lúc chạy. Vì vậy khung nhìn 3D trong trình chỉnh sửa ban đầu có ít đối tượng. Có thể mở trực tiếp các GLB trong [Game/Models](Game/Models) để xem phần hình học tĩnh.

| Thành phần | Vị trí |
| --- | --- |
| Luồng chơi và điều khiển | [main.gd](Game/Scripts/main.gd), [walker.gd](Game/Scripts/walker.gd) |
| Dữ liệu cốt truyện, sổ tay và lưu tiến độ | [story.gd](Game/Scripts/story.gd), [interface.gd](Game/Scripts/interface.gd), [profile.gd](Game/Scripts/profile.gd) |
| AI, tìm đường và chỉ dẫn | [presence.gd](Game/Scripts/presence.gd), [routes.gd](Game/Scripts/routes.gd), [guide.gd](Game/Scripts/guide.gd) |
| Vật liệu, ánh sáng, mưa và cabin | [world.gd](Game/Scripts/world.gd), [finishes.gd](Game/Scripts/finishes.gd), [atmosphere.gd](Game/Scripts/atmosphere.gd), [elevator.gd](Game/Scripts/elevator.gd), [shaders](Game/Shaders) |
| Âm thanh | [soundscape.gd](Game/Scripts/soundscape.gd), [Game/Audio](Game/Audio) |
| Chế độ kiểm tra chạy tự động | [tests.gd](Game/Scripts/tests.gd), [verify_release.py](Tools/verify_release.py) |

## Xuất Windows x64

Đã thử bằng Python 3.12.4, Godot 4.8 stable Windows x86_64 và export template khớp phiên bản. Tài nguyên chạy game đã có sẵn trong `Game`. Bước xuất EXE không cần tải lại mô hình, tạo lại nhạc hoặc mở Blender.

Trên máy đã dựng game, trình chạy tìm Godot portable trong `%LOCALAPPDATA%\HCMUTE-Nightshift\Godot`. Ở máy khác, dùng [Godot 4.8 stable và export templates](https://github.com/godotengine/godot/releases/tag/4.8-stable). Cài template bằng trình quản lý của Godot hoặc để hai tệp `windows_release_x86_64.exe` và `windows_debug_x86_64.exe` trong thư mục `templates` cạnh editor. Biến môi trường `GODOT4` cho phép chọn đường dẫn editor.

```powershell
# Bỏ dòng dưới khi dùng đúng cache portable đã có trên máy dựng game.
$env:GODOT4 = 'D:\Godot\Godot_v4.8-stable_win64.exe'

python Tools/run.py import
python Tools/run.py check
python Tools/run.py export
```

Có thể dùng một lệnh `python Tools/run.py build` để nhập tài nguyên rồi xuất. Mặc định lệnh ghi lại `Build\DiemDanh.exe`, nên đóng bản game đang chạy trước. Để thử ở đường dẫn riêng, dùng lệnh sau trong cùng phiên PowerShell.

```powershell
$env:DIEMDANH_OUT = Join-Path (Get-Location) 'QA\local-build\DiemDanh.exe'
python Tools/run.py build
python Tools/verify_release.py --folder local-test storage navigation systems route resume controls review graphics cinema soundcheck perf grounds
Remove-Item Env:\DIEMDANH_OUT
```

Trình chạy dùng [cấu hình Windows](Game/export_presets.cfg) với PCK nhúng trong EXE. Khi dùng template portable, đường dẫn cục bộ chỉ được chèn lúc xuất rồi khôi phục. [Tài liệu xuất bản cho Windows](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html) trình bày các tùy chọn của Godot.

Mã SHA-256 của hai gói đã dùng cho lần dựng trên máy này nằm dưới đây.

| Gói | SHA-256 |
| --- | --- |
| Godot_v4.8-stable_win64.exe.zip | `a7e86c1dcbf8a1846f5f26c3d35a2bdd222459b5fc74c52f13f4422941e38001` |
| Godot_v4.8-stable_export_templates.tpz | `b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78` |

## Dựng lại hình học hoặc âm thanh khi cần

Các script Python bên dưới chỉ cần thiết nếu sửa hình học hoặc bản phối. Dữ liệu gốc cho cổng, tháp và bàn ghế được đọc từ `..\HCM_UTE.glb`. Các script sinh tệp mới trong `Game\Models` và `Game\Audio`.

```powershell
python -m pip install -r Tools/requirements.txt
python Tools/campus.py
python Tools/wing.py
python Tools/presence.py
python Tools/sound.py
python Tools/tapes.py
python Tools/run.py build
```

Dựng âm thanh cần FFmpeg trong PATH và các bản WAV thô do tác giả lưu riêng trong `Art`. Kho công khai có đủ 39 tệp OGG để chơi và xuất EXE. Nếu chỉ có bản clone, bỏ qua `sound.py` và `tapes.py`. Không đổi thứ tự `sound.py` và `tapes.py` vì các đoạn băng dùng lại tiếng động đã xuất. Các vật liệu và mô hình đã tải có danh mục trong [materials.json](Art/materials.json) và [details.json](Art/details.json). Nếu muốn tải lại, dùng `python Tools/assets.py` rồi `python Tools/detail.py`, sau đó nhập lại tài nguyên. Các tệp tại nguồn có thể thay đổi theo thời gian.

Xem [hướng dẫn khuôn viên](CAMPUS.md) khi thay đổi hình học ngoài trời. Giữ các tệp `.glb.import` trong Git để dùng đúng bộ lọc cảnh của Godot.

## Kiểm tra

- `python Tools/verify_release.py --folder repeat storage navigation systems route resume controls review graphics cinema soundcheck perf grounds` kiểm tra một bản sao của EXE. Mỗi ca dùng một tiến trình riêng. Chạy `resume` ngay sau `route`. Tránh chạy hai bộ kiểm tra cùng lúc vì chúng dùng chung ô lưu thử.
- `python Tools/verify_release.py --folder repeat-gl review:gl_compatibility` chạy riêng nhóm kiểm tra giao diện ở chế độ OpenGL.
- `python Tools/check_files.py` cần các thư viện trong `Tools/requirements.txt`. Lệnh đối chiếu EXE với mã băm bản phát hành trong `QA/release/verification.json`, kiểm tra dữ liệu hình học, nguồn tài nguyên và giải mã các âm thanh. Dùng lệnh này cho đúng bản được ghi trong hồ sơ kiểm thử.
- `python Tools/preview.py` quay lại các cảnh mẫu bằng chế độ MovieWriter của Godot. Lệnh cần FFmpeg và FFprobe, ghi đè bản MP4 xem thử. Đây là các cảnh dàn dựng bằng mã, có chuyển cảnh giữa các địa điểm. Phép thử `route` được dùng riêng để xác minh đường đi liên tục.
- Nhật ký và ảnh của lần phát hành được dẫn trong [QA/report.md](QA/report.md). Các chế độ kiểm thử dùng `user://qa-night.cfg` và tệp thử riêng cho phục hồi. Chúng không ghi vào `night.cfg` của người chơi.

## Đóng gói phiên bản 1.0.0

Chạy trong `Photorealistic` bằng Python 3.12. Các bước này kiểm tra và đóng gói lại đúng bản đã phát hành. Bản tự build có thể có SHA-256 khác do metadata xuất tệp và phiên bản công cụ. Nên dùng một bản clone riêng khi cần đối chiếu.

1. Đặt [DiemDanh.exe](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.1.0/DiemDanh.exe) vào `Build`, đặt [video](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.0/DiemDanh-v1.0.0-Gameplay.mp4) vào `Preview` với tên `Gameplay.mp4`. Tạo hai thư mục này nếu chưa có.
2. Chạy `python Tools/package_release.py`. Script đối chiếu EXE và video với báo cáo, kiểm tra kết quả của 11 nhóm, nén tệp rồi đọc lại từng mục trong ZIP để so SHA-256.
3. `Dist` chứa EXE, ZIP, MP4 và `SHA256SUMS.txt`. Gói ZIP có [hướng dẫn tiếng Việt](Release/CHOI-NGAY.txt), ghi công và giấy phép bên thứ ba. Không đưa thư mục Dist vào Git.

Với phiên bản mới, cập nhật số phiên bản trong `Game/project.godot`, `Game/export_presets.cfg`, ghi công và hướng dẫn. Sau khi build, chạy bộ thử đầy đủ với `--folder release`, kiểm tra trực tiếp kết quả, quay lại clip và cập nhật hồ sơ trước khi đóng gói. Trình đóng gói không đăng tải bất kỳ tệp nào.
