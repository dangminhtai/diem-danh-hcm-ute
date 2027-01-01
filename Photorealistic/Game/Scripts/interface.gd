extends Control
# All layouts share a 1600 x 900 logical canvas. Drawing in one layer keeps text crisp above 3D scaling.
const CLOCK_DETAIL = preload("res://UI/clock_detail.jpg")
const BALLPOINT = preload("res://UI/ballpoint.png")
const LAST_LINE = preload("res://UI/last_line.svg")
const DESK = preload("res://Materials/oak_diff.jpg")
const Type = preload("res://Scripts/finishes.gd")
const Case = preload("res://Scripts/case.gd")
const WHITE = Color("f5e9cf")
const FOG = Color("c0bfb2")
const ASH = Color("81908b")
const RED = Color("e7523d")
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
	title_font.base_font = Type.INKED
	title_font.spacing_glyph = 3
	wide.base_font = Type.CONDENSED
	wide.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"):582.}
	wide.spacing_glyph = 3
	page_texture = load("res://Materials/grit_diff.jpg")
	source_texture = load("res://Materials/plaster_diff.jpg")
	for id in ["torch","coat","pen","broken","hammer","seal"]:
		item_icons[id] = load("res://UI/Items/"+id+".png")
	for id in ["carbon","rod","radio","keys","ticket","dorm_key","duty"]:
		item_icons[id]=load("res://UI/Items/"+id+".svg")

func update_fx(dt: float) -> void:
	time += dt
	anim += dt
	pulse = .5+.5*sin(time*3.72)
	var m: String = game.mode
	if game.world and not game.world.handset.callback_active:
		game.world.handset.inspect(m=="note" and game.note_key=="wakeup",anim,game.settings.reduced)
	if film:
		film.set_shader_parameter("fear",game.stress)
		film.set_shader_parameter("shock",game.shock)
		film.set_shader_parameter("menu",1. if m in ["title","pause","death"] else 0.)
		film.set_shader_parameter("quiet",1. if m in ["note","settings","sound","help","credits","journal","switch","confirm","atlas","chapters"] else 0.)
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
		if id in ["back","sound"]:game.command(id)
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
	if face==BOOK and sz>=44:
		var printed:=str(t).to_upper()
		var height:=roundi(sz*.90)
		var paper:bool=c==INK
		var origin:=Vector2(x+5,y)
		var run:float=title_font.get_string_size(printed,HORIZONTAL_ALIGNMENT_LEFT,-1,height).x
		if not paper:
			draw_string(title_font,origin+Vector2(-2,2),printed,align,width,height,Color("842419c2"))
		draw_string(title_font,origin,printed,align,width,height,c)
		# A dry stroke across the baseline, keyed to this heading's ink width.
		scar(origin.x-3,y+sz*.23,minf(run*.74,330.),STAMP if paper else RED)
		return
	if face==title_font:
		draw_string(face,Vector2(x-3,y+3),str(t),align,width,sz,Color("621914d0"))
	draw_string(face,Vector2(x,y),str(t),align,width,sz,c)

func scar(x:float,y:float,length:float,col:Color):
	var rng:=RandomNumberGenerator.new()
	rng.seed=401
	for i in 7:
		var start:=rng.randf_range(-4.,length*.13)
		var finish:=rng.randf_range(length*.51,length*1.07)
		line(x+start,y+rng.randf_range(-1.,3.),x+finish,y-4.+rng.randf_range(-1.,2.),Color(col,.60),rng.randf_range(.55,1.72))
	for i in 17:
		var u:=rng.randf_range(-.04,1.1)
		draw_circle(Vector2(x+length*u,y-4.*u+rng.randfn(0.,2.9)),rng.randf_range(.43,1.32),Color(col,.72))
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
	txt(str(t).replace("   /   ","   ·   "),x,y,18,col,wide)
func choice(id,title,x,y,w=381,small=false) -> void:
	var active = zone(id,x-22,y-35,w,48 if game.mode=="title" else 53)
	menu_row(self,title,x,y,active,23 if small else 27)

static func menu_row(ui,title,x,y,active,size_px):
	if active:
		ui.line(x-24,y-10,x-17,y-2,RED,3.)
		ui.line(x-17,y-2,x-3,y-28,RED,3.)
		ui.line(x-19,y,x-6,y-26,RED,1.1)
		var length:float=Type.INKED.get_string_size(title.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,size_px+2).x
		ui.scar(x+4,y+8,length,RED)
		ui.txt(title.to_upper(),x+5,y,size_px+2,WHITE,Type.INKED)
	else:
		ui.txt(title,x+4,y,size_px+2,FOG,Type.CONDENSED)

static func objective(ui,text):
	ui.draw_string_outline(Type.INKED,Vector2(78,112),text.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,28,3,Color(0,0,0,.71))
	ui.txt(text.to_upper(),78,112,28,WHITE,Type.INKED)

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
	center("Đang vào ký túc xá…",800,552,19,FOG,FONT)

func title_screen():
	tally(123,61,1.,RED)
	tag("HCM-UTE    D1-104",186,95,TEAL)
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
		choice("chapters","Chọn mốc",126,y,516)
		y+=48
	choice("new","Chơi lại từ đầu" if game.can_continue else "Bắt đầu cùng Tài",126,y,501)
	choice("settings","Thiết lập",126,y+48)
	choice("help","Cách chơi",126,y+96)
	choice("quit","Thoát",126,y+144)
	right("22 : 00",1485,780,53,Color(WHITE,.87),title_font)
	right("KÝ TÚC XÁ KHU D",1484,821,14,TEAL,wide)
	txt("Có cảnh máu, tiếng động đột ngột và ánh sáng nhấp nháy.",125,842,17,FOG)

