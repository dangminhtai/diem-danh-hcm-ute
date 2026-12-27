# Căn cứ tạo hình và đối chiếu

Mở ảnh trong thư mục Views cạnh liên kết tương ứng. Cảnh dùng nhiều thời điểm tham chiếu, có chủ đích giản lược cho game.

| Mã | Nguồn đối chiếu | Dấu hiệu đã dùng | Giới hạn |
|---|---|---|---|
| M01 | [Sơ đồ tiếng Anh của trường](https://en.hcmute.edu.vn/Resources/Images/SubDomain/HomePage/Introduction/Ngay%2002-02-2016/Facts%20and%20Figures%203.jpg) và [hướng dẫn khóa 2020](https://fce.hcmute.edu.vn/Resources/Docs/SubDomain/fce/%C4%90%C3%A0o%20t%E1%BA%A1o/HuongDanKhoa2020.pdf) | Mã A–G, KB, KC, KD và vị trí tương đối | Sơ đồ cũ, nhiều chức năng có thể đã đổi |
| M02 | [Bản đồ hiện trạng của khoa Cơ khí Chế tạo máy](https://fme.hcmute.edu.vn/Resources/Images/SubDomain/fme/YYY/Th%C3%B4ng%20tin/B%E1%BA%A3n%20%C4%91%E1%BB%93%20hi%E1%BB%87n%20tr%E1%BA%A1ng.jpg) | Cụm nhà, sân tròn, đường, cổng, nhà xưởng | Đã nắn trục, thay đổi nhịp và khoảng cách |
| M03 | [Công báo TP.HCM về cơ sở 1](https://congbao.hochiminhcity.gov.vn/tin-tuc-tong-hop/%C4%91o-an-quy-hoach-chi-tiet-ty-le-1-500-truong-%C4%91ai-hoc-su-pham-ky-thuat-thanh-pho-ho-chi-minh-co-so-1-tai-phuong-linh-chieu-quan-thu-%C4%91uc) | Diện tích quy hoạch tham khảo cho tỷ lệ ban đầu | Đường bao mô hình chưa khớp địa chính |
| P01 | [Cổng chính, Thanh Niên 14/01/2026](https://images2.thanhnien.vn/528068263637045248/2026/1/14/img9144-1768375170672172888142.jpg) | [01](Views/01_CongChinh.png) • Trụ gạch, hai hàng chữ, vị trí biểu trưng và cờ | Tự vẽ lại biểu trưng đơn giản, ước lượng chiều sâu |
| P02 | [Tháp và sảnh chính, cổng thông tin HCM-UTE](https://hcmute.edu.vn/Resources/Images/SubDomain/HomePage/tin%20tuc/Nam%202025/Vinh%20danh/Vinh%20danh%205.jpg) | [02](Views/02_TrungTam.png) • Lam đứng, dải kính xanh, bậc cấp, hàng cau | Giản hóa nhịp cửa, cập nhật chữ trên mái theo tên trường |
| P03 | [Ảnh trên cao VR360](https://vr360.com.vn/uploads/product/ao91986t-1515-dai-hoc-su-pham-ky-thuat-tp-ho-chi-minh.webp) và [ảnh sân trước trên Thanh Niên](https://images2.thanhnien.vn/528068263637045248/2024/5/20/dji0020-17162164717411201814899.png) | [03](Views/03_ToanCanh.png), [04](Views/04_QuangTruong.png) • Quan hệ tòa nhà, sân, mái và thảm cỏ | Tự thiết kế cây, xe và chi tiết đèn |
| P04 | [Ảnh khu F trong bài giới thiệu của trường](https://hcmute.edu.vn/ArticleId/4fe3f5be-64fc-41bd-a702-609dc5cfa476/sinh-vien-truong-dai-hoc-su-pham-ky-thuat-tphcm-voi-cuoc-thi-kambria-online-ko-hackathon-ii) | [05](Views/05_KhuF.png) • Mái cong, sảnh Việt Đức và khối cao tầng viền hồng | Chiều sâu, các mặt còn lại và chức năng từng tầng chưa xác minh |
| P05 | [Ảnh hành lang trên Edu2Review](https://edu2review.com/reviews/7-mac-dac-trung-cua-dai-hoc-su-pham-ky-thuat-tphcm-2643.html) | [09](Views/09_ThuVien.png) • Hành lang đối diện và vườn giữa | Gợi hình, không đủ để xác nhận mọi mặt đứng A11–A12 |
| P06 | [Ảnh mặt đứng khoa Cơ khí trong bài về lịch sử trường](https://vn.linkedin.com/pulse/l%E1%BB%8Bch-s%E1%BB%AD-spkt-th%E1%BB%A7-%C4%91%E1%BB%A9c-%C4%91%E1%BA%BFn-n%C4%83m-1974-l%E1%BB%8Bch-d%E1%BA%A1y-ngh%E1%BB%81-c%E1%BB%A7a-x%E1%BB%A9-nguyen-fi7ic) | [06](Views/06_KhuE.png) • Gạch đỏ, mái kính và biển xanh | Gợi hình, chưa xác nhận hiện trạng từng dãy |
| Thiết kế cho game | [07](Views/07_GiangDuong.png), [08](Views/08_PhoSinhVien.png) | Phòng học mẫu, mặt tiền và vật dụng quán | Không gán cho phòng hoặc quán cụ thể ngoài đời |

## Công cụ

Mã tạo cảnh gọi trực tiếp [kit.py](https://github.com/TiElixir/blender-anything/blob/main/skills/blender-anything/scripts/blender/kit.py) của [TiElixir/blender-anything](https://github.com/TiElixir/blender-anything) để khởi tạo cảnh, tạo vật liệu, lưới, bộ sưu tập, ánh sáng, gắn bằng chứng và đóng gói .blend. Mã tham chiếu của tệp gốc trên GitHub là 3c8fe2f770d93871536ca2d76d29b9a6e7900d51. Các mô hình và texture được tạo bằng mã trong Source/build.py. Bản này đã chạy với Blender 4.3.2. Không sử dụng bước giải camera từ video, quét LiDAR hoặc khớp ánh sáng với video.
