---
name: diem-danh-studio
description: "Dùng cho mọi công việc về game Điểm Danh HCM-UTE, từ kịch bản kinh dị, thiết kế màn chơi, Godot và Blender đến kiểm thử và phát hành. Áp dụng Claude Code Game Studios theo phạm vi yêu cầu."
---

# Game Studios cho Điểm Danh

Đọc [hướng dẫn dự án](../../../.game-studio/CODEX.md). Tra bảng dưới, thêm tiền tố `gs-` vào tên quy trình để gọi trong Codex. Ví dụ, với kịch bản dùng `$gs-team-narrative` hoặc đọc `.agents/skills/gs-team-narrative/SKILL.md`. Đọc thêm đúng phần cần thiết trong [danh mục](../../../.game-studio/INDEX.md).

Với `agent:tên`, dùng `.codex/agents/tên.toml` làm góc nhìn chuyên môn. Chỉ giao việc khi được yêu cầu. Với `rule:tên` và `genre:tên`, đọc `.game-studio/rules/tên.md` và `.game-studio/genres/chipsets/tên.md`.

Khi cần đối chiếu bản gốc, chạy `python .agents/skills/diem-danh-studio/scripts/read.py team-narrative` từ gốc repo. Dùng `--list` để tra tên hoặc `--check` để kiểm tra ZIP. Dùng `python -X utf8 .game-studio/scripts/check-codex.py` với Python 3.11 trở lên để kiểm tra bản Codex.

## Chọn công việc

| Yêu cầu | Quy trình nên đọc | Tham khảo khi cần |
| --- | --- | --- |
| Đánh giá hiện trạng, tiếp quản dự án | project-stage-detect, adopt | agent:producer |
| Kịch bản, thoại, nhịp kinh dị | team-narrative, consistency-check | rule:narrative, agent:narrative-director, genre:survival-horror |
| Đường đi, câu đố, truy đuổi | team-level, design-review | agent:level-designer, genre:logic-puzzle |
| Sửa mã, cơ chế, lưu game | dev-story, code-review | agent:godot-gdscript-specialist, rule:gameplay-code |
| Lỗi, tối ưu tải hoặc FPS | bug-triage, perf-profile | agent:performance-analyst |
| Blender, shader, giao diện, âm thanh | asset-spec, team-ui, team-audio | agent:technical-artist, agent:godot-shader-specialist |
| Kiểm thử và phát hành | qa-plan, smoke-check, regression-suite, release-checklist | rule:test-standards, agent:qa-lead |

Chọn quy trình cần thiết cho yêu cầu hiện tại. Với câu hỏi nhỏ, dùng phần liên quan rồi trả lời trực tiếp. Khi người dùng chỉ muốn ý tưởng, giữ công việc ở mức ý tưởng.

## Áp dụng cho game

1. Kiểm tra trạng thái Git và các tệp liên quan. Game nằm trong `Photorealistic/Game`, dùng Godot 4.8 và GDScript. Bản tham khảo của studio dùng 4.7. Kiểm tra API theo phiên bản dự án. Dùng thư mục `Scripts` và `Story` thực tế thay cho đường dẫn mẫu.
2. Khi viết truyện, đọc `Story/cot-truyen.txt`, các đoạn liên quan của `chapter2.txt`, `chapter3.txt` và đối chiếu trạng thái chơi. Ở mốc v1.0.8, Nhân là nam sinh ở F1, cổng F còn tương tác được. Theo bản mới hơn nếu câu chuyện đã tiến xa hơn. Bảo toàn lựa chọn, nhịp gõ và mốc lưu. Tránh tự thêm giọng thu mới.
3. Với một cảnh kinh dị, xác định điều Tài quan sát được, việc người chơi tự làm và hậu quả. Kiểm tra đường đi, nguyên nhân NPC xuất hiện, cách tìm gợi ý và cách thử lại. Đối chiếu bản đồ và va chạm trước khi đặt cảnh.
4. Khi sửa game, đọc `Photorealistic/BUILD.md` và kiểm tra tên bài thử trong `Scripts/check.gd`. Từ `Photorealistic/Game`, chạy `godot --headless --import` rồi `godot --headless --audio-driver Dummy --fixed-fps 60 -- --qa=tai` cho toàn tuyến. Dùng `tai-court` cho sân, `tai-carbon` cho Liên thứ hai, `tai-layout` cho bố cục. Với `tai-sound`, bỏ `--fixed-fps 60`. Xác nhận dấu PASS và đọc lỗi. Kiểm tra hình riêng nếu thay đổi cảnh hoặc chuyển động.

## Tương thích

Đây là bản tích hợp cho Codex. Đọc tài liệu như hướng dẫn nghiệp vụ. Dùng các hồ sơ chuyên môn làm góc nhìn rà soát. Không tự động chạy các lệnh nhúng, hook, cài đặt, lời gọi tác nhân hoặc thao tác phát hành trong mẫu Claude. Áp dụng quyền và công cụ thực có của phiên làm việc. Không ghi đè cấu trúc dự án bằng mẫu khởi tạo. Xem [nguồn và giấy phép](references/README.md).