func message_card():
	rect(339,278,929,345,NIGHT)
	rect(339,278,4,345,RED)
	tag("MỐC LƯU D1-104",399,335,RED)
	txt("Chơi lại từ phòng Tài?",395,422,48,WHITE,BOOK)
	txt("Lượt chơi lại giữ nguyên bản lưu chính và các mốc đã mở.",399,489,21,FOG)
	choice("back","Quay lại",398,573,302,true)
	choice("start","Bắt đầu",872,573,279,true)

func paused():
	if game.lift.paused:
		tag("A1   /   THANG MÁY",120,139,RED)
		txt("Tạm dừng",111,256,83,WHITE,BOOK)
		choice("resume","Chơi tiếp",123,423)
		choice("checkpoint","Về cửa thang máy",123,489)
		choice("title","Về màn hình chính",123,555)
		return
	tag(game.location_title(),120,139,RED)
	txt("Tạm dừng",111,256,83,WHITE,BOOK)
	paragraph(game.goal_text(),123,326,953,32,GOLD,Type.HAND)
	choice("resume","Chơi tiếp",123,416)
	choice("journal","Sổ tay và túi đồ",123,470)
	choice("campus","Bản đồ",123,524)
	choice("help","Cách chơi",123,578)
	choice("settings","Thiết lập",123,632)
	choice("checkpoint","Tải mốc gần nhất",123,686)
	choice("chapters","Chọn mốc",123,740,520)
	choice("title","Về màn hình chính",123,794,520)
	right("Tự lưu khi hoàn thành mục tiêu" if game.profile.replay.is_empty() else "Đang chơi lại. Bản lưu chính được giữ nguyên.",1481,834,17,FOG)

func chapters():
	rect(0,0,1600,900,Color("040909be"))
	tag("ĐIỂM DANH",116,107,RED)
	txt("Chọn mốc",108,201,72,WHITE,BOOK)
	var total_unlocked:int=game.profile.unlocked+1+game.profile.court_count()
	right("%d mốc đã mở"%total_unlocked,1480,197,21,TEAL,BOLD)
	line(115,239,1484,239,Color(ASH,.34))
	var base_count:int=game.Profile.STARTS.size()
	var total_slots:int=base_count+game.Profile.COURT_STARTS.size()
	var main_slot:int=game.profile.scene_index(game.profile.checkpoint)
	var rows:int=game.Profile.COLUMNS_HEIGHT
	for i in range(total_slots):
		var x:=116+int(i/rows)*465
		var y:=277+(i%rows)*36
		var open:bool=i<total_unlocked
		var active:bool=open and zone("scene_"+str(i),x-7,y-25,443,35)
		if active:
			rect(x-7,y-25,443,35,Color("192222"))
			rect(x-7,y-25,3,35,RED)
		txt("%02d"%(i+1),x+18,y,16,GOLD if open else ASH,BOLD)
		if open:
			var label_title:String=game.Profile.STARTS[i][0] if i<base_count else game.Profile.COURT_STARTS[i-base_count][0]
			txt(label_title,x+61,y,20,WHITE if active else FOG,BOLD if active else FONT)
			if i==main_slot:right("Đã lưu",x+422,y,15,TEAL)
		else:txt("Chưa mở",x+61,y,19,ASH)
	line(115,769,1484,769,Color(ASH,.34))
	footer()
	right("Chơi lại từ đầu mốc. Tiến độ chính và các mốc đã mở được giữ nguyên.",1481,842,19,FOG)

func controls():
	tag("ĐIỂM DANH",119,112,RED)
	txt("Cách chơi",111,217,74,WHITE,BOOK)
	var rows=[["W A S D","Đi bộ"],["CHUỘT","Nhìn xung quanh"],["SHIFT","Giữ để chạy"],["CTRL","Cúi người"],["E","Tương tác hoặc khép ghi chú"],["F","Bật và tắt đèn pin"],["R","Chớp đèn hoặc phát lại nhịp gõ ở khu F"],["H","Xem gợi ý"],["M","Bản đồ"],["TAB","Sổ tay và túi đồ"]]
	for i in rows.size():
		keycap(rows[i][0],119,295+i*49,126)
		txt(rows[i][1],281,295+i*49,22,WHITE)
	line(789,247,789,764,Color(FOG,.31))
	tag("DỌC ĐƯỜNG",852,296,GOLD)
	var y=paragraph("Nhìn vào đồ vật đến khi thấy phím E. Chấm vàng chỉ lối đi. Nhấn H nếu cần xem lại hướng dẫn.",852,357,576,23)
	y=paragraph("Mỗi khi tìm được manh mối, trò chơi lưu lại đồ đang mang. Nếu chết, chọn thử lại để trở về mốc gần nhất.",852,y+39,572,23)
	paragraph("Trong Thiết lập, bạn có thể giảm rung và chớp sáng hoặc chỉnh độ khó.",852,y+39,579,21,FOG)
	footer()
	if zone("credits",913,799,523,73):line(982,854,1336,854,RED,2.)
	center("Giới thiệu và nguồn",1153,842,20,WHITE,BOLD)

func credits():
	tag("ĐIỂM DANH",116,123,RED)
	txt("Một đêm ở khu A",109,263,68,WHITE,BOOK)
	var y=paragraph("Tài tỉnh dậy trong căn phòng mất điện. Buổi học Machine Learning của cô Trang chỉ còn một giờ nữa là hết. Ngoài trời vẫn mưa.",120,382,624,25,WHITE,BOOK)
	paragraph("Đây là tác phẩm hư cấu. Cảnh vật tham khảo khuôn viên trường. Tên phòng, nhân vật và các sự kiện trong truyện không mô tả một vụ việc có thật.",120,y+67,629,22,FOG)
	line(797,304,797,752,Color(FOG,.31))
	paragraph("Godot 4.8 (MIT), Blender và Poly Haven (CC0). Dữ liệu bản đồ © OpenStreetMap contributors · ODbL 1.0",865,368,581,22,WHITE)
	paragraph("Tham khảo hình học từ mô hình HCM-UTE, phim tư liệu, ảnh UTELens và tour 360° của trường. Nội thất từng phòng được diễn giải cho trò chơi.",865,536,577,22,FOG)
	paragraph("Chữ Vắng Mặt 401, Oswald, Patrick Hand, Be Vietnam Pro và Literata. Thoại do VieNeu-TTS và Sound tổng hợp.",865,701,587,20,FOG)
	footer("Quay lại")

