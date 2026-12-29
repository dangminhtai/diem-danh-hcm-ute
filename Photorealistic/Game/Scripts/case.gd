extends RefCounted

const KEYS = ["bag","exit","","class","register","pen","switch","clock","broken","guard","blocked","lift","stop","hammer","window",""]
const TASKS = [
	"Lấy đèn pin và áo mưa", "Ra khỏi phòng", "Đi bộ đến A5",
	"Tìm phòng A5-401 trên tầng 4", "Xem sổ điểm danh", "Xem thử ngăn bàn có vết máu",
	"Tìm tủ điện trên hành lang", "Xem đồng hồ trong lớp", "Xuống tìm bác bảo vệ",
	"Đến quầy trực", "Thử cửa ra sân", "Tìm lối khác ở sảnh A1",
	"Tìm chỗ ngồi nghỉ", "Lấy búa thoát hiểm", "Chạy đến cửa sổ", "Cửa sổ tầng 4"
]
const HINTS = [
	"Đèn pin trên bàn học. Áo mưa treo cạnh cửa.",
	"Cửa ra vào ở cạnh móc áo mưa.",
	"Qua sân B, men theo thư viện rồi đi qua nhà vòm. Lối vào A5 ở phía sân bóng.",
	"Lên cầu thang bên A5. Tới tầng 4 thì rẽ trái, tìm biển 401.",
	"Trên bàn cô Trang có một cuốn sổ cạnh xấp bài thi.",
	"Nhìn dưới máng đèn bị gãy giữa lớp.",
	"Ra cửa gần bục giảng rồi rẽ về phía thang máy.",
	"Quay lại bục giảng rồi nhìn lên phía trên bảng.",
	"Xuống thang bộ. Có gì đó lập lòe ở chiếu nghỉ giữa tầng 2 và tầng 1.",
	"Quầy trực nằm sát thang máy, bên kia dãy bàn gỗ.",
	"Thử cửa cuốn phía sân bóng, chỗ mình vào lúc nãy.",
	"Ở sảnh A1 còn thang máy cạnh quầy trực.",
	"Có ghế đá cạnh lan can phía A5.",
	"Giữ Shift để chạy tới hộp đỏ. Nếu nó đến gần, quay lại chớp đèn bằng R.",
	"Theo dấu chân tới lối rẽ ngay trước cầu thang.",
	"Mưa tạt cả vào trong. Dưới sân, mình chẳng nhìn thấy gì."
]
const ACTION = {
	"alarm":"Tắt báo thức","phone":"Xem điện thoại","schedule":"Xem lịch học",
	"bag":"Lấy đèn pin","coat":"Lấy áo mưa","exit":"Mở cửa","register":"Mở sổ điểm danh",
	"pen":"Xem ngăn bàn","switch":"Mở tủ điện","diagram":"Đọc sơ đồ dây","clock":"Xem đồng hồ",
	"broken":"Nhặt điện thoại","guard":"Gọi bác bảo vệ","blocked":"Kéo cửa cuốn",
	"lift":"Gọi thang máy","repeat":"Thử xuống tầng 1","stop":"Ngồi nghỉ",
	"hammer":"Lấy búa","window":"Đập kính",
	"locked_402":"Thử cửa A5-402","locked_tech":"Thử cửa phòng kỹ thuật"
}
const ITEMS = {
	"torch":["Đèn pin","F   Bật, tắt     R   Chớp","ĐỒ MANG THEO",
		"Phải đợi chừng 15 giây mới chớp được lần nữa. Đừng bấm hụt."],
	"coat":["Áo mưa","Móc áo cạnh cửa","ĐỒ MANG THEO",
		"Hồi mua chê màu vàng chói quá. Cổ bảo vậy mới dễ kiếm mình trong đám đông."],
	"pen":["Bút bi","Dưới mặt bàn","A5-401",
		"Ngòi bút còn dính máu. Viết tới chữ cuối, nét bút trượt hẳn sang một bên."],
	"broken":["Điện thoại vỡ","Chiếu nghỉ tầng 2","THANG BỘ",
		"Cái ốp này nhìn quen quá. Màn hình chỉ còn sáng một góc. 02:15."],
	"hammer":["Búa thoát hiểm","Hộp đỏ ngoài lớp","TẦNG 4",
		"Tay ướt quá, suýt tuột mất. Phải nắm sát đầu cán."]
}
const MESSAGES = [
	"Dậy đi học kìa",
	"Ngủ gì lắm thế",
	"Tối thức khuya code cho lắm vào",
	"Toàn mấy dự án tào lao không kiếm được tiền",
	"Lo học để mà lấy bằng tốt nghiệp"
]
const CLOCK = "Hai giờ mười bốn? Chắc đồng hồ hư rồi."
const PLEA = "nếu là anh… cứu e…"
const LINES = {
	"library":"Ấy chết, mình quên điện thoại rồi… Thôi kệ, đi học vẫn quan trọng hơn.",
	"rest":"Bữa nay mà rớt môn chắc bị chửi tới sáng…",
	"class":"Cô Trang ơi… Có ai trong lớp không?",
	"broken":"Cái này cũng hai giờ sáng…",
	"guard":"Bác ơi… Bác có ở đây không?",
	"lift":"Tầng bốn? Mình bấm xuống mà…"
}
