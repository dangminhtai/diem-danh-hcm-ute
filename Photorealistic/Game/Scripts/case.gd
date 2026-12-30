extends RefCounted

const KEYS = ["bag","exit","","class","register","pen","switch","clock","broken","guard","blocked","lift","stop","hammer","window",""]
const TASKS = [
	"Lấy đèn pin và áo mưa", "Ra khỏi phòng", "Đi bộ đến A5",
	"Tìm phòng A5-401 trên tầng 4", "Xem sổ điểm danh", "Nhặt cây bút trong ngăn bàn",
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
	"pen":"Nhặt bút bi","switch":"Mở tủ điện","diagram":"Đọc sơ đồ dây","clock":"Xem đồng hồ",
	"broken":"Nhặt điện thoại","heel":"Nhìn kỹ mảnh vỡ","guard":"Gọi bác bảo vệ","blocked":"Kéo cửa cuốn",
	"lift":"Gọi thang máy","repeat":"Thử xuống tầng 1","stop":"Ngồi nghỉ",
	"hammer":"Lấy búa","window":"Đập kính",
	"locked_402":"Thử cửa A5-402","locked_tech":"Thử cửa phòng kỹ thuật"
}
const ITEMS = {
	"torch":["Đèn pin","F   Bật, tắt     R   Chớp","ĐỒ MANG THEO",
		"Phải đợi chừng 15 giây mới chớp được lần nữa. Đừng bấm hụt."],
	"coat":["Áo mưa","Móc áo cạnh cửa","ĐỒ MANG THEO",
		"Hồi mua chê màu vàng chói quá. Cổ bảo vậy mới dễ kiếm mình trong đám đông."],
	"pen":["Bút bi dính máu","Ngăn bàn giữa lớp","A5-401",
		"Máu còn ướt cả trong rãnh cầm. Trên mặt bàn đã có sẵn lời cầu cứu."],
	"broken":["Điện thoại vỡ","Giữa tầng 1 và 2","THANG BỘ",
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
const FEMALE = ["reminder", "footsteps", "far", "near", "plea", "seat", "guard_answer", "hold_door", "inside", "reply"]
const LINES = {
	"wake": "Ủa… lại cúp điện nữa hả?",
	"alarm": "Mười giờ rồi hả trời?",
	"missed": "Ủa… Mười bốn cuộc gọi nhỡ? Trời ơi… sao mình ngủ say dữ vậy?",
	"sorry": "Anh dậy rồi nè… Đừng giận anh nha.",
	"exam": "Thôi chết, tối nay kiểm tra giữa kỳ mà!",
	"exit": "Mười một giờ mới tan. Còn kịp.",
	"library": "Điện thoại đâu rồi ta? Chết, để trên bàn rồi.",
	"reminder": "Dậy đi học kìa. Em giữ chỗ cho anh rồi đó.",
	"footsteps": "Anh đi chậm thôi… em theo không kịp.",
	"who": "Ai đó? Ai đi theo tôi vậy?",
	"still": "Còn người kìa… may quá.",
	"teacher": "Còn ai chưa nộp bài không?",
	"class": "Cô Trang ơi! Ủa, đâu hết rồi?",
	"count": "Bốn chục đứa đi học… sao có ba mươi chín bài?",
	"far": "Dạ.",
	"near": "Em chưa nộp bài.",
	"ink": "Cái này… máu hả?",
	"plea": "Nếu là anh… cứu em.",
	"answer": "Ai… ai vừa nói vậy?",
	"seat": "Anh cũng tới tìm bạn ấy hả?",
	"room": "Có ai trong đó không?",
	"locked": "Khóa ngoài rồi.",
	"power": "Sáng được có mấy bóng…",
	"clock": "Hai giờ mười bốn? Mới mười giờ mà. Chắc đồng hồ hư rồi.",
	"ask": "Xuống hỏi bác bảo vệ thử coi.",
	"broken": "Hai giờ mười lăm… Sao cái này cũng…",
	"guard": "Bác ơi! Bác ơi, có ai không?",
	"guard_answer": "Em cũng gọi rồi. Bác không nghe đâu.",
	"blocked": "Ủa, hồi nãy còn mở mà!",
	"hold_door": "Anh ơi, giữ cửa cho em với!",
	"inside": "Em vô được rồi.",
	"lift": "Tầng bốn? Bấm xuống mà?",
	"again": "Vẫn tầng bốn…",
	"rest": "Giờ mà có em ở đây… chắc em chửi anh dữ lắm ha?",
	"reply": "Bạn ấy gọi anh hoài… sao anh không nghe máy?",
	"run": "Buông ra! Tránh ra!",
	"window": "Trời ơi… cao quá."
}