func options():
	var sound: bool=game.mode=="sound"
	tag("ĐIỂM DANH    ·    LƯU TỰ ĐỘNG",190,120,RED)
	txt("Âm thanh" if sound else "Thiết lập",182,215,71,WHITE,BOOK)
	var s = game.settings
	var rows = [
		["quality","Đồ họa",["Hiệu năng","Cân bằng","Cao"][int(s.detail)]],
		["brightness","Độ sáng","%d %%"%roundi(100.*s.brightness)],
		["volume","Âm lượng","%d %%"%s.volume],
		["sound","Âm thanh","Giọng nói và phụ đề"],
		["sensitivity","Độ nhạy chuột","%.1f"%s.sense],
		["fullscreen","Toàn màn hình","Bật" if s.fullscreen else "Tắt"],
		["reduced","Giảm rung và chớp sáng","Bật" if s.reduced else "Tắt"],
		["guidance","Chỉ dẫn mục tiêu","Bật" if s.assist else "Tắt"],
		["difficulty","Mức độ",["Cốt truyện","Sinh tồn","Ác mộng"][int(s.difficulty)]]]
	if sound:
		rows=[
			["voice","Giọng nói","%d %%"%s.voice],
			["subtitles","Phụ đề","Bật" if s.subtitles else "Tắt"]]
	for i in range(rows.size()):
		var y := 288+i*58
		var active := zone(rows[i][0],185,y-38,1218,56)
		if active:
			rect(178,y-38,1228,54,Color(WHITE,.075))
			rect(178,y-38,4,54,RED)
		txt(rows[i][1],201,y,27,WHITE if active else FOG,Type.INKED if active else Type.CONDENSED)
		center("‹",1011,y-1,32,RED if active else ASH)
		center(rows[i][2],1193,y,26,WHITE,Type.CONDENSED)
		center("›",1367,y-1,32,RED if active else ASH)
	if sound:
		txt("Các đoạn hội thoại chưa lồng tiếng ở phần sau luôn hiển thị chữ để giữ mạch truyện.",186,445,18,ASH)
	right("Thay đổi bằng phím trái và phải hoặc bấm hai bên giá trị.",1401,799,18,FOG)
	footer()

func phone():
	tag("PHÒNG D1-104",121,240,TEAL)
	txt("Trễ rồi.",112,352,84,WHITE,BOOK)
	line(122,398,683,398,Color(FOG,.36))
	txt("Machine Learning",122,464,29,WHITE,BOLD)
	txt("A5-401     ·     20:00 – 23:00",122,515,24,GOLD)
	paragraph("Kiểm tra giữa kỳ cuối buổi. Giờ chạy qua còn kịp.",122,590,538,24,FOG,BOOK)
	var picture: Texture2D=game.world.handset.picture
	if picture:draw_texture_rect(picture,Rect2(842,0,600,900),false)
	else:
		panel(Rect2(863,105,604,643),NIGHT,24,Color(FOG,.3),2)
		tag("22:00    /    01.04",906,186,TEAL)
		txt("14 cuộc gọi nhỡ",904,268,42,WHITE,BOLD)
		line(906,309,1419,309,Color(FOG,.32))
		txt("Kẻ phiền phức",905,371,27,GOLD,BOLD)
		var y:=433.
		for msg in Case.MESSAGES:y=paragraph(msg,906,y,498,22,WHITE,FONT,1.25)+14.
	if game.input_delay<=0.:
		keycap("E",123,721,47,TEAL)
		txt("Đặt điện thoại xuống",193,722,22,WHITE,BOLD)
	if game.note_return=="play" and game.narration_time>0.:
		subtitle(game.narration,859)

func close_note(label: String, y: float) -> void:
	var x := 800.-(BOLD.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+58.)*.5
	keycap("E",x,y,41,TEAL)
	txt(label,x+58,y,20,WHITE,BOLD)

func timetable():
	rect(334,158,944,562,Color("15120f"))
	rect(346,146,908,560,PAPER)
	draw_texture_rect(page_texture,Rect2(346,146,908,560),false,Color(.57,.46,.372,.18))
	tag("THỜI KHÓA BIỂU",422,232,DUST)
	txt("Lịch học tối  ·  01/04",416,326,56,INK,BOOK)
	line(420,362,1176,362,DUST,2.)
	var rows=[["Môn học","Machine Learning (Cô Trang)"],["Phòng học","A5-401"],["Thời gian","20:00 – 23:00"],["Ghi chú","Kiểm tra giữa kỳ cuối buổi"]]
	for i in rows.size():
		var y=424+i*64
		txt(rows[i][0],424,y,23,INK,FONT)
		right(rows[i][1],1170,y,24,STAMP if i in [1,3] else INK,BOLD)
		line(422,y+16,1174,y+16,Color(DUST,.49))
	txt("Thi được 9,9 thôi nghen. Dư 0,1 để còn hên.",424,674,27,STAMP,Type.HAND)
	close_note("Đóng lại",820)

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

