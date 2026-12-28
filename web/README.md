# HCM-UTE 360°

Import dangminhtai/diem-danh-hcm-ute vào Vercel. Chọn nhánh main, Root Directory web, Vite, npm run build, Output Directory dist. Không cần biến môi trường.

Chạy cục bộ bằng npm ci rồi npm run dev trong web. Chọn một trong 10 điểm nhìn, kéo để xoay và cuộn hoặc chụm hai ngón để zoom. Nút Bình thường và Kinh dị đổi ánh sáng tại chỗ.

Mô hình minh họa từ HCM_UTE.blend gốc. Từ thư mục gốc chạy blender -b HCM_UTE.blend --python-exit-code 1 -P Source/export_web.py để tạo lại 6 phần dữ liệu GLB nén. Cần trình duyệt hỗ trợ WebGL 2 và DecompressionStream.


## Tối ưu bản web
Sau khi xuất từ Blender, ghép sáu phần Base64, giải nén gzip thành GLB.
Chạy npx @gltf-transform/cli optimize input.glb output.glb --compress meshopt --texture-size 1024.
Nén gzip output.glb rồi mã hóa Base64 thành public/campus-v2.txt. Giữ GPU instancing khi nạp bằng GLTFLoader với MeshoptDecoder.
