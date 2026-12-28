> **v1.2.0 công khai** dùng hiệu ứng nhiễu không lời do Tools/radio_noise.py tạo và phụ đề. Các đánh giá giọng nói và mức âm dưới đây chỉ áp dụng cho bản thử nội bộ trước đó.

# Thu âm và nghe thử · Phòng đã có người

Sáu câu thoại có tiếng. Các đoạn sổ mượn, chữ trên phiếu, ghi chú bằng bút dạ, tự nhủ, hướng dẫn, nội dung ẩn và mô tả vật chứng đều đọc bằng mắt. Bản ghi trên bàn phát tiếng ghế kèm nội dung bằng chữ. Chưa lồng tiếng các tập 2–5. Không mở mic. Câu sau chỉ hiện từ lúc bắt đầu phát clip cửa sổ.

## Lựa chọn diễn xuất

Một giọng nữ trưởng thành hư cấu tạo riêng trong Sound và lưu riêng trong không gian làm việc để dùng lại. Không mô phỏng người thật. Thử cùng lời ở ba sắc thái. Chỉ dùng lượt nén sợ để cắt hai nửa, không ghép người khác ở nửa sau. Lời đề nghị cho sáng và cuộc gọi thuộc cùng vai trong kịch bản. Không coi giọng loa mới là mẫu giọng thật của người chơi. Các tệp gốc nằm riêng trong Audio của gói hồ sơ. Không cần dịch vụ mạng lúc chạy. Không đưa khóa, mã định danh riêng hoặc thông tin đăng nhập vào dự án.

| Bản nghe trước | Thời lượng | Nhận xét khi nghe tệp |
|---|---|---|
| cuts/thuong.wav | 6,65 giây | Nghe gần, rõ như gọi người quen. Ít chuyển sắc ở lời hỏi |
| cuts/nen_so.wav | 6,69 giây | Ngập ngừng vừa đủ, giữ phụ âm ở câu hỏi. Chọn cho bản thử |
| cuts/thi_tham.wav | 6,59 giây | Mỏng, hơi lọt nhiều. Khó nghe rõ khi trộn tiếng mưa |
| loa_nho.wav | 8,52 giây | Mô phỏng mono giới hạn dải tần 260–5500 Hz, không giả lập đáp tuyến một máy cụ thể |
| DinhHuong.mp4 | 16,7 giây | Bốn lượt quay trong engine, lấy trực tiếp từ bộ trộn stereo |

Takes.wav và Test2.wav giữ cả lượt đọc kiểm tra. Câu chuẩn khi thu lại là “Nguyễn An Linh. Hai giờ mười tám phút. Phòng một không một.” Nghe rõ phần giờ, phụ âm của tên và chữ “không” trong mẫu thì thầm còn nhẹ, cần kiểm tra thủ công lại. Các câu thử tên, số phòng 101 và giờ không dùng làm manh mối bằng âm trong tập. Giọng thử nghe thiên Bắc, chưa đạt yêu cầu nữ sinh trưởng thành miền Nam. Giữ cùng diễn viên nếu thu lại. Đọc như vừa nhận ra có người kế bên, không đọc dẫn truyện. Không kéo dài tiếng “em”. Cần nghe xác nhận với tai nghe thật và loa điện thoại, nhất là khi chạy trên Redmi Note 14 5G. Đã nghe tệp và bản giới hạn dải tần bằng công cụ, chưa thử thiết bị vật lý.

## Đồng bộ trong Godot

- Mọi tệp thoại phát trong game đều OGG Vorbis một kênh 48 kHz. THOAI.csv ghi mốc cắt trên WAV gốc. Radio được lọc và nén riêng. Bản câu hỏi giữ khô. Không ghép trước cả hai thành một tệp thoại.
- Lúc ra sân hạ tiếng mưa, nghỉ 2,5 giây, phát bộ đàm. Đợi hết đúng độ dài clip rồi 0,8 giây. Ghế lấy cùng mẫu caster và d.last_scrape với thao tác vừa thực hiện, không thu âm thời gian thực. Đợi 2,62 / 0,84 giây đến hết phần cọ rõ. Đuôi nhỏ của mẫu còn ngân khi bắt đầu câu hỏi. Trên log physics 60 Hz, lệch một bước là bình thường.
- Session.voice đặt tiếng có vị trí qua Soundscape.located, nguồn cuối nằm tại ô cửa sáng. Lọc bớt âm cao và giảm dần tối đa 3,5 dB khi quay lưng. Cửa bên trái cho mức RMS L/R −38,5/−50,5 dBFS, bên phải đảo lại. Nhìn thẳng −41,2/−41,2 và quay lưng −44,7/−44,7 trong đoạn thử. Đây là mức kênh số của 2,5 giây lấy mẫu mỗi hướng, chưa đo tai nghe hoặc độ lớn âm ngoài đời. Tọa độ cố định, phụ đề cập nhật theo trục người nghe. Dùng Esc → Thoại để chỉnh riêng.
- Khi mở giao diện, các nguồn ngoài mưa tạm ngưng. Thử lại sẽ dừng các nguồn cũ. Lưu theo đoạn đã nghe xong. Thoát giữa câu thì câu dang dở bắt đầu lại, không phát lại câu hoàn tất. Sổ tay → Lời đã nghe lưu chữ cho các manh mối trước khi ra sân. Trong lúc chơi lại tập có thể nghe lại từ đầu.
- ID cửa sổ dùng chung một clip trên cả hai nhánh. Một bóng ở cửa sổ thay đổi tùy quyết định. Không thay đổi kết cục của Linh.

## Kiểm tra quyền trước khi phát hành công khai

Các câu tiếng Việt là lời viết cho dự án. Các clip do công cụ Sound tổng hợp từ chỉ dẫn và lời thoại, không lấy âm từ cuộc trò chuyện Voice, người nổi tiếng hoặc tour của trường. Mẫu ghế, bước chân và nền có sẵn trong bản nguồn của dự án. Không thêm nhạc. Sổ tay, ảnh đối chiếu và video tĩnh từ tour chỉ trong hồ sơ dựng nội bộ.

Đã xem [OpenAI Services Agreement, mục 4](https://openai.com/policies/services-agreement/) về quyền với đầu vào, đầu ra và trách nhiệm của khách hàng, cùng [Service Terms, mục 8](https://openai.com/policies/service-terms/) về giới hạn đầu ra trò chuyện Voice. Chưa có tài liệu xác nhận riêng cho việc phân phối công khai giọng Sound đã lưu trong không gian này. Chưa rà lại toàn bộ giấy phép tài sản của game gốc. Giữ trạng thái bản thử nội bộ. Trước phát hành cần kiểm tra điều khoản áp dụng cho tài khoản và từng tài sản, hoặc thay sáu clip bằng bản thu có thỏa thuận phân phối. Không yêu cầu nhận diện hay mạo danh người thật.