func clock_note() -> void:
	rect(227,154,1168,591,Color("080907"))
	rect(215,144,1168,591,PAPER)
	draw_texture_rect(page_texture,Rect2(215,144,1168,591),false,Color(.57,.46,.372,.18))
	draw_texture_rect(CLOCK_DETAIL,Rect2(249,178,522,522),false)
	tag("A5-401   /   TRÊN BẢNG",825,248,DUST)
	txt("02:14",819,348,72,INK,BOOK)
	line(825,384,1318,384,Color(DUST,.6),2.)
	paragraph("Kính nứt ngay số mười. Kim giây cứ nhích lên một cái rồi giật về.",825,442,482,24,INK,BOOK,1.36)
	if game.items.has("broken"):
		tag("CHIẾU NGHỈ THANG BỘ",825,570,STAMP)
		paragraph("Mà sao cái điện thoại dưới đó cũng chỉ mới 02:15?",825,626,475,24,INK,BOOK,1.36)
	close_note("Khép lại",823)

func inspect_pen():
	var pickup:bool=game.note_return=="play"
	var rise:=1. if game.settings.reduced or not pickup else smoothstep(0.,.82,anim)
	var stow:=smoothstep(2.33,2.7,anim) if pickup and not game.settings.reduced else 0.
	rect(0,0,1600,900,Color("030807bf"))
	draw_texture_rect(DESK,Rect2(187,185,1222,461),false,Color("8f725c"))
	rect(187,185,1222,461,Color("08080798"))
	tag("NGĂN BÀN GIỮA LỚP",189,145,GOLD)
	right("A5-401",1409,145,18,FOG,BOLD)
	var pivot:=Vector2(800,414+105*(1.-rise)+385*stow)
	var size_px:=Vector2(1124,281)*(.67+.33*rise-.44*stow)
	# Local canvas transform retains the correct aspect ratio on ultrawide displays.
	draw_set_transform(off+pivot*ratio,lerpf(.04,-.178,rise)+stow*.32,Vector2.ONE*ratio)
	draw_texture_rect(BALLPOINT,Rect2(-size_px*.5+Vector2(10,22),size_px),false,Color("0000008b"))
	draw_texture_rect(BALLPOINT,Rect2(-size_px*.5,size_px),false,Color("e0e5e5"))
	draw_set_transform(off,0.,Vector2.ONE*ratio)
	if pickup:
		if game.narration_time>0.:subtitle(game.narration,722)
	else:
		center("Bút bi dính máu",800,718,34,WHITE,BOOK)
		close_note("Cất vào túi",812)

