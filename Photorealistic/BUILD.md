# Mở dự án và dựng lại game

Chạy các lệnh PowerShell dưới đây từ thư mục `Photorealistic`. Để chơi ngay, tải [DiemDanh.exe](https://github.com/dangminhtai/diem-danh-hcm-ute/releases/download/v1.0.2-d1-104/DiemDanh.exe). Tài nguyên và âm thanh đã nằm trong tệp EXE.

[Quy trình Windows](../.github/workflows/release.yml) xuất EXE x64, kiểm tra phiên bản rồi chạy tuyến D1-104 trong bản đóng gói. **Run workflow** chỉ tạo gói thử. Khi đẩy thay đổi tệp `Photorealistic/Release/v*.md` lên `main`, quy trình sẽ phát hành sau khi vượt qua kiểm tra. Dùng tên thẻ mới để giữ các bản trước.

## Mã nguồn Godot

Mở [Game/project.godot](Game/project.godot) bằng Godot 4.8 stable và nhấn F5. [Main.tscn](Game/Main.tscn) khởi tạo nhân vật, hai khu vực, giao diện và âm thanh lúc chạy. Vì vậy khung nhìn 3D trong trình chỉnh sửa ban đầu có ít đối tượng. Có thể mở trực tiếp các GLB trong [Game/Models](Game/Models) để xem phần hình học tĩnh.

| Thành phần | Vị trí |
| --- | --- |
| Luồng chơi và điều khiển | [main.gd](Game/Scripts/main.gd), [walker.gd](Game/Scripts/walker.gd) |
| Dữ liệu cốt truyện, sổ tay và lưu tiến độ | [case.gd](Game/Scripts/case.gd), [story_memory.gd](Game/Scripts/story_memory.gd), [interface.gd](Game/Scripts/interface.gd), [profile.gd](Game/Scripts/profile.gd) |
| AI, tìm đường và chỉ dẫn | [presence.gd](Game/Scripts/presence.gd), [routes.gd](Game/Scripts/routes.gd), [guide.gd](Game/Scripts/guide.gd) |
| Vật liệu, ánh sáng, mưa và cabin | [world.gd](Game/Scripts/world.gd), [finishes.gd](Game/Scripts/finishes.gd), [atmosphere.gd](Game/Scripts/atmosphere.gd), [director.gd](Game/Scripts/director.gd), [shaders](Game/Shaders) |
| Âm thanh | [soundscape.gd](Game/Scripts/soundscape.gd), [Game/Audio](Game/Audio) |
| Chế độ kiểm tra chạy tự động | [check.gd](Game/Scripts/check.gd), [ca kiểm tra](../docs/qa-dem-a5.md) |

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
& $env:DIEMDANH_OUT --headless --audio-driver Dummy -- --qa=tai
Remove-Item Env:\DIEMDANH_OUT
```

Trình chạy dùng [cấu hình Windows](Game/export_presets.cfg) với PCK nhúng trong EXE. Khi dùng template portable, đường dẫn cục bộ chỉ được chèn lúc xuất rồi khôi phục. [Tài liệu xuất bản cho Windows](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html) trình bày các tùy chọn của Godot.

Mã SHA-256 của hai gói đã dùng cho lần dựng trên máy này nằm dưới đây.

| Gói | SHA-256 |
| --- | --- |
| Godot_v4.8-stable_win64.exe.zip | `a7e86c1dcbf8a1846f5f26c3d35a2bdd222459b5fc74c52f13f4422941e38001` |
| Godot_v4.8-stable_export_templates.tpz | `b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78` |

## Kiểm tra tuyến D1-104

Các lệnh bên dưới dùng hồ sơ `user://qa-tai-d104.cfg` riêng. Chạy lần lượt sau khi nhập tài nguyên. Trên máy có màn hình, thay `--headless` bằng `--windowed` và dùng `--qa=tai-frames --out=...` với một thư mục ảnh đã tồn tại để kiểm tra hình ảnh.

```powershell
& $env:GODOT4 --path Game --headless --fixed-fps 60 --audio-driver Dummy -- --qa=tai
& $env:GODOT4 --path Game --headless --audio-driver Dummy -- --qa=tai-sound
& $env:GODOT4 --path Game --headless --fixed-fps 60 --audio-driver Dummy -- --qa=tai-layout
```

Đợi từng lệnh báo `D104 PASS`, `D104 SOUND PASS` và `D104 LAYOUT PASS`. Để kiểm tra bản đóng gói, thay `& $env:GODOT4 --path Game` bằng `& .\Build\DiemDanh.exe`. Thử âm thanh theo thời gian thực để luồng trộn tiếng có thời gian ghi vào bộ đệm.

## Dựng lại mặt kính

[Mã nguồn Blender](../Source/tai/clock_glass.py) dùng [kit.py](../Source/kit.py) trong kho. Lệnh sau tạo lại `Game/Models/ClockGlass.glb` và ảnh trong sổ tay. Bộ phận này dùng hệ trục cục bộ của `WallClock`. Tệp `AfterHours.glb` chỉ được đọc để dựng ảnh, hai kim chính và kim giây riêng vẫn dùng mô hình gốc.

```powershell
blender -b --python-exit-code 1 -P ../Source/tai/clock_glass.py -- Game/UI/clock_detail.jpg
python Tools/run.py import
```

Các công cụ dựng cảnh và âm thanh của tuyến này nằm ở [Source/tai](../Source/tai). Quy trình cũ cho bản Ca trực đêm được lưu trong [hướng dẫn của v1.1.1](https://github.com/dangminhtai/diem-danh-hcm-ute/blob/v1.1.1/Photorealistic/BUILD.md).


## Cuộc gọi thứ mười lăm

Sau khi build Windows, chạy từ thư mục Photorealistic trong PowerShell.

```powershell
.\Build\DiemDanh.exe -- --cuoc-goi-15
```

Lần đầu mở ở cổng F. Tiến độ riêng nằm trong `user://tai-d104-cuoc-goi-15.cfg`. Chơi bình thường từ đầu hoặc dùng Chọn mốc vẫn hoạt động.

Các bài kiểm tra tự động sau dùng bản lưu QA riêng. Chạy lần lượt và kiểm tra dòng `CALL PASS` của từng bài.

```powershell
.\Build\DiemDanh.exe --headless --audio-driver Dummy --fixed-fps 60 --quit-after 26000 -- --qa=tai-call
.\Build\DiemDanh.exe --headless --audio-driver Dummy --fixed-fps 60 --quit-after 26000 -- --qa=tai-call-branches
```

## Người mượn phòng

Dùng `-- --qa=tai-call-loan` với chế độ headless, âm thanh Dummy và 60 khung hình cố định. Bài thử đi bộ từ phòng 104, dùng mắt thần, phối hợp đẩy bàn, tra sổ, qua người viết, soi chữ ký, đọc tin, tới F1, tải lại và tìm xe. Dùng `-- --qa=tai-call-loan-frames --out=<thư mục có sẵn>` trên GPU để lấy hình từng cảnh. Lệnh chơi riêng là `DiemDanh.exe -- --nguoi-muon-phong`.
