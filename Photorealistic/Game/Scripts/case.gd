extends RefCounted

const KEYS = ["bag","exit","","class","register","pen","switch","clock","broken","guard","blocked","lift","stop","hammer","window",""]
const TASKS = [
	"Lấy đèn pin và áo mưa", "Ra khỏi phòng", "Đi bộ đến A5",
	"Tìm phòng A5-401 trên tầng 4", "Xem sổ điểm danh", "Xem thử dưới ngăn bàn",
	"Tìm cách bật đèn", "Quay lại lớp", "Xuống tìm bác bảo vệ",
	"Đến quầy trực", "Thử cửa ra sân", "Tìm lối khác ở sảnh A1",
	"Chân mình run quá…", "Tìm đường thoát", "Gió lùa từ đâu vậy?", "Cửa sổ tầng 4"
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
	"papers":"Xem xấp bài thi","search":"Soi dưới chiếc áo khoác",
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
		"Bữa cổ mua nhầm pin, hai đứa phải đi đổi dưới mưa. Chớp xong chờ 15 giây mới dùng lại được."],
	"coat":["Áo mưa","Móc áo cạnh cửa","ĐỒ MANG THEO",
		"Hồi mua chê màu vàng chói quá. Cổ bảo vậy mới dễ kiếm mình trong đám đông."],
	"pen":["Bút bi dính máu","Ngăn bàn giữa lớp","A5-401",
		"Máu còn ướt cả trong rãnh cầm. Trên mặt bàn đã có sẵn lời cầu cứu."],
	"broken":["Điện thoại vỡ","Giữa tầng 1 và 2","THANG BỘ",
		"Cái ốp này nhìn quen quá. Màn hình chỉ còn sáng một góc. 02:15."],
	"hammer":["Búa thoát hiểm","Hộp đỏ ngoài lớp","TẦNG 4",
		"Tay ướt quá, suýt tuột mất. Phải nắm sát đầu cán."],
	"carbon":["Liên hai","Mặt sau in ngược","A5-401    /    F1","Chữ ký quen, nét hằn lạ. Rọi qua mặt sau để đọc đúng thứ tự ba dây."],
	"rod":["Cán kích","Cuộn dây tại F1","DỤNG CỤ","Tra vào kích đang chèn dưới thùng. Đợi cần bật lên trước khi bơm tiếp."],
	"radio":["Máy 01","R   Phát lại","ĐỘI ÂM THANH    /    F1","Ghi đúng ba tiếng mình gõ bên ghế đá. Mỗi lần phát, loa vừa đi qua sẽ gọi nó quay lại."],
	"keys":["Chùm chìa","Đội âm thanh","SÂN BÓNG","Cả ba thùng xe đều mở được bằng chìa này. Xe nào gõ thừa một lần?"],
	"duty":["Thẻ trực của Lâm","Ca tối","D1","Thẻ nhựa mờ có hai lỗ bấm lệch nhau. Lâm dùng nó để canh giấy than khi in phiếu mượn phòng. Mép thẻ có vết dao rọc giấy."],
	"dorm_key":["Chìa D1-104","Răng khóa mẻ","KHAY TRẢ VÉ","Thẻ số phòng từ máy soát vé. Hồi trước phải nhấc cánh cửa phòng lên mới vặn được chìa."],
	"ticket":["Nửa vé 014","Cổng F","NHÀ XE","Mực chưa khô. Nửa con dấu còn lại ở máy soát vé sát cổng F."],
	"seal":["Lá bùa vàng","Bốn cột sân mái vòm","TRẬN PHÁP",
		"Giấy vàng vẽ chu sa của thầy pháp. Dán lên đúng bốn cây cột có dấu son quanh sân mái vòm."]
}
const MESSAGES = [
	"Dậy đi học kìa",
	"Ngủ gì lắm thế",
	"Tối thức khuya code cho lắm vào",
	"Toàn mấy dự án tào lao không kiếm được tiền",
	"Lo học để mà lấy bằng tốt nghiệp"
]
const FEMALE = ["far", "near", "plea", "reply", "hold_door", "inside"]
const LINES = {
	"wake": "Ủa… lại cúp điện…",
	"alarm": "Mười giờ rồi á?",
	"missed": "Mười bốn cuộc gọi nhỡ?",
	"sorry": "Anh dậy rồi nè.",
	"exam": "Khoan… nay kiểm tra mà!",
	"exit": "Kịp… kịp mà.",
	"library": "Ủa… điện thoại… Chết, để trên bàn rồi.",
	"who": "Ai vậy?",
	"teacher": "Còn ai chưa nộp bài không?",
	"class": "Cô Trang ơi… Có ai không?",
	"far": "Dạ.",
	"near": "Dạ.",
	"ink": "Máu hả…",
	"plea": "Nếu là anh… cứu em.",
	"answer": "Ai vậy?",
	"room": "Có ai trong đó không?",
	"locked": "Khóa rồi.",
	"clock": "Hai giờ mười bốn? Chắc hư rồi.",
	"broken": "Hai giờ… mười lăm…",
	"guard": "Bác ơi! Bác ơi!",
	"blocked": "Ủa, hồi nãy còn mở mà!",
	"hold_door": "Anh ơi, giữ cửa cho em với!",
	"inside": "Em vô được rồi.",
	"lift": "Tầng bốn? Bấm xuống mà…",
	"again": "Lại tầng bốn…",
	"rest": "Giờ mà có em ở đây… chắc em chửi anh dữ lắm ha?",
	"reply": "Ừ.",
	"run": "Buông ra!",
	"window": "Cao quá…",
	"gasp": "[Tài hít khựng]",
	"winded": "[Tài thở dốc]"
}

# Each cue contains the fraction of this take before the next phrase and
# what can be read up to that point. The full line always comes from LINES.
const CUES = {
	"class": [[.73,"Cô Trang ơi…"]],
	"plea": [[.11,""],[.25,"Nếu…"],[.63,"Nếu là anh…"]],
	"answer": [[.20,""]],
	"clock": [[.63,"Hai giờ mười bốn?"]],
	"broken": [[.73,"Hai giờ…"]],
	"guard": [[.71,"Bác ơi!"]],
	"lift": [[.48,"Tầng bốn?"]],
	"rest": [[.51,"Giờ mà có em ở đây…"]],
	"window": [[.66,""]]
}

static func caption(id:String,elapsed:float,seconds:float) -> String:
	# A shorter replacement must never hide the final words.
	for cue in CUES.get(id,[]):
		if elapsed<minf(seconds*cue[0],seconds-.55):return cue[1]
	return LINES.get(id,"")