func draw_note():
	if game.note_key=="wakeup":
		phone()
	elif game.note_key=="pen":
		inspect_pen()
	elif game.note_key=="schedule":
		timetable()
	elif game.note_key=="diagram":
		wiring_note()
	elif game.note_key=="clock_note":
		clock_note()
	elif game.note_key=="broken":
		cracked_phone()
		close_note("Cất vào túi" if game.note_return=="play" else "Khép lại",835)
	elif game.note_key=="fall_note":
		rect(308,141,984,574,PAPER)
		draw_texture_rect(page_texture,Rect2(308,141,984,574),false,Color(.57,.46,.372,.18))
		tag("SÂN SAU TÒA A5    ·    DƯỚI MƯA",381,226,DUST)
		txt("Sau cú rơi tầng bốn",379,326,53,INK,BOOK)
		line(381,355,1210,355,DUST,2.)
		paragraph("Nhảy từ cửa sổ tầng bốn xuống nền sân mà người không một vết xước. Dưới lưng có một vệt máu loãng bị nước mưa rửa trôi, góc áo mưa phía sau cũng thấm đỏ.",382,426,810,25,INK,BOOK,1.42)
		paragraph("Có tiếng chân trần giẫm nước đi sát ngay sau gáy mỗi khi mình bước đi.",382,584,810,27,STAMP,Type.HAND,1.34)
		close_note("Gấp lại",818)
	elif game.note_key=="copy_note":
		rect(308,141,984,574,PAPER)
		draw_texture_rect(page_texture,Rect2(308,141,984,574),false,Color(.57,.46,.372,.18))
		tag("A5-401    ·    LIÊN HAI",381,226,DUST)
		txt("Biên nhận trả bài",379,323,51,INK,BOOK)
		line(381,355,1210,355,DUST,2.)
		paragraph("Bài số 40. Trả tại bàn thu A5-401. Chữ ký của mình. Mặt sau có vết hằn của phiếu mượn loa giải bóng đá.",382,420,810,25,INK,BOOK,1.42)
		paragraph("F1. N. ký nhận. Phải soi từ mặt sau mới lần được ba đường dây.",382,565,812,33,STAMP,Type.HAND,1.32)
		close_note("Gấp lại",818)
	elif game.note_key=="ritual_note":
		rect(308,141,984,574,PAPER)
		draw_texture_rect(page_texture,Rect2(308,141,984,574),false,Color(.57,.46,.372,.18))
		tag("SÂN MÁI VÒM    ·    BỐN LÁ BÙA",381,226,DUST)
		txt("Lời dặn của thầy pháp",379,326,53,INK,BOOK)
		line(381,355,1210,355,DUST,2.)
		paragraph("Thầy bảo mình dán bùa lên dấu tay thầy. Son còn ướt. Thử dịch đèn xem dấu nào đứng yên.",382,426,810,25,INK,BOOK,1.42)
		paragraph("Qua vệt son thì an toàn. Nếu thầy ngã, nắm lấy tay thầy rồi đi lùi. Nhớ nhặt cả chiếc chuông.",382,556,810,27,STAMP,Type.HAND,1.34)
		close_note("Gấp lại",818)
	elif game.note_key=="papers":
		rect(308,141,984,574,PAPER)
		tag("A5-401    •    CA TỐI",381,226,DUST)
		txt("Phiếu bàn giao bài thi",379,326,53,INK,BOOK)
		line(381,355,1210,355,DUST,2.)
		txt("Machine Learning    ·    Giữa kỳ",382,424,27,INK)
		txt("Số bài thực nhận",382,498,27,INK)
		right("39",1201,499,44,STAMP,BOLD)
		line(381,542,1210,542,DUST,1.)
		txt("Lớp trực nhật nhớ kê lại ghế, trả máy chiếu.",382,607,29,DUST,Type.HAND)
		if game.memory.linked():txt("Một người có mặt mà không nộp bài.",382,665,31,STAMP,Type.HAND)
		close_note("Gấp lại",818)
	elif game.note_key=="register":
		rect(287,146,1038,591,Color("15120f"))
		rect(299,133,1001,588,PAPER)
		draw_texture_rect(page_texture,Rect2(299,133,1001,588),false,Color(.57,.46,.372,.18))
		tag("MACHINE LEARNING    A5-401",384,226,DUST)
		txt("Sổ điểm danh",377,334,64,INK,BOOK)
		line(381,371,1211,371,DUST,2.)
		var rows=[["Sĩ số","41"],["Có mặt","40/41"],["Vắng","1"]]
		if game.memory.seen.has("papers"):rows.append(["Bài đã nộp  ·  Đối chiếu phiếu bàn giao","39/41"])
		else:txt("Phiếu bàn giao kẹp trên xấp bài bên cạnh.",385,649,30,DUST,Type.HAND)
		for i in rows.size():
			var y=435+i*68
			txt(rows[i][0],385,y,25,INK,FONT)
			right(rows[i][1],1200,y,39,STAMP if i>=2 else INK,Type.HAND)
			line(382,y+17,1213,y+17,Color(DUST,.49))
		if game.note_return=="play" and game.narration_time>0.:subtitle(game.narration,776)
		close_note("Khép sổ",851)
	else:
		# Same incomplete handwriting that is physically on the desk in room 401.
		rect(195,193,1222,461,Color("070504"))
		draw_texture_rect(DESK,Rect2(187,185,1222,461),false,Color("eedbb7"))
		rect(187,185,1222,461,Color("eac89532"))
		draw_texture_rect(LAST_LINE,Rect2(218,207,1134,378),false)
		tag("DÃY GIỮA PHÒNG A5-401",189,145,GOLD)
		if game.note_return=="journal":
			if anim<game.audio.recall.stream.get_length()+.26:subtitle(Case.LINES.plea,722,WHITE,anim)
		elif game.narration_time>0.:subtitle(game.narration,722)
		if game.note_return=="play":right("Đã cất bút bi vào túi",1409,145,19,TEAL,BOLD)
		close_note("Rời bàn" if game.note_return=="play" else "Khép lại",812)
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
	var dest:Vector3=guide.outdoor_goal(game.world,game.stage)
	if game.ritual:dest=game.ritual.goal() if game.ritual.movable() else here
	var route: PackedVector2Array=guide.route_from(here,dest)
	var accent := TEAL if guide.pin>=0 else GOLD
	if route.size()>1:
		var points := project*route
		draw_polyline(points,Color("081112"),5.,true)
		draw_polyline(points,accent,2.5,true)
		draw_circle(points[-1],7.,accent,false,2.,true)
	for i in campus.PLACES.size():
		if not large and i in [0,3,5,9,10,13,17,18]:continue
		if not large and i==16 and (not game.ritual or game.ritual.mark<15):continue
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
	rect(-800,-800,3200,2500,Color("091112f9"))
	tag(game.location_title(),104,96,TEAL)
	txt("Sổ tay",98,195,74,WHITE,BOOK)
	line(104,233,689,233,Color(FOG,.28))
	tag("LÚC NÀY" if game.stage<15 else "GHI NHỚ",106,286,GOLD)
	var y=paragraph(game.goal_text(),104,335,590,28,WHITE,BOLD,1.32)
	paragraph(game.goal_tip(),105,y+12,565,20,FOG,FONT,1.42)
	var docs=[]
	if game.phone_seen or game.stage>=1:docs.append(["schedule","Lịch học tối 01/04"])
	if game.stage>=5:docs.append(["register","Sổ điểm danh"])
	if game.memory.seen.has("papers"):docs.append(["papers","Phiếu bàn giao · 39 bài"])
	if game.stage>=6:docs.append(["plea","Nét chữ trên bàn"])
	if game.memory.diagram_read:docs.append(["diagram","Sơ đồ dây tầng 4"])
	if game.stage>=8:docs.append(["clock_note","Đồng hồ trên bảng"])
	if game.stage>=9:docs.append(["broken","Màn hình điện thoại"])
	if game.ritual:
		if game.ritual.mark>=1 or game.ritual.phase not in ["ledge","fall"]:
			docs.append(["fall_note","Sau cú rơi tầng bốn"])
		if game.ritual.mark>=4:
			docs.append(["ritual_note","Lời dặn ở sân mái vòm"])
		if game.ritual.mark>=15:docs.push_front(["copy_note","Biên nhận trả bài"])
	if not docs.is_empty():
		tag("GHI CHÉP",106,484 if docs.size()>8 else 505,TEAL)
		for i in docs.size():
			var row=docs[i]
			var pitch:=28 if docs.size()>9 else 31 if docs.size()>7 else (37 if docs.size()>6 else (43 if docs.size()>5 else 48))
			var yy=(522 if docs.size()>8 else 548)+pitch*i
			var active=zone(row[0],100,yy-23,592,pitch-2)
			if active:
				rect(100,yy-23,590,pitch-3,Color("162324"))
				rect(100,yy-23,3,pitch-3,GOLD)
			txt("%02d"%(i+1),120,yy,16,GOLD if active else ASH,BOLD)
			txt(row[1],179,yy,22,WHITE if active else FOG,BOLD if active else FONT)
	line(746,78,746,767,Color(FOG,.22))
	var owned: Array=[]
	for id in ["torch","coat","pen","broken","hammer"]:
		if not game.items.has(id):continue
		if game.ritual:
			# Dropped torch during fall until picked back up; hammer was left behind at 4th-floor window.
			if id=="torch" and not game.ritual.carrying_torch():continue
			if id=="hammer" and game.ritual.phase!="ledge":continue
		owned.append(id)
	if game.ritual and game.ritual.active_seals_left()>0:
		owned.append("seal")
	if game.ritual and game.ritual.carbon and game.ritual.carbon.relay.active:
		owned.append_array(game.ritual.carbon.relay.inventory())
	tag("TÚI ĐỒ",806,96,TEAL)
	right("%d vật dụng"%owned.size(),1489,96,18,FOG,BOLD)
	if owned.is_empty():
		txt("Chưa có gì trong túi.",807,208,30,FOG,BOOK)
	else:
		if selected_item not in owned:selected_item=owned[-1]
		var compact:=owned.size()>6
		var tile_h:=84 if compact else 100
		var icon_px:=66 if compact else 80
		for idx in owned.size():
			var id: String=owned[idx]
			var info: Array=Case.ITEMS[id]
			var sub_line: String=info[1]
			if game.ritual and game.ritual.mark>=23:
				if id=="torch":sub_line="F   Bật, tắt"
				if id=="radio":sub_line="R   Gửi tiếng gõ"
			if id=="seal" and game.ritual:
				sub_line="Còn %d / 4 lá cần dán"%game.ritual.active_seals_left()
			var cx:=806+(idx%2)*350
			var cy:=132+(idx/2)*(91 if compact else 113)
			var action_id:="broken" if id=="broken" else ("pen" if id=="pen" else "item_"+id)
			var active:=zone(action_id,cx,cy,334,tile_h)
			if active:selected_item=id
			var chosen: bool=selected_item==id
			var accent: Color=GOLD if id in ["pen","broken","seal"] else TEAL
			panel(Rect2(cx,cy,334,tile_h),Color("152223") if chosen else Color("0d1819"),8,accent if active else Color(FOG,.22),2 if active else 1)
			if chosen:rect(cx+3,cy+14,3,tile_h-28,accent)
			draw_texture_rect(item_icons[id],Rect2(cx+12,cy+9,icon_px,icon_px),false)
			txt(info[0],cx+23+icon_px,cy+tile_h*.43,22,WHITE,BOOK)
			txt(sub_line,cx+24+icon_px,cy+tile_h*.74,16,FOG,FONT)
		var detail: Array=Case.ITEMS[selected_item].duplicate()
		if game.ritual and game.ritual.mark>=23:
			if selected_item=="radio":detail[3]="Máy phát để lại tiếng gõ ở chỗ mình vừa đứng. Chạy khỏi đó trước khi tiếng cuối vang lên."
			if selected_item=="ticket":detail[3]="Cả hai nửa vé đều ghi VÀO. Từ trong khe máy rơi ra một chiếc chìa khóa phòng mình."
		line(806,507,1490,507,Color(FOG,.27))
		draw_texture_rect(item_icons[selected_item],Rect2(808,546,160,160),false)
		tag(detail[2],990,552,GOLD)
		txt(detail[0],987,605,33,WHITE,BOOK)
		var observation: String=detail[3]
		if selected_item=="broken" and game.memory.seen.has("heel"):
			observation="02:15. Cái ốp quen quá. Gần đó có một cái gót giày gãy, hai cây đinh còn chìa ra."
		paragraph(observation,990,652,492,20,WHITE,FONT,1.4)
	line(104,788,1490,788,Color(FOG,.23))
	footer()
	var map_active:=zone("campus",1295,803,207,61)
	keycap("M",1340,843,44,TEAL if map_active else FOG)
	txt("Bản đồ",1402,843,21,WHITE if map_active else FOG,BOLD)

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
	rect(-off.x/ratio,-off.y/ratio,size.x/ratio,size.y/ratio,NIGHT)
	tag("SƠ ĐỒ TRƯỜNG",109,97,TEAL)
	var area:=Rect2(107,144,782,618)
	if game.stage==2 or (game.ritual and game.player.position.y<2.):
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

