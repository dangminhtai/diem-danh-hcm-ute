# HCM-UTE 360°

Chọn **So sánh** rồi kéo vạch giữa màn hình để đối chiếu ban ngày và đêm mưa lúc 02:17. Chọn **Bình thường** hoặc **Kinh dị** để xem riêng mà vẫn giữ góc nhìn. Thử Cổng A và Thư viện. Kéo để xoay, cuộn hoặc chụm hai ngón để thu phóng.

Cả hai chế độ dùng chung mô hình ngoại cảnh, cây và biển hiệu của Điểm Danh. Three.js tái hiện ánh sáng, mưa và bóng người trên web. Bản xem 360° không chạy AI hay nhiệm vụ của Godot.

## Chạy và triển khai

Trong thư mục web, chạy `npm ci` rồi `npm run dev`. Dùng trình duyệt hỗ trợ WebGL 2 và DecompressionStream. Trên Vercel chọn nhánh main, Root Directory `web`, Vite, Build Command `npm run build`, Output Directory `dist`.

## Đồng bộ khi game thay đổi

Tại thư mục gốc chạy `python Source/sync_game_web.py` với Python 3.12, Node.js, npx và ImageMagick. Script đọc Photorealistic/Game, nén mô hình bằng Meshopt, xuất texture WebP, dữ liệu cảnh và favicon. Danh sách SHA-256 của đầu vào nằm trong game-inputs.json. Commit các tệp đã tạo cùng mã nguồn để Vercel dùng trực tiếp.
