extends Control
# All layouts share a 1600 x 900 logical canvas. Drawing in one layer keeps text crisp above 3D scaling.
const Type = preload("res://Scripts/finishes.gd")
const Case = preload("res://Scripts/case.gd")
const WHITE = Color("f2eee3")
const FOG = Color("a8b4af")
const ASH = Color("81908b")
const RED = Color("eb4c3e")
const GOLD = Color("deb783")
const TEAL = Color("9adacc")
const PAPER = Color("d5c9ac")
const INK = Color("251f1c")
const DUST = Color("635543")
const STAMP = Color("8d2c24")
const NIGHT = Color("091213")
const STEEL = Color("172629")
const FONT = Type.MEDIUM
const BOLD = Type.BOLD
const BOOK = Type.SERIF
var title_font := FontVariation.new()
var wide := FontVariation.new()
var game
var selection := 0
var targets := []
var time := 0.
var pulse := .0
var off := Vector2.ZERO
var ratio := 1.
var mouse := Vector2(-1,-1)
var page_texture: Texture2D
var source_texture: Texture2D
var item_icons := {}
var selected_item := ""
var film: ShaderMaterial
var anim := 0.

func setup(controller) -> void:
	game = controller
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_font.base_font = Type.CONDENSED
	title_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"):604.}
	title_font.spacing_glyph = 3
	wide.base_font = Type.BOLD
	wide.spacing_glyph = 4
	page_texture = load("res://Materials/grit_diff.jpg")
	source_texture = load("res://Materials/plaster_diff.jpg")
	for id in ["torch","coat","pen","broken","hammer"]:
		item_icons[id] = load("res://UI/Items/"+id+".png")

func update_fx(dt: float) -> void:
	time += dt
	anim += dt
	pulse = .5+.5*sin(time*3.72)
	var m: String = game.mode
	if film:
		film.set_shader_parameter("fear",game.stress)
		film.set_shader_parameter("shock",game.shock)
		film.set_shader_parameter("menu",1. if m in ["title","pause","death"] else 0.)
		film.set_shader_parameter("quiet",1. if m in ["note","settings","help","credits","journal","switch","confirm","atlas"] else 0.)
		film.set_shader_parameter("hidden",0.)
		film.set_shader_parameter("fade",game.fade)
		film.set_shader_parameter("muted",1. if game.settings.reduced else 0.)
		film.set_shader_parameter("blink",game.blink)
	queue_redraw()

func focus(index: int=0) -> void:
	selection = index
	anim = 0.
	targets.clear()
	queue_redraw()

func hover(p: Vector2) -> void:
	mouse = (p-off)/ratio
	for i in range(targets.size()):
		if targets[i][0].has_point(mouse):
			if selection!=i:
				selection = i
				game.ui_sound()
			return

func click(p: Vector2) -> void:
	var cursor := (p-off)/ratio
	for i in range(targets.size()):
		if targets[i][0].has_point(cursor):
			selection = i
			activate()
			return

func option_click(p: Vector2) -> void:
	hover(p)
	var point := (p-off)/ratio
	if selection<targets.size() and targets[selection][0].has_point(point):
		var id: String=targets[selection][1]
		if id=="back":game.command(id)
		else:game.change_option(id,-1 if point.x<1179 else 1)

func advance(dir: int) -> void:
	if targets.is_empty():return
	selection = posmod(selection+dir,targets.size())
	game.ui_sound()

func activate() -> void:
	if selection>=0 and selection<targets.size():
		var id = targets[selection][1]
		game.command(id)

func rect(x,y,w,h,c: Color,fill=true,thick=1.) -> void:
	draw_rect(Rect2(x,y,w,h),c,fill,-1.0 if fill else thick)
func line(x,y,x2,y2,c: Color,w=1.) -> void:
	draw_line(Vector2(x,y),Vector2(x2,y2),c,w,true)
func txt(t,x,y,sz=26,c=WHITE,face=FONT,align=HORIZONTAL_ALIGNMENT_LEFT,width=-1):
	draw_string(face,Vector2(x,y),str(t),align,width,sz,c)