func wiring_note():
	rect(286,124,1046,640,Color("080e0d"))
	rect(276,114,1046,640,PAPER)
	draw_texture_rect(page_texture,Rect2(276,114,1046,640),false,Color(.6,.5,.4,.15))
	tag("TẦNG 4 KHU A5",345,193,DUST)
	txt("Sơ đồ dây hành lang",341,273,49,INK,BOOK)
	line(345,311,1248,311,Color(DUST,.54),2)
	draw_routes(358,364,1.76,INK)
	line(345,592,1248,592,Color(DUST,.54),2)
	paragraph("Ghi chú trực nhật     Trần dột xuống Q4. Đã kê thau hứng nước.",348,651,879,24,DUST,BOOK)
	close_note("Khép lại",829)

# The same crossed wires appear on the corridor plan and its journal copy.
func draw_routes(x: float,y: float,k: float,c: Color):
	for i in 2:
		var cy:=y+(18+66*i)*k
		txt(["II","III"][i],x,cy+8*k,roundi(20*k),c,BOLD)
		txt(["Đ4","Q4"][i],x+444*k,cy+8*k,roundi(20*k),c,BOLD)
		for xx in [x+74*k,x+412*k]:
			draw_circle(Vector2(xx,cy),5*k,c,false,2*k,true)
		line(x+80*k,cy,x+180*k,cy,c,2.3*k)
		line(x+306*k,cy,x+406*k,cy,c,2.3*k)
	line(x+180*k,y+84*k,x+306*k,y+18*k,c,2.3*k)
	line(x+180*k,y+18*k,x+234*k,y+46.3*k,c,2.3*k)
	line(x+252*k,y+55.7*k,x+306*k,y+84*k,c,2.3*k)

