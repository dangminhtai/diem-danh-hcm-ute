extends RefCounted

const KEYS = ["bag","exit","","class","register","pen","switch","clock","broken","guard","blocked","lift","stop","hammer","window",""]
const TASKS = [
	"Lấy đèn pin và áo mưa",
	"Rời phòng D1-104",
	"Đi bộ đến khu A5",
	"Lên tầng 4, tìm phòng A5-401",
	"Xem sổ điểm danh trên bàn giảng viên",
	"Tìm chiếc bàn có vết máu",
	"Tìm tủ điện tổng của A5",
	"Quay lại lớp, nhìn đồng hồ",
	"Xuống tìm bác bảo vệ",
	"Kiểm tra chỗ trực bảo vệ",
	"Tìm lối ra khỏi khu A",
	"Thử thang máy ở sảnh A1",
	"Rời thang máy, tìm chỗ nghỉ",
	"Lấy búa thoát hiểm",
	"Chạy đến cửa sổ cuối hành lang",
	"Cửa sổ tầng 4"
]
const HINTS = [
	"Nhìn về phía bàn học có điện thoại, đồng hồ báo thức và thời khóa biểu. Áo mưa treo bên cửa ra vào.",
	"Đến sát cửa có ô kính đen, nhấn E để mở. Bước qua hành lang và xuống sân.",
	"Đi xuyên sân B, men bên hông thư viện rồi qua nhà vòm. Cửa vào A5 ở đầu dãy phía sân bóng.",
	"Đi cầu thang bộ bên dãy A5. Lên ba lượt, mỗi lượt hai vế. Rẽ trái theo hành lang, vào cửa dưới biển A5-401.",
	"Đi đến bàn gỗ cạnh bảng xanh. Mở cuốn sổ nằm cạnh xấp bài giữa kỳ.",
	"Nhìn xuống dãy bàn giữa, ngay dưới máng đèn trần bị đứt. Bút nằm trong ngăn bàn.",
	"Ra hành lang phía cửa gần bảng. Tủ điện nằm sát đầu hồi, phía thang máy. Đọc nhãn trong tủ.",
	"Vào cửa gần bục giảng, ngước nhìn đồng hồ trên bảng xanh. Lại gần để xem giờ.",
	"Xuống cầu thang bộ vừa đi lên. Để ý vật đang lóe sáng ở chiếu nghỉ giữa tầng 2 và 1.",
	"Đi hết vế thang xuống tầng 1, vòng qua dãy bàn gỗ trong sảnh. Quầy ở cạnh thang máy.",
	"Quay về lối đi vào từ sân bóng, kiểm tra cửa cuốn ở cuối sảnh.",
	"Đi dọc sảnh trở về chỗ trực. Nhấn nút cạnh cửa thang máy, phía tòa nhà trung tâm.",
	"Rời cửa thang máy và rẽ về phía biển A5. Tìm ghế đá bên lan can tầng 4. Cũng có thể thử gọi thang lần nữa.",
	"Giữ Shift, chạy theo hành lang A5 đến hộp đỏ gắn trên tường. Nhấn E lấy búa. Quay lại chớp đèn bằng R nếu nó áp sát.",
	"Qua hộp búa, rẽ vào lối có dấu chân máu trước cầu thang. Đến sát ô kính nhìn ra ngoài rồi nhấn E.",
	"Bản thảo hiện dừng tại đây. Mốc này đã được giữ riêng, diễn biến sau cửa sổ vẫn còn bỏ ngỏ."
]
const ACTION = {
	"alarm":"Tắt báo thức","phone":"Xem điện thoại","schedule":"Xem thời khóa biểu",
	"bag":"Lấy đèn pin","coat":"Lấy áo mưa","exit":"Mở cửa phòng","register":"Đọc sổ điểm danh",
	"pen":"Nhìn mặt bàn và lấy bút","switch":"Mở tủ điện","clock":"Xem đồng hồ",
	"broken":"Nhặt điện thoại vỡ","guard":"Kiểm tra quầy trực","blocked":"Kéo thử cửa cuốn",
	"lift":"Gọi thang máy","repeat":"Thử xuống tầng 1 lần nữa","stop":"Ngồi nghỉ một lát",
	"hammer":"Rút búa thoát hiểm","window":"Dùng búa đập kính",
	"locked_402":"Thử mở cửa phòng A5-402","locked_tech":"Thử mở cửa phòng kỹ thuật"
}
const ITEMS = {
	"torch":[
		"Đèn pin",
		"F để bật tắt. R để chớp đèn khi bị đuổi.",
		"TRANG BỊ  ·  F / R",
		"Đèn pin vỏ cao su để sẵn trên bàn phòng D1-104 phòng khi khu D cúp điện. Tụ chớp cần khoảng 15 giây để nạp đầy sau mỗi lần bấm R."
	],
	"coat":[
		"Áo mưa",
		"Lấy bên cửa phòng D1-104.",
		"TRANG BỊ  ·  KTX D1",
		"Áo mưa cánh dơi màu vàng treo cạnh cửa phòng. Ngoài trời mưa nặng hạt suốt quãng đường từ ký túc xá sang khu A5."
	],
	"pen":[
		"Bút bi dính máu",
		"Ngòi bút dính máu. Nhặt trong ngăn bàn ở A5-401.",
		"MANH MỐI  ·  A5-401",
		"Cây bút bi xanh nằm sâu trong ngăn bàn giữa lớp, ngay dưới dòng chữ cầu cứu đã khô trên mặt gỗ. Phần đầu ngòi vẫn bết vết máu sẫm."
	],
	"broken":[
		"Điện thoại vỡ",
		"Mặt kính nát vụn. Chỉ nhìn được 02:15.",
		"MANH MỐI  ·  THANG BỘ",
		"Nhặt ở chiếu nghỉ giữa tầng 2 và tầng 1 cầu thang A5. Ốp máy và vết trầy nhìn rất quen, nhưng màn hình đã rạn nát, chỉ còn hiện mờ 02:15. Nhấn Enter hoặc bấm lại để soi kỹ."
	],
	"hammer":[
		"Búa thoát hiểm",
		"Lấy từ hộp đỏ trên hành lang tầng 4.",
		"CÔNG CỤ  ·  TẦNG 4",
		"Búa phá kính chuyên dụng hai đầu thép nhọn rút từ hộp cứu hỏa ngoài hành lang A5. Đủ nặng để đập vỡ kính cường lực cuối dãy."
	]
}
const MESSAGES = [
	"Dậy đi học kìa",
	"Ngủ gì lắm thế",
	"Tối thức khuya code cho lắm vào",
	"Toàn mấy dự án tào lao không kiếm được tiền",
	"Lo học để mà lấy bằng tốt nghiệp"
]
const CLOCK = "Lạ nhỉ, mình mới đến trường có mấy phút mà đồng hồ đã hư rồi."
const PLEA = "nếu là anh, xin hãy đến và cứu em"