func center(t,cx,y,sz=26,c=WHITE,face=FONT):
	var w=face.get_string_size(str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	txt(t,cx-w*.5,y,sz,c,face)
func right(t,x,y,sz=26,c=WHITE,face=FONT):
	txt(t,x-face.get_string_size(str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x,y,sz,c,face)
func paragraph(t,x,y,width,sz=23,c=WHITE,face=FONT,spacing=1.47):
	var text = ""
	for word in t.split(" "):
		var candidate = (text+" "+word).strip_edges()
		if face.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width and text!="":
			txt(text,x,y,sz,c,face)
			text = word
			y += sz*spacing
		else:
			text = candidate
	txt(text,x,y,sz,c,face)
	return y+sz*spacing
func zone(id,x,y,w,h) -> bool:
	var active := selection==targets.size()
	targets.append([Rect2(x,y,w,h),id])
	return active
func tag(t,x,y,col=FOG):
	txt(t,x,y,15,col,wide)
func choice(id,title,x,y,w=381,small=false) -> void:
	var active = zone(id,x-22,y-38,w,53)
	menu_row(self,title,x,y,active,23 if small else 27)

static func menu_row(ui,title,x,y,active,size_px):
	if active:
		ui.draw_line(Vector2(x-5,y-10),Vector2(x+36,y-10),RED,3.4)
		for dy in [-5,5]:ui.draw_line(Vector2(x+30,y-10+dy),Vector2(x+39,y-10),RED,2.)
	ui.txt(title,x+(58 if active else 2),y,size_px,WHITE if active else FOG,BOLD if active else FONT)

static func objective(ui,text):
	ui.draw_string_outline(BOLD,Vector2(78,110),text,HORIZONTAL_ALIGNMENT_LEFT,-1,24,4,Color(0,0,0,.58))
	ui.txt(text,78,110,24,WHITE,BOLD)

func keycap(label,x,y,w=44,col=WHITE):
	rect(x,y-26,w,35,Color(.027,.038,.04,.88))
	rect(x,y-26,w,35,Color(col,.54),false,1.3)
	center(label,x+w*.5,y,17,col,BOLD)
func footer(hint="Quay lại",id="back"):
	var active = zone(id,85,803,355,61)
	keycap("ESC",103,843,65,WHITE if active else FOG)
	txt(hint,188,845,21,WHITE if active else FOG,FONT)

func tally(x,y,k=1.,col=RED) -> void:
	for i in range(4):
		line(x+i*9*k,y+(i%2)*3*k,x+(i*9-2)*k,y+31*k,col,2.15*k)
		line(x+i*9*k+1,y+4*k,x+(i*9-1)*k,y+25*k,col,1.*k)
	line(x-8*k,y+29*k,x+35*k,y+2*k,col,3.2*k)

func panel(frame: Rect2,color: Color,radius: int,border:=Color.TRANSPARENT,thickness:=0) -> void:
	var paint:=StyleBoxFlat.new()
	paint.bg_color=color
	paint.set_corner_radius_all(radius)
	paint.border_color=border
	paint.set_border_width_all(thickness)
	draw_style_box(paint,frame)

func splash():
	rect(-600,-600,3000,2400,Color("060a0b"))
	tally(779,365,1.42)
	center("ĐIỂM DANH",800,481,44,WHITE,title_font)
	center("Đang mở hồ sơ…",800,552,19,FOG,FONT)

func title_screen():
	tally(123,94,1.,RED)
	tag("HCM-UTE    /    D1-104",186,128,TEAL)
	txt("ĐIỂM",117,291,136,WHITE,title_font)
	txt("DANH",117,428,147,WHITE,title_font)
	var rng:=RandomNumberGenerator.new()
	rng.seed=104
	for j in 6:
		line(116,403+j,531,349+j*.37,Color(RED,.657),rng.randf_range(.76,2.76))
	for i in 136:
		var x:=rng.randf_range(-6.,411.)
		draw_circle(Vector2(118+x,405-.132*x+rng.randfn(0.,7.)),rng.randf_range(.29,1.91),Color(RED,.807))
	var y:=514
	if game.can_continue:
		choice("continue","Tiếp tục cùng Tài",126,y,516)
		y+=48
	choice("new","Chơi từ đầu" if game.can_continue else "Bắt đầu cùng Tài",126,y,501)
	choice("settings","Thiết lập",126,y+48)
	choice("help","Cách chơi",126,y+96)
	choice("quit","Thoát",126,y+144)
	right("22 : 00",1485,780,53,Color(WHITE,.87),title_font)
	right("KÝ TÚC XÁ    /    KHU D",1484,821,14,TEAL,wide)
	txt("Bản đang phát triển   •   Có máu, tiếng động đột ngột và chớp sáng.",125,842,17,FOG)

func message_card():
	rect(339,278,929,345,NIGHT)
	rect(339,278,4,345,RED)
	tag("MỐC LƯU    /    D1-104",399,335,RED)
	txt("Chơi lại từ phòng Tài?",395,422,48,WHITE,BOOK)
	txt("Mốc hiện tại của Tài sẽ bị thay thế.",399,489,21,FOG)
	choice("back","Quay lại",398,573,302,true)
	choice("start","Bắt đầu",872,573,279,true)

func paused():
	tag(game.location_title(),120,139,RED)
	txt("Tạm dừng",111,256,83,WHITE,BOOK)
	paragraph(game.goal_text(),123,326,953,24,FOG)
	choice("resume","Chơi tiếp",123,416)
	choice("journal","Sổ tay và túi đồ",123,470)
	choice("campus","Bản đồ",123,524)
	choice("help","Cách chơi",123,578)
	choice("settings","Thiết lập",123,632)
	choice("checkpoint","Tải mốc đã lưu",123,686)
	choice("title","Về màn hình chính",123,740,520)
	right("Tự lưu khi hoàn thành mục tiêu",1481,834,17,FOG)

func controls():
	tag("HCM-UTE   /   D1-104",119,112,RED)
	txt("Cách chơi",111,217,74,WHITE,BOOK)
	var rows=[["W A S D","Đi bộ"],["CHUỘT","Nhìn xung quanh"],["SHIFT","Giữ để chạy"],["CTRL / C","Cúi người"],["E","Tương tác hoặc khép ghi chú"],["F","Bật và tắt đèn pin"],["R","Chớp đèn để cản thứ đang đuổi"],["H","Xem gợi ý"],["M","Bản đồ"],["TAB / J","Sổ tay và túi đồ"]]
	for i in rows.size():
		keycap(rows[i][0],119,295+i*49,126)
		txt(rows[i][1],281,295+i*49,22,WHITE)
	line(789,247,789,764,Color(FOG,.31))
	tag("DỌC ĐƯỜNG",852,296,GOLD)
	var y=paragraph("Nhìn vào đồ vật cho đến khi hiện phím E. Hình thoi đánh dấu lối đi. Dùng H để gọi lại hướng dẫn nếu đã ẩn chỉ dẫn.",852,357,576,23)
	y=paragraph("Mỗi khi tìm được manh mối, trò chơi lưu lại đồ đang mang. Nếu chết, chọn thử lại để trở về mốc gần nhất.",852,y+39,572,23)
	paragraph("Trong Thiết lập, bạn có thể giảm rung và chớp sáng hoặc chỉnh độ khó.",852,y+39,579,21,FOG)
	footer()
	if zone("credits",913,799,523,73):line(982,854,1336,854,RED,2.)
	center("Giới thiệu và nguồn",1153,842,20,WHITE,BOLD)

func credits():
	tag("ĐIỂM DANH   /   D1-104",116,123,RED)
	txt("Một đêm ở khu A",109,263,68,WHITE,BOOK)
	var y=paragraph("Tài tỉnh dậy trong căn phòng mất điện. Buổi học Machine Learning của cô Trang chỉ còn một giờ nữa là hết. Ngoài trời vẫn mưa.",120,382,624,25,WHITE,BOOK)
	paragraph("Tác phẩm hư cấu đang phát triển. Cảnh vật tham khảo khuôn viên trường. Tên phòng, nhân vật và các sự kiện trong truyện không mô tả một vụ việc có thật.",120,y+67,629,22,FOG)
	line(797,304,797,752,Color(FOG,.31))
	paragraph("Godot 4.8 · MIT   /   Blender   /   Poly Haven · CC0\nDữ liệu bản đồ © OpenStreetMap contributors · ODbL 1.0",865,368,581,22,WHITE)
	paragraph("Tham khảo hình học từ mô hình HCM-UTE, phim tư liệu, ảnh UTELens và tour 360° của trường. Nội thất từng phòng được diễn giải cho trò chơi.",865,536,577,22,FOG)
	paragraph("Chữ Be Vietnam Pro, Literata và Oswald. Âm thanh từ dự án Điểm Danh và hiệu ứng tổng hợp.",865,701,587,20,FOG)
	footer("Quay lại")

func options():
	tag("THIẾT LẬP   /   LƯU TỰ ĐỘNG",190,120,RED)
	txt("Thiết lập",182,215,71,WHITE,BOOK)
	var s = game.settings
	var rows = [
		["quality","Đồ họa",["Hiệu năng","Cân bằng","Cao"][int(s.detail)]],
		["brightness","Độ sáng","%d %%"%roundi(100.*s.brightness)],
		["volume","Âm lượng","%d %%"%s.volume],
		["sensitivity","Độ nhạy chuột","%.1f"%s.sense],
		["fullscreen","Toàn màn hình","Bật" if s.fullscreen else "Tắt"],
		["reduced","Giảm rung và chớp sáng","Bật" if s.reduced else "Tắt"],
		["guidance","Chỉ dẫn mục tiêu","Bật" if s.assist else "Tắt"],
		["difficulty","Mức độ",["Cốt truyện","Sinh tồn","Ác mộng"][int(s.difficulty)]]]
	for i in range(rows.size()):
		var y := 300+i*58
		var active := zone(rows[i][0],185,y-38,1218,56)
		if active:
			rect(178,y-38,1228,54,Color(WHITE,.075))
			rect(178,y-38,4,54,RED)
		txt(rows[i][1],201,y,24,WHITE if active else FOG,BOLD if active else FONT)
		center("‹",1011,y-1,32,RED if active else ASH)
		center(rows[i][2],1193,y,24,WHITE)
		center("›",1367,y-1,32,RED if active else ASH)
	right("Dùng ←  → hoặc bấm vào hai bên giá trị để đổi.",1401,799,18,FOG)
	footer()

func phone():
	tag("KÝ TÚC XÁ   /   KHU D   /   01/04",119,215,TEAL)
	txt("D1-104",108,335,90,WHITE,BOOK)
	paragraph("Cúp điện rồi… Đã 22:00 rồi sao?!",122,438,642,29,WHITE,BOOK)
	paragraph("Tờ thời khóa biểu trên tường ghi rõ ngày 01/04 — Machine Learning, phòng A5-401. Tối nay có bài kiểm tra giữa kỳ đêm muộn (tan lúc 23 giờ), không đi sẽ mất điểm rớt môn!",123,512,624,22,FOG)
	panel(Rect2(887,57,548,782),Color("040608"),48,Color("50616a"),3)
	panel(Rect2(900,70,522,756),Color("132327"),39)
	panel(Rect2(1102,83,125,23),Color("050809"),16)
	center("22:00",1161,224,94,WHITE,FONT)
	line(966,265,1357,265,Color(FOG,.29))
	panel(Rect2(922,303,478,96),Color("21353a"),21)
	draw_circle(Vector2(962,352),19,RED)
	center("!",962,361,25,WHITE,BOLD)
	txt("Điện thoại",1002,340,17,TEAL,BOLD)
	txt("14 cuộc gọi nhỡ",1001,376,24,WHITE,BOLD)
	panel(Rect2(922,415,478,349),Color("21353a"),21)
	draw_circle(Vector2(960,465),19,Color("4e9ded"))
	center("M",960,472,16,WHITE,BOLD)
	txt("Messenger",1000,459,16,TEAL,BOLD)
	txt("Kẻ phiền phức",1000,489,22,WHITE,BOLD)
	var y=540.
	for msg in Case.MESSAGES:
		y=paragraph(msg,952,y,423,18,WHITE,FONT,1.37)+10
	panel(Rect2(1084,802,154,5),WHITE,3)
	keycap("E",123,721,47,TEAL)
	txt("Đặt điện thoại xuống",193,722,23,WHITE,BOLD)

func timetable():
	rect(334,158,944,562,Color("15120f"))
	rect(346,146,908,560,PAPER)
	draw_texture_rect(page_texture,Rect2(346,146,908,560),false,Color(.57,.46,.372,.18))
	tag("D1-104    /    THỜI KHÓA BIỂU TREO TƯỜNG",422,232,DUST)
	txt("Lịch học tối  ·  01/04",416,326,56,INK,BOOK)
	line(420,362,1176,362,DUST,2.)
	var rows=[["Môn học","Machine Learning (Cô Trang)"],["Phòng học","A5-401"],["Thời gian","20:00 – 23:00"],["Ghi chú","Kiểm tra giữa kỳ — vắng mất điểm, rớt môn"]]
	for i in rows.size():
		var y=424+i*64
		txt(rows[i][0],424,y,23,INK,FONT)
		right(rows[i][1],1170,y,24,STAMP if i in [1,3] else INK,BOLD)
		line(422,y+16,1174,y+16,Color(DUST,.49))
	center("E    /    Đóng lại",800,820,20,FOG,BOLD)

func cracked_phone():
	panel(Rect2(604,93,392,672),Color("090e10"),34,Color("516062"),4)
	panel(Rect2(618,108,364,639),Color("030606"),25)
	center("02:15",799,428,63,Color("58877e"))
	var rng:=RandomNumberGenerator.new()
	rng.seed=215
	for seed_point in [Vector2(694,286),Vector2(937,601),Vector2(875,213),Vector2(719,689)]:
		for i in 38:
			var theta:=rng.randf_range(-PI,PI)
			var a: Vector2=seed_point
			for k in rng.randi_range(5,22):
				var next:=a+Vector2.RIGHT.rotated(theta+rng.randf_range(-.42,.42))*rng.randf_range(6.,24.)
				if not Rect2(626,119,348,603).has_point(next):break
				draw_line(a,next,Color(FOG,rng.randf_range(.163,.513)),rng.randf_range(.4,1.56),true)
				a=next
			if i<14:
				var pts:=PackedVector2Array([seed_point,seed_point+Vector2.RIGHT.rotated(theta)*rng.randf_range(24.,42.),seed_point+Vector2.RIGHT.rotated(theta+.481)*rng.randf_range(19.,48.)])
				draw_colored_polygon(pts,Color("21282b"))
	for i in 7:
		var x:=rng.randf_range(642.,971.)
		line(x,152,x,715,Color(TEAL,.101),rng.randf_range(.3,2.))

func draw_note():
	if game.note_key=="wakeup":
		phone()
	elif game.note_key=="schedule":
		timetable()
	elif game.note_key=="broken":
		cracked_phone()
		center("E    /    Cất vào túi",800,835,20,FOG,BOLD)
	elif game.note_key=="register":
		rect(287,146,1038,591,Color("15120f"))
		rect(299,133,1001,588,PAPER)
		draw_texture_rect(page_texture,Rect2(299,133,1001,588),false,Color(.57,.46,.372,.18))
		tag("A5-401    /    MACHINE LEARNING",384,226,DUST)
		txt("Sổ điểm danh",377,334,64,INK,BOOK)
		line(381,371,1211,371,DUST,2.)
		var rows=[["Sĩ số","41"],["Có mặt","40 / 41"],["Vắng","1"],["Bài kiểm tra giữa kỳ đã nộp","39 / 41"]]
		for i in rows.size():
			var y=435+i*68
			txt(rows[i][0],385,y,25,INK,FONT)
			right(rows[i][1],1200,y,31,STAMP if i==3 else INK,BOLD)
			line(382,y+17,1213,y+17,Color(DUST,.49))
		center("E    /    Khép sổ",800,827,20,FOG,BOLD)
	else:
		tag("A5-401   /   MẶT BÀN",230,271,GOLD)
		txt("“"+Case.PLEA+"”",220,426,54,Color("f18b76"),BOOK)
		line(230,489,1329,489,Color(RED,.676),2.)
		paragraph("Nét chữ đã khô. Trong ngăn bàn có một cây bút bi, đầu bút vẫn còn dính máu.",231,556,901,25,WHITE)
		keycap("E",232,719,49,TEAL)
		txt("Cất bút vào túi",303,718,22,WHITE,BOLD)
	zone("read",0,0,1600,900)

func campus_plan(area: Rect2,large: bool) -> void:
	var campus = game.world.campus
	var guide = game.guide
	var here: Vector3 = game.player.position
	var k := minf(area.size.x/622.,area.size.y/587.)
	var offset := area.get_center()-Vector2(-31,-105)*k
	var project := Transform2D(Vector2(k,0),Vector2(0,k),offset)
	var border := project*PackedVector2Array(campus.OUTLINE)
	draw_rect(area,Color("101a1b"))
	draw_rect(area,Color(FOG,.36),false,1.2)
	for i in range(-300,225,50):
		var x := offset.x+i*k
		draw_line(Vector2(x,area.position.y),Vector2(x,area.end.y),Color(FOG,.06))
	for i in range(-350,170,50):
		var y := offset.y+i*k
		draw_line(Vector2(area.position.x,y),Vector2(area.end.x,y),Color(FOG,.06))
	draw_colored_polygon(border,Color("203334"))
	border.append(border[0])
	draw_polyline(border,Color(TEAL,.56),1.7,true)
	for road in campus.roads:
		draw_polyline(project*road[0],Color("304647"),maxf(1.3,road[1]*k),true)
	for shape in campus.shapes:
		var poly: PackedVector2Array=project*shape[0]
		var tone: Color={"park":Color("355949"),"roof":Color("445d61"),"building":Color("52676a")}[shape[1]]
		draw_colored_polygon(poly,tone)
		poly.append(poly[0])
		draw_polyline(poly,Color(TEAL,.37),1.,true)
	var route: PackedVector2Array=guide.route_from(here,guide.outdoor_goal(game.world,game.stage))
	var accent := TEAL if guide.pin>=0 else GOLD
	if route.size()>1:
		var points := project*route
		draw_polyline(points,Color("081112"),5.,true)
		draw_polyline(points,accent,2.5,true)
		draw_circle(points[-1],7.,accent,false,2.,true)
	for i in campus.PLACES.size():
		if not large and i in [0,3,5,9,10,13,16,17,18]:continue
		var place: Array=campus.PLACES[i]
		var q: Vector2=project*place[3]
		var active: bool = guide.pin==i or (large and selection==i+1)
		var sz := 17 if large else 14
		var width := BOLD.get_string_size(place[1],HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
		rect(q.x-width*.5-4,q.y-sz*.65,width+8,sz+5,TEAL if active else Color("102022"))
		center(place[1],q.x,q.y+sz*.36,sz,INK if active else WHITE,BOLD)
	var dot: Vector2=project*Vector2(here.x,here.z)
	var front: Vector2=Vector2.UP.rotated(-game.player.rotation.y)
	draw_colored_polygon(PackedVector2Array([dot+front*20,dot+front.orthogonal()*8,dot-front.orthogonal()*8]),WHITE)
	draw_circle(dot,9,Color("101a1b"))
	draw_circle(dot,6,RED)

func journal():
	rect(0,0,1600,900,Color("0b1213f2"))
	tag(game.location_title(),114,104,TEAL)
	txt("Sổ tay",105,212,74,WHITE,BOOK)
	tag("VIỆC CẦN LÀM" if game.stage<15 else "KẾT CHƯƠNG 1",119,296,GOLD)
	var y=paragraph(game.goal_text(),119,350,595,28,WHITE,BOLD)
	y=paragraph(game.goal_tip(),119,y+18,590,21,FOG)
	var doc_y:=548
	if game.phone_seen or game.stage>=1:
		choice("schedule","Thời khóa biểu  ·  01/04",119,doc_y,576,true)
		doc_y+=55
	if game.stage>=5:
		choice("register","Sổ điểm danh  ·  A5-401",119,doc_y,576,true)
		doc_y+=55
	if game.stage>=6:
		choice("plea","Dòng chữ trên bàn",119,doc_y,576,true)
		doc_y+=55
	if game.stage>=9:
		choice("broken","Xem cận cảnh điện thoại vỡ",119,doc_y,576,true)
	line(766,126,766,772,Color(FOG,.28))
	var owned: Array=[]
	for id in Case.ITEMS:
		if game.items.has(id):owned.append(id)
	tag("TÚI ĐỒ   ·   %d / %d VẬT PHẨM"%[owned.size(),Case.ITEMS.size()],814,132,TEAL)
	if owned.is_empty():
		panel(Rect2(814,162,684,132),Color("0e181a"),12,Color(FOG,.22),1)
		txt("Chưa mang vật phẩm nào.",852,222,25,FOG,BOOK)
		txt("Kiểm tra bàn học và móc treo cạnh cửa phòng D1-104.",852,258,18,ASH)
	else:
		if selected_item=="" or not game.items.has(selected_item):
			selected_item=owned[-1]
		for idx in owned.size():
			var id: String=owned[idx]
			var info: Array=Case.ITEMS[id]
			var col_i:=idx%2
			var row_i:=idx/2
			var cx:=814+col_i*350
			var cy:=158+row_i*116
			var action_id:="broken" if id=="broken" else ("plea" if id=="pen" else "item_"+id)
			var active:=zone(action_id,cx,cy,334,104)
			if active:selected_item=id
			var focused: bool=active or selected_item==id
			var accent: Color=GOLD if info[2].begins_with("MANH") else TEAL
			panel(Rect2(cx,cy,334,104),Color("142427") if active else Color("0e191b"),11,accent if focused else Color(FOG,.24),2 if focused else 1)
			panel(Rect2(cx+10,cy+10,84,84),Color("070e10"),8,Color(accent,.28 if focused else .12),1)
			if item_icons.has(id) and item_icons[id]:
				draw_texture_rect(item_icons[id],Rect2(cx+12,cy+12,80,80),false)
			txt(info[2],cx+106,cy+27,10,accent,wide)
			txt(info[0],cx+106,cy+53,21,WHITE,BOOK)
			paragraph(info[1],cx+106,cy+75,216,13,FOG,FONT,1.22)
		var detail: Array=Case.ITEMS[selected_item]
		var badge_col: Color=GOLD if detail[2].begins_with("MANH") else TEAL
		panel(Rect2(814,518,684,254),Color("0c1618"),12,Color(badge_col,.38),1)
		panel(Rect2(834,554,156,182),Color("070d0f"),10,Color(FOG,.18),1)
		if item_icons.has(selected_item) and item_icons[selected_item]:
			draw_texture_rect(item_icons[selected_item],Rect2(842,568,140,140),false)
		center("VẬT THỂ",912,724,12,ASH,wide)
		txt("GHI CHÚ QUAN SÁT  ·  "+detail[2],1014,556,12,badge_col,wide)
		txt(detail[0],1014,600,31,WHITE,BOOK)
		line(1014,616,1472,616,Color(FOG,.22))
		paragraph(detail[3],1014,648,458,19,WHITE,FONT,1.44)
	footer()
	choice("campus","Bản đồ",1208,843,284,true)

func locator(dot: Vector2,destination: Vector2):
	if game.stage!=15:
		draw_circle(destination,12,GOLD,false,2.,true)
		draw_circle(destination,5,GOLD)
	var front:=Vector2.UP.rotated(-game.player.rotation.y)
	draw_colored_polygon(PackedVector2Array([dot+front*24,dot+front.orthogonal()*11,dot-front.orthogonal()*11]),WHITE)
	draw_circle(dot,11,NIGHT)
	draw_circle(dot,8,RED)

func hall_plan(area: Rect2):
	var dorm: bool=game.stage<=1
	var p: Vector3=game.player.position
	var k:=76. if dorm else 15.
	var mid:=Vector2(20.73,-306.21) if dorm else Vector2(39.95,-1.19)
	var proj:=Transform2D(Vector2(k,0),Vector2(0,k),area.get_center()-mid*k)
	draw_rect(area,STEEL)
	var regions: Array
	if dorm:
		regions=[[17.66,-309.41,5.81,6.33,""],[17.79,-309.27,1.08,1.176,"Bàn"],[21.8,-309.211,1.52,3.05,"Giường"],[17.79,-306.31,1.147,3.17,"Giường"],[20.651,-303.29,1.224,.416,"Cửa"]]
	else:
		regions=[[17.58,-19.,44.82,13.8,""],[17.58,2.83,44.82,13.87,"A4"],[23.421,-18.896,13.11,10.69,"A5-401" if p.y>11.5 else "A5"],[53.72,-18.872,6.511,10.713,"Thang bộ"],[17.658,-2.63,2.918,2.81,"A1"],[36.623,-18.88,10.41,10.682,""]]
		for row in [[17.59,-5.2,6.142,8.04],[51.51,-5.2,3.07,8.04]]:
			draw_rect(Rect2(proj*Vector2(row[0],row[1]),Vector2(row[2],row[3])*k),Color("314647"))
		if p.y<1.:
			for x in [22,29.53,37.55,45.26,53.47]:draw_circle(proj*Vector2(x,-1.2),9,Color("4d6e64"))
			center("SẢNH",area.get_center().x,area.get_center().y+46,13,FOG,wide)
	for i in regions.size():
		var row=regions[i]
		var room:=Rect2(proj*Vector2(row[0],row[1]),Vector2(row[2],row[3])*k)
		draw_rect(room,Color("304848") if i==0 else Color("223637"))
		draw_rect(room,Color(FOG,.61),false,1.1)
		var c:=room.get_center()
		center(row[4],c.x,c.y+6,16,WHITE,BOLD)
	if not dorm:tag("A5",area.position.x+64,area.position.y+71,TEAL)
	var pos: Vector3=game.next_mark
	if game.stage<2:pos=game.world.interact[game.target_key()].p
	locator(proj*Vector2(p.x,p.z),proj*Vector2(pos.x,pos.z))

func atlas() -> void:
	rect(0,0,1600,900,NIGHT)
	tag("HCM-UTE   /   SƠ ĐỒ",109,97,TEAL)
	var area:=Rect2(107,144,782,618)
	if game.stage==2:
		campus_plan(area,false)
		txt("© OpenStreetMap contributors · ODbL",110,793,14,FOG)
	else:hall_plan(area)
	tag(game.location_title(),952,218,TEAL)
	var y=paragraph(game.goal_text(),947,324,552,39,WHITE,BOOK,1.39)
	paragraph(game.goal_tip(),952,y+24,509,22,FOG)
	draw_circle(Vector2(967,667),7,RED)
	txt("Vị trí của Tài",996,674,20,WHITE)
	if game.stage<15:
		draw_circle(Vector2(967,716),8,GOLD,false,2.,true)
		txt("Điểm tiếp theo",996,723,20,WHITE)
	footer()

func switchboard():
	tag("A5    /    TẦNG 4    /    ĐIỆN TỔNG",118,142,GOLD)
	txt("Tủ phân phối điện A5",114,222,56,WHITE,BOOK)
	# Maintenance slip pinned inside the cabinet door
	rect(114,274,458,452,Color("15120f"))
	rect(122,266,448,448,PAPER)
	draw_texture_rect(page_texture,Rect2(122,266,448,448),false,Color(.57,.46,.372,.18))
	rect(122,266,448,10,STAMP)
	tag("TỔ ĐIỆN KHU A   ·   PHIẾU BẢO TRÌ",150,312,STAMP)
	txt("Nhật ký kiểm tra tuyến",148,358,28,INK,BOOK)
	line(148,376,542,376,Color(DUST,.6),1.5)
	var notes=[
		["Tuyến I","Mạch đèn trần phòng học A5-401. Tiếp điểm ổn định."],
		["Tuyến II","Quạt trần hành lang Bắc — nước mưa dột chạm vỏ sắt!"],
		["Tuyến III","Máng đèn chiếu sáng hành lang tầng 4. Hoạt động tốt."],
		["Tuyến IV","Ổ cắm cuối dãy cạnh cầu thang — dây rò điện ra khung!"]
	]
	var ny:=412.
	for row in notes:
		txt(row[0],148,ny,18,INK,BOLD)
		ny=paragraph(row[1],242,ny,298,17,INK,FONT,1.32)+12.
	line(148,634,542,634,Color(DUST,.5))
	paragraph("LƯU Ý: Chỉ đóng các tuyến chiếu sáng an toàn. Tuyệt đối không đóng tuyến đang chạm vỏ / rò điện!",148,662,394,16,STAMP,BOLD,1.34)
	# 4 neutral circuit breakers
	rect(618,266,866,382,Color("151e1c"))
	draw_texture_rect(source_texture,Rect2(618,266,866,382),false,Color(.48,.56,.49,.34))
	rect(618,266,866,382,Color(FOG,.55),false,1.4)
	for i in range(4):
		var x:=742+i*206
		var live=game.toggles[i]
		var active:=zone("toggle"+str(i),x-88,282,176,348)
		center(["I","II","III","IV"][i],x,338,28,WHITE if active else FOG,BOLD)
		rect(x-46,364,92,143,Color("080c0b"))
		rect(x-46,364,92,143,GOLD if active else Color(FOG,.5),false,1.6)
		var yy=380 if live else 447
		rect(x-57,yy+8,114,40,Color("060b0a"))
		rect(x-57,yy,114,40,TEAL if live else Color("8d4237"))
		for j in range(4):line(x-36,yy+11+j*6,x+36,yy+11+j*6,Color(INK,.77),1.3)
		center("ĐANG BẬT" if live else "ĐANG TẮT",x,548,15,TEAL if live else FOG,wide)
		center("TUYẾN "+["I","II","III","IV"][i],x,596,19,WHITE if active else FOG,BOLD)
	center("Đọc kỹ phiếu bảo trì bên trái trước khi đóng điện.",1051,694,21,GOLD)
	center("1 – 4    Gạt từng cần           ENTER    Cấp điện",1051,742,19,FOG)
	var active:=zone("power",1214,798,269,67)
	rect(1214,798,269,67,RED if active else Color("9d3b31"))
	center("CẤP ĐIỆN",1348,838,18,WHITE,wide)
	footer()

func final_page():
	var electric: bool=game.death_reason=="Tủ điện"
	tag(game.death_reason.to_upper()+"    /    A5",119,211,RED)
	txt("Đoản mạch" if electric else "Nó bắt được tôi",109,343,74,WHITE,BOOK)
	paragraph("Giữ hai nhánh bị chập ở vị trí TẮT. Chỉ cấp điện cho đèn lớp và đèn hành lang." if electric else game.goal_tip(),121,445,651,24,FOG)
	choice("checkpoint","Thử lại từ mốc đã lưu",123,626,650)
	choice("title","Về màn hình chính",123,695,610)

func reticle(focus_key,label_text):
	if focus_key!="":
		draw_arc(Vector2(800,450),10,0,TAU,32,Color(WHITE,.91),1.76,true)
		draw_circle(Vector2(800,450),2.,WHITE)
		var caption: String = label_text
		var w: float = BOLD.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+104
		rect(800-w*.5,511,w,58,Color(.018,.029,.029,.85))
		keycap("E",816-w*.5,549,35,GOLD)
		txt(caption,867-w*.5,548,22,WHITE,BOLD)
	else:
		draw_circle(Vector2(800,450),3.2,Color(0,0,0,.57))
		draw_circle(Vector2(800,450),1.95,Color(WHITE,.88))

func shortcuts():
	if game.player.energy<.982:
		rect(58,765,187,4,Color(WHITE,.19))
		rect(58,765,187*game.player.energy,4,WHITE if game.player.energy>.3 else RED)
	if game.stage in [13,14]:
		var f=game.player.charge
		var col=TEAL if f>=1. else FOG
		keycap("R",58,825,37,col)
		txt("CHỚP ĐÈN" if f>=1. else "NẠP   %d s"%ceili((1.-f)*15.),109,823,14,col,wide)
		rect(109,839,134,2,Color(WHITE,.19))
		rect(109,839,134*f,2,col)
	elif game.items.has("torch"):
		keycap("F",58,825,37,FOG)
		txt("ĐÈN PIN",110,823,14,FOG,wide)
	if not game.player.standing:txt("ĐANG CÚI",58,743,14,TEAL,wide)
	keycap("H",1023,825,37,FOG)
	txt("GỢI Ý",1075,823,14,FOG,wide)
	keycap("M",1186,825,37,TEAL)
	txt("BẢN ĐỒ",1238,823,14,TEAL,wide)
	keycap("TAB",1383,825,63,FOG)
	txt("SỔ TAY",1460,823,14,FOG,wide)

func subtitle(text: String,y:=727,col:=WHITE):
	var limit := 880 if OS.has_feature("mobile") else 1190
	var w := FONT.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	if w<=limit:
		rect(775-w*.5,y-35,w+50,54,Color(.01,.016,.016,.84))
		center(text,800,y,22,col,FONT)
	else:
		var block := FONT.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,limit,22)
		rect(775-limit*.5,y-block.y-7,limit+50,block.y+20,Color(.01,.016,.016,.88))
		draw_multiline_string(FONT,Vector2(800-limit*.5,y-block.y+23),text,HORIZONTAL_ALIGNMENT_CENTER,limit,22,-1,col)

func waypoint(goal: Array,clr: Color,danger: bool):
	if goal.size()>0:
		var m: Vector2 = (goal[0]-off)/ratio
		var d: float = goal[1]
		if d>1.19 or not goal[2]:
			var u = (m-Vector2(800,450)).normalized()
			var pin := Vector2(clampf(m.x,63,1537),clampf(m.y,157,721))
			var alpha = .88 if danger else .72
			if not pin.is_equal_approx(m):
				draw_line(pin-u*13+u.orthogonal()*6,pin,Color(clr,alpha),2.,true)
				draw_line(pin-u*13-u.orthogonal()*6,pin,Color(clr,alpha),2.,true)
			else:
				draw_polyline(PackedVector2Array([pin+Vector2(0,-7),pin+Vector2(5.5,0),pin+Vector2(0,7),pin+Vector2(-5.5,0),pin+Vector2(0,-7)]),Color(clr,alpha),2.,true)
			center(str(roundi(d))+" m",pin.x,pin.y+29,15,Color(WHITE,.88),BOLD)

func hud():
	var chase: bool=game.stage in [13,14]
	var hint: bool=game.hint_time>0.
	if game.stage<15 and (game.objective_time>0. or game.settings.assist or hint or chase):
		rect(56,57,3,56,RED if chase else GOLD)
		txt(game.location_title(),79,72,14,FOG,wide)
		objective(self,game.goal_text())
		if hint or game.settings.assist and game.progress_clock>38. and not chase:
			paragraph(game.goal_tip(),78,154,606,19,GOLD,BOLD)
	if game.stage==15 and (hint or game.progress_clock>2.2 and game.progress_clock<20.0):
		panel(Rect2(436,56,728,108),Color("081012dd"),12,Color(TEAL,.42),1)
		center("HẾT CHƯƠNG 1   ·   CỬA SỔ TẦNG 4",800,96,16,TEAL,wide)
		center("Phía dưới là khoảng sân tối ngập mưa. Mở TAB xem lại hồ sơ hoặc ESC về màn hình chính.",800,136,19,FOG,FONT)
	if game.save_clock>0:
		right("ĐÃ LƯU",1538,76,14,Color(TEAL,minf(1.,game.save_clock*1.4)),wide)
	if game.resting<=0. and game.strike<=0.:
		reticle(game.nearest,game.prompt())
		if game.settings.assist or hint:waypoint(game.marker(),RED if chase else GOLD,chase)
		shortcuts()
	if game.narration_time>0.:subtitle(game.narration)

func _draw():
	if not game:return
	ratio = minf(size.x/1600.,size.y/900.)
	off = (size-Vector2(1600,900)*ratio)*.5
	draw_set_transform(off,0.,Vector2.ONE*ratio)
	targets.clear()
	match game.mode:
		"boot": splash()
		"title": title_screen()
		"pause": paused()
		"confirm": message_card()
		"help": controls()
		"credits": credits()
		"settings": options()
		"journal": journal()
		"atlas": atlas()
		"note": draw_note()
		"switch": switchboard()
		"death": final_page()
		"play": hud()
		"wake":
			if game.narration_time>0.:subtitle(game.narration)
	if game.mode=="lift" and game.lift_time>2.61 and game.lift_time<5.42:
		var labels:=["01","02","03","04"] if game.lift_floor==0 else ["03","02","01","04"]
		center("A1   /   THANG MÁY",800,357,17,FOG,wide)
		center(labels[clampi(game.last_lift,0,3)],800,500,101,RED,title_font)
		center("↓     01",800,571,24,FOG,BOLD)
	if game.toast_time>0. and game.mode!="boot":
		var wd=FONT.get_string_size(game.toast,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+54
		rect(800-wd*.5,59,wd,55,Color(.024,.033,.035,.96))
		center(game.toast,800,95,21,GOLD,BOLD)
	if game.show_fps:
		right("%d FPS   ·   %s"%[Engine.get_frames_per_second(),RenderingServer.get_video_adapter_name()],1572,29,16,TEAL,BOLD)