func switchboard():
	tag("TẦNG 4 KHU A5",115,116,GOLD)
	txt("Tủ điện hành lang",110,191,52,WHITE,BOOK)
	rect(119,240,567,509,Color("070b0a"))
	rect(110,231,567,509,PAPER)
	draw_texture_rect(page_texture,Rect2(110,231,567,509),false,Color(.63,.49,.35,.17))
	tag("PHIẾU BẢO TRÌ CA TỐI",151,292,STAMP)
	txt("Chỉ cấp điện cho đèn",149,343,30,INK,BOOK)
	line(151,369,631,369,DUST,1.4)
	for i in 3:
		var y:=415+i*44
		txt(["I","II, III","IV"][i],154,y,21,DUST,BOLD)
		txt(["Đèn phòng 401"," ","Ổ cắm cuối dãy"][i],254,y,21,INK)
	rect(254,437,288,28,Color("8863443a"))
	for i in 7:line(260+i*4,449+i*2,542-i*6,442+i*3,Color("71543c5b"),2.6)
	line(151,535,631,535,DUST,1.4)
	txt("Q4     Quạt trần",154,582,20,INK,BOLD)
	txt("Đ4     Đèn hành lang",154,622,20,INK,BOLD)
	paragraph("Ổ cắm cuối dãy bị ướt. Xem thêm ghi chú trực nhật ngoài hành lang.",154,675,466,19,STAMP,BOLD,1.3)
	panel(Rect2(721,231,769,330),Color("172220"),10,Color(FOG,.26),1)
	for i in 4:
		var x:=824+i*187
		var live: bool=game.toggles[i]
		var active:=zone("toggle"+str(i),x-78,246,156,298)
		center(["I","II","III","IV"][i],x,305,28,WHITE if active else FOG,BOLD)
		rect(x-42,335,84,125,Color("060e0d"))
		rect(x-42,335,84,125,GOLD if active else Color(FOG,.36),false,2.)
		var yy=348 if live else 409
		rect(x-54,yy+8,108,38,Color("060a09"))
		rect(x-54,yy,108,38,TEAL if live else Color("91463a"))
		for j in 4:line(x-32,yy+10+j*6,x+32,yy+10+j*6,Color(INK,.78),1.3)
		center("BẬT" if live else "TẮT",x,514,17,TEAL if live else FOG,BOLD)
	if game.memory.diagram_read:
		tag("SƠ ĐỒ ĐÃ GHI LẠI",736,614,TEAL)
		paragraph("Đã chép sơ đồ và ghi chú trực nhật vào sổ tay. Đóng tủ rồi nhấn Tab để xem lại.",736,655,472,20,FOG)
		var active:=zone("power",1252,634,233,89)
		panel(Rect2(1252,634,233,89),GOLD if active else Color("bb493b"),6)
		center("Cấp điện",1368,688,22,INK if active else WHITE,BOLD)
		right("1 – 4    Gạt cần        Enter    Cấp điện",1484,842,19,FOG)
	else:
		paragraph("Hai dòng nhòe hết rồi. Hình như có sơ đồ trên cột giữa hai cửa lớp 401.",737,622,704,22,WHITE,BOOK)
		var active:=zone("find_diagram",735,683,487,64)
		keycap("E",742,724,43,GOLD if active else TEAL)
		txt("Ra hành lang xem sơ đồ",809,724,22,WHITE if active else TEAL,BOLD)
	footer("Đóng tủ")

func final_page():
	var electric: bool=game.death_reason=="Tủ điện"
	tag(game.death_reason.to_upper(),119,211,RED)
	txt("Chập điện" if electric else "Nó bắt được tôi",109,343,74,WHITE,BOOK)
	var clue: String=game.goal_tip()
	if game.ritual and game.ritual.carbon:
		if game.ritual.carbon.relay.calling:
			clue=game.ritual.carbon.relay.calling.death_tip()
		elif game.ritual.carbon.relay.active:
			clue="Chạy tới khúc rẽ bên phải rồi men theo dãy loa. Nhấn R sau khi vượt qua một loa để kéo nó quay lại. Dành một lượt phát cho lúc ngắt nguồn."
		else:clue="Khi cả lớp ngẩng mặt lên, tắt đèn pin và đứng yên. Chờ họ cúi xuống viết rồi đi tiếp. Cậu vẫn có thể xoay đầu."
	if electric:
		clue="Mạch IV dẫn tới ổ cắm bị ướt." if game.toggles[3] else "Hai đường dây cắt nhau. Dò lại xem dây nào dẫn tới quạt Q4."
		if game.toggles[1] and game.toggles[3]:clue="Cả quạt lẫn ổ cắm đều bị ngấm nước. Chỉ bật hai mạch đèn."
	paragraph(clue,121,445,651,24,FOG)
	choice("checkpoint","Thử lại từ mốc đã lưu",123,626,650)
	choice("chapters","Chọn mốc",123,695,610)
	choice("title","Về màn hình chính",123,764,610)

func reticle(focus_key,label_text):
	if focus_key!="":
		draw_arc(Vector2(800,450),10,0,TAU,32,Color(WHITE,.91),1.76,true)
		draw_circle(Vector2(800,450),2.,WHITE)
		var caption: String = label_text
		var baseline:=624 if focus_key in ["pen","clock","register","broken","heel","diagram"] else 549
		var w: float = Type.CONDENSED.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x+104
		rect(800-w*.5,baseline-38,w,58,Color(.018,.029,.029,.85))
		keycap("E",816-w*.5,baseline,35,GOLD)
		txt(caption,867-w*.5,baseline-1,26,WHITE,Type.CONDENSED)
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
	elif game.items.has("torch") and (game.stage<3 and game.objective_time>0. or game.hint_time>0.):
		keycap("F",58,825,37,FOG)
		txt("ĐÈN PIN",110,823,14,FOG,wide)
	if not game.player.standing:txt("ĐANG CÚI",58,743,14,TEAL,wide)
	if game.hint_time<=0. and (game.objective_time<=0. or game.stage>=3):return
	keycap("H",1023,825,37,FOG)
	txt("GỢI Ý",1075,823,14,FOG,wide)
	keycap("M",1186,825,37,TEAL)
	txt("BẢN ĐỒ",1238,823,14,TEAL,wide)
	keycap("TAB",1383,825,63,FOG)
	txt("SỔ TAY",1460,823,14,FOG,wide)

