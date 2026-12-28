extends RefCounted

const ROOMS = {101:"Giảng đường",102:"Phòng trực",103:"Phòng máy",104:"Phòng điện",105:"Lưu trữ",106:"Giảng đường",107:"Phát thanh",108:"Y tế"}
const ORDER = ["tape102","tape103","tape106"]
const DOCS = ["evidence102","evidence105","evidence108"]
const LOCATIONS = ["CỔNG CHÍNH","SÂN TRƯỚC","DÃY A11","DÃY A11","DÃY A11","DÃY A11","PHÒNG 107","DÃY A11","SÂN TRƯỚC"]
const GOALS = [
	"Lấy thẻ trực tại chốt bảo vệ",
	"Quẹt thẻ ở sảnh A1",
	"Đọc sổ điểm danh trong phòng 101",
	"Khôi phục điện ở phòng 104",
	"Thu lại ba cuộn băng",
	"Mở khóa phòng phát thanh 107",
	"Kiểm tra máy ghi âm ở phòng 107",
	"Chạy về thang máy ở đầu dãy",
	"Chạy đến chốt bảo vệ ở cổng A",
]
const TIPS = [
	"Đi qua cổng lớn rồi rẽ phải. Tìm chiếc đài trên bàn có đèn vàng.",
	"Từ chốt, rẽ về phía sân rộng. Theo hàng đèn đến tháp A1, lên bậc thềm và nhìn cửa kính.",
	"Ra khỏi thang máy, vào cửa đầu tiên bên trái. Cuốn sổ nằm trên bàn giáo viên, dưới bảng phấn.",
	"Phòng 104 ở phía đối diện, xa hơn một nhịp hành lang. Đọc lại ghi chú LẺ BẬT, CHẴN TẮT.",
	"Tìm băng trên bàn có đèn ở các phòng 102, 103 và 106. Cúi thấp, tắt đèn để tránh bị phát hiện.",
	"Đến cửa 107 cạnh cuối hành lang. Nhập ba chữ số trên nhãn băng theo thứ tự phòng từ nhỏ đến lớn.",
	"Máy ghi âm hai cuộn đang chạy ở giữa phòng. Tìm đủ hồ sơ 102, 105 và 108 để hiểu chuyện đã xảy ra.",
	"Rời phòng 107, rẽ phải. Chạy ngược về phía phòng 101. Nhìn thang máy và nhấn E.",
	"Xuống bậc thềm, chạy thẳng dọc hàng đèn. Khi hết đường lát gạch, rẽ phải về phía cổng có đèn đỏ.",
]
const VERBS = {
	"guard":"Lấy thẻ trực","entrance":"Quẹt thẻ vào A1","exit":"Kiểm tra chiếc đài ở cổng",
	"notice":"Đọc thông báo","register":"Mở sổ điểm danh","panel":"Kiểm tra cầu dao",
	"keypad":"Nhập mã phòng 107","deck":"Nghe máy ghi âm","lift":"Gọi thang máy",
	"tape102":"Nhặt băng trực đêm","tape103":"Nhặt băng phòng máy","tape106":"Nhặt băng giảng đường",
	"evidence102":"Đọc sổ bàn giao","evidence105":"Đọc hồ sơ lớp","evidence108":"Đọc phiếu trực y tế",
}
const NOTES = {
	"guard":[
		"PHÒNG BẢO VỆ     /     02:17", "Thẻ trực đêm",
		"Em đến thay ca, đúng không? Chú để thẻ cạnh cái đài. Qua sân, lên sảnh A1 rồi quẹt thẻ. Thang máy sẽ đưa em đến dãy A11.",
		"Lấy giúp chú cuốn sổ trên bàn giáo viên phòng 101. Chú đếm mãi vẫn dư một người.",
		"Nếu loa gọi đúng tên em, đừng trả lời."
	],
	"notice":[
		"THÔNG BÁO     /     A11", "Nội quy ca đêm",
		"Các tủ sắt có khe thông gió dọc hành lang đều mở được từ bên trong. Tắt đèn, vào tủ trước khi nó tới sát người.",
		"Nó nghe được tiếng chạy. Khi bị phát hiện, chiếu thẳng đèn vào mặt nó rồi bấm R. Tụ điện cần 15 giây để nạp lại.",
		"Không đứng lại chờ tiếng chân thứ hai."
	],
	"register":[
		"PHÒNG 101     /     TRANG 42", "Một cái tên viết chì",
		"Danh sách có 41 sinh viên. Dưới dòng cuối cùng, ai đó vừa viết thêm tên tôi. Đầu bút chì vẫn còn ấm.",
		"Ở bìa sau có sơ đồ cầu dao phòng 104. Bên dưới là dòng chữ của người trực trước, hằn qua ba lớp giấy.",
		"LẺ BẬT, CHẴN TẮT.  Khi có điện, đừng đứng dưới loa."
	],
	"evidence102":[
		"HỒ SƠ 01     /     PHÒNG 102", "Sổ bàn giao ca",
		"02:12. Linh ở lại thu bài đọc cho câu lạc bộ phát thanh. Em ấy thử micro bằng cách đọc từng tên trong lớp.",
		"02:17. Hệ thống tự phát lại. Lần này giọng Linh đọc thêm tên của chính em. Tôi đã nghe thấy tiếng trả lời từ căn phòng khóa trái.",
		"Tôi cắt băng gốc thành ba đoạn."
	],
	"evidence105":[
		"HỒ SƠ 02     /     PHÒNG 105", "Phiếu mượn thiết bị",
		"Người nhận là Nguyễn An Linh, phụ trách phòng thu. Em không thuộc lớp 101. Tên em không thể có trên tờ điểm danh.",
		"Ở mặt sau, ai đó đã chép lại cách ghép ba đoạn băng. Họ đánh số từng đoạn theo căn phòng cất giữ.",
		"Xếp theo số phòng tăng dần, đừng xếp theo lúc tìm thấy."
	],
	"evidence108":[
		"HỒ SƠ 03     /     PHÒNG 108", "Tờ giấy dưới gối",
		"Tôi không nhớ nổi mẹ gọi tôi là gì. Mỗi lần cái loa đọc tên ai, một người ngoài kia lại quên mất họ.",
		"Đừng xóa băng trước khi trả lại cái tên đầu tiên. Hãy viết nó lên nhãn trắng. Chữ của bạn sẽ thay cho giọng tôi.",
		"Tôi tên là Linh."
	],
	"power":[
		"ĐIỆN TỔNG     /     A11", "Đèn báo đã sáng",
		"Từ loa hành lang vang lên một tiếng chuông. Ba đầu băng bắt đầu quay trong phòng 102, 103 và 106.",
		"Chữ số trên mỗi cuộn băng là một phần của mã khóa phòng 107. Sổ tay sẽ ghi lại các nhãn băng.",
		"Nó đang đi tìm bạn. Tủ sắt để trốn, đèn chớp để thoát."
	],
}
const TAPES = {
	"tape102":["Trực đêm","Tiếng chìa khóa rơi. Một người lẩm nhẩm đếm từ một đến bốn mươi mốt. Có tiếng gõ cửa."],
	"tape103":["Phòng máy","Tiếng từng phím gõ xuống. Mỗi lần bấm xóa, giọng trong loa lại đọc tên tôi rõ hơn."],
	"tape106":["Giảng đường","Cả lớp đồng thanh đáp có mặt. Một người còn nán lại, thì thầm xin tôi đừng trả lời."],
}
# The three original save keys now identify what followed the player out of A11.
const ENDINGS = {
	"absent":"Tôi xóa băng rồi. Sao điện thoại vẫn thu được giọng tôi gọi người thứ 42?",
	"called":"Tôi vừa đáp ở A11. Sao thẻ của tôi lại được quẹt ở thư viện cùng lúc?",
	"returned":"Tôi vừa viết lại tên Linh. Trên móc chìa trong túi cũng hiện ra tên em ấy.",
}
const SLIPS = {"absent":"281","called":"812","returned":"218"}
const RECEIPTS = {
	"absent":"BẢN GHI ĐÃ XÓA     /     VẪN CÒN MỘT GIỌNG",
	"called":"THẺ ĐÃ QUẸT     /     HAI NGƯỜI CÙNG MỘT SỐ",
	"returned":"NGƯỜI TRẢ     /     NGUYỄN AN LINH",
}

static func page(key: String,number: String = "") -> Array:
	if TAPES.has(key):
		return ["BĂNG TỪ     /     PHÒNG "+key.right(3),TAPES[key][0],TAPES[key][1],"Trên mép nhãn có một chữ số viết bằng bút đỏ. Tôi đã chép nó vào sổ tay.","SỐ TRÊN NHÃN      "+number]
	return NOTES.get(key,[])

static func targets(stage: int,tapes: Dictionary) -> Array:
	if stage == 4:
		return ORDER.filter(func(k): return not tapes.has(k))
	return [["guard"],["entrance"],["register"],["panel"],[],["keypad"],["deck"],["lift"],["exit"]][stage]