func subtitle(text: String,y:=727,col:=WHITE,replay_time: float=-1.):
	if not game.settings.subtitles or text.is_empty():return
	var id:String="plea" if replay_time>=0. else game.spoken_id
	var whisper:bool=id in Case.FEMALE
	if id in Case.CUES:
		var elapsed:float=replay_time if replay_time>=0. else game.dialogue.duration-game.narration_time
		var stream:AudioStream=game.audio.streams["vo_"+id]
		text=Case.caption(id,elapsed,stream.get_length())
	if text.is_empty():return
	var face: Font=Type.HAND if whisper else FONT
	var size_px := 32 if whisper else 23
	var limit := 880 if OS.has_feature("mobile") else 1050
	var w:=face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x
	var tint:=Color("080e10e2")
	if w<=limit:
		panel(Rect2(776-w*.5,y-36,w+48,54),tint,9)
		center(text,800,y,size_px,Color("e1e8dd") if whisper else col,face)
	else:
		var block:=face.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,limit,size_px)
		panel(Rect2(776-limit*.5,y-block.y-7,limit+48,block.y+20),tint,9)
		draw_multiline_string(face,Vector2(800-limit*.5,y-block.y+23),text,HORIZONTAL_ALIGNMENT_CENTER,limit,size_px,-1,col)

func waypoint(goal: Array,clr: Color,danger: bool):
	if goal.size()>0:
		var m: Vector2 = (goal[0]-off)/ratio
		var d: float = goal[1]
		if d>1.19 or not goal[2]:
			var pin := Vector2(clampf(m.x,63,1537),clampf(m.y,218 if m.x<694 else 157,656))
			var alpha = .88 if danger else .72
			draw_circle(pin,6.,Color(clr,alpha),false,2.,true)
			draw_circle(pin,2.,Color(clr,alpha))
			center(str(roundi(d))+" m",pin.x,pin.y+29,15,Color(WHITE,.88),BOLD)

func hud():
	if game.ritual:
		game.ritual.draw_hud(self)
		return
	if game.director.inspect_time>0.:
		if game.narration_time>0.:subtitle(game.narration)
		return
	var chase: bool=game.stage in [13,14]
	var hint: bool=game.hint_time>0.
	# Do not stamp directions or a save toast over a clue the player can miss.
	if not chase and not hint and game.director.close_listening(game):
		if game.narration_time>0.:subtitle(game.narration)
		return
	var automatic: bool=game.settings.assist and game.stalled>28. and fmod(game.stalled-28.,42.)<6.5 and not chase
	var walking: bool=game.stage in [2,3,8] and game.settings.assist
	var guided: bool=game.settings.assist and (walking or (game.stage<4 and game.objective_time>0.) or (chase and game.progress_clock>3.5))
	if game.stage<15 and (hint or automatic or game.objective_time>0. or chase) and game.resting<=0. and game.strike<=0.:
		rect(56,57,3,56,RED if chase else GOLD)
		txt(game.location_title(),79,72,14,FOG,wide)
		objective(self,game.goal_text())
		if hint or automatic:
			paragraph(game.goal_tip(),78,154,626,26,GOLD,Type.HAND,1.18)
	if game.stage==15:
		if hint or (game.progress_clock>3.7 and game.progress_clock<10.):
			panel(Rect2(1102,783,438,72),Color("081012cb"),9)
			keycap("TAB",1122,828,64,TEAL)
			txt("Sổ tay",1202,829,19,WHITE)
			keycap("ESC",1312,828,60,TEAL)
			txt("Tạm dừng",1388,829,19,WHITE)
		if game.narration_time>0.:subtitle(game.narration)
		return
	if game.save_clock>0:
		right("ĐÃ LƯU",1538,76,14,Color(TEAL,minf(1.,game.save_clock*1.4)),wide)
	if game.resting<=0. and game.strike<=0.:
		reticle(game.nearest,game.prompt())
		if guided or hint or automatic:waypoint(game.marker(),RED if chase else GOLD,chase)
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
		"chapters": chapters()
		"confirm": message_card()
		"help": controls()
		"credits": credits()
		"settings","sound": options()
		"journal": journal()
		"atlas": atlas()
		"note": draw_note()
		"switch": switchboard()
		"death": final_page()
		"play": hud()
		"wake":
			if game.narration_time>0.:subtitle(game.narration)
	if game.mode=="catch" and game.narration_time>0.:subtitle(game.narration)
	if game.mode=="lift":
		if game.lift.phase==game.lift.Phase.SELECT:
			panel(Rect2(589,785,422,59),NIGHT,8)
			keycap("1",615,823,43,GOLD)
			txt("Tầng trệt    ·    Bấm nút",682,823,22,WHITE)
		if game.narration_time>0.:subtitle(game.narration)
	if game.toast_time>0. and game.mode!="boot":
		var wd=BOLD.get_string_size(game.toast,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+52
		var sy=55 if game.mode!="play" else 222
		panel(Rect2(800-wd*.5,sy,wd,52),Color("0d1718ee"),8,Color(GOLD,.34),1)
		center(game.toast,800,sy+34,20,GOLD,BOLD)
	if game.show_fps:
		right("%d FPS   ·   %s   ·   %s"%[Engine.get_frames_per_second(),game.gpu_name,game.render_info()],1572,29,16,TEAL,BOLD)
