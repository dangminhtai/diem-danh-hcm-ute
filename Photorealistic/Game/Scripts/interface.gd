extends Control
# All layouts share a 1600 x 900 logical canvas. Drawing in one layer keeps text crisp above 3D scaling.
const Type = preload("res://Scripts/finishes.gd")
const Story = preload("res://Scripts/story.gd")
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
var tint := Color.WHITE
var page_texture: Texture2D
var source_texture: Texture2D
var film: ShaderMaterial
var menu_scroll := 0.
var anim := 0.
var note_in_book := false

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

func update_fx(dt: float) -> void:
	time += dt
	anim += dt
	pulse = .5+.5*sin(time*3.72)
	var m: String = game.library.mode if game.library else game.mode
	if film:
		film.set_shader_parameter("fear",game.stress)
		film.set_shader_parameter("shock",game.shock)
		film.set_shader_parameter("menu",1. if m in ["title","pause","death"] else 0.)
		film.set_shader_parameter("quiet",1. if m in ["note","settings","help","credits","journal","keypad","switch","choice","confirm","map","paper","sign","audit"] else 0.)
		film.set_shader_parameter("hidden",1. if game.player.hidden and m=="play" else 0.)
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

func splash():
	rect(-600,-600,3000,2400,Color("060a0b"))
	tally(779,365,1.42)
	center("ĐIỂM DANH",800,481,44,WHITE,title_font)
	center("Đang mở hồ sơ…",800,552,19,FOG,FONT)

func logo(x,y):
	tally(x+7,y-20,.81)
	tag("HCM-UTE   /   CA TRỰC ĐÊM",x+60,y,WHITE)
	txt("ĐIỂM",x-5,y+170,135,WHITE,title_font)
	txt("DANH",x-4,y+310,145,WHITE,title_font)
	var rng := RandomNumberGenerator.new()
	rng.seed = 202617
	for i in range(10):
		var v = rng.randf_range(-4.5,5.5)
		line(x-14+rng.randf_range(-15,90),y+284+v,x+403+rng.randf_range(-60,20),y+239+v*.68,Color(RED,.64),rng.randf_range(.5,2.9))
	for i in range(147):
		var u := rng.randf_range(-12,397)
		var v := rng.randfn(0.,7.6)
		draw_circle(Vector2(x+u,y+284+v-u*.107),rng.randf_range(.4,1.77),Color(RED,.79))

func title_screen():
	logo(125,134)
	var y := 552
	if game.can_continue:
		choice("continue","Tiếp tục",126,y)
		y+=52
	choice("new","Ca trực mới",126,y)
	choice("help","Cách chơi",126,y+52)
	choice("settings","Thiết lập",126,y+104)
	choice("quit","Thoát",126,y+156)
	right("02 : 17",1491,794,40,Color(WHITE,.72),title_font)
	right("01  VÕ VĂN NGÂN",1493,829,14,FOG,wide)
	txt("Có tiếng động đột ngột và ánh sáng nhấp nháy.",128,844,17,Color(FOG,.91))
	if game.endings.size()>0:
		right("%d / 3  HỒ SƠ A11"%game.endings.size(),1493,87,14,FOG,wide)

static func pause_heading(ui,area,goal):
	ui.txt("CA TRỰC   /   "+area,121,167,17,RED,BOLD)
	ui.txt("Tạm dừng",112,291,85,WHITE,BOOK)
	ui.txt(goal,122,352,25,FOG)

func paused():
	var room = game.library
	if room:pause_heading(self,room.AREAS[room.region].to_upper(),room.rules.goal())
	else:pause_heading(self,location_name(),game.goal_text())
	choice("resume","Chơi tiếp",125,458)
	choice("journal","Sổ tay",125,517)
	choice("help","Cách chơi",125,576)
	choice("settings","Thiết lập",125,635)
	choice("checkpoint","Tải mốc đã lưu",125,694)
	choice("title","Về màn hình chính",125,753)
	if room:choice("map","Bản đồ",125,812)
	right("Tự lưu khi hoàn thành mục tiêu",1479,828,18,FOG)

func message_card():
	rect(344,284,912,341,Color("0b1111"))
	rect(344,284,5,341,RED)
	tag("GHI ĐÈ TIẾN ĐỘ",403,352,RED)
	txt("Bắt đầu một ca mới?",401,427,45,WHITE,BOOK)
	txt("Mốc hiện tại sẽ bị thay thế. Các hồ sơ A11 đã mở vẫn được giữ.",403,483,22,FOG)
	choice("back","Quay lại",408,572,288,true)
	choice("start","Bắt đầu",894,572,268,true)

func controls():
	tag("HƯỚNG DẪN    /    HCM-UTE",108,103,RED)
	txt("Cách chơi",101,202,71,WHITE,BOOK)
	var rows = [["W A S D","Di chuyển"],["CHUỘT","Nhìn xung quanh"],["SHIFT","Giữ để chạy"],["CTRL / C","Giữ để cúi, giảm tiếng bước chân"],["E","Tương tác, vào và ra khỏi tủ"],["F","Bật hoặc tắt đèn pin"],["R","Chớp đèn vào mặt thực thể"],["TAB / J","Sổ tay và sơ đồ phòng"],["M","Bản đồ và chỉ đường ngoài trời"],["ESC","Tạm dừng hoặc quay lại"]]
	if game.library:
		for row in rows:
			if row[0] in ["M","BẢN ĐỒ"]:row[1]="Đường đi và hỗ trợ giữ chốt"
			if row[0] in ["E","DÙNG"]:row[1]="Dùng đồ vật hoặc mở cửa"
			if row[0] in ["TAB / J","SỔ TAY"]:row[1]="Phiếu trả phòng, gợi ý và lời đã nghe"
	for i in range(rows.size()):
		var y := 273+i*50
		keycap(rows[i][0],110,y,121)
		txt(rows[i][1],264,y,22,WHITE)
	line(786,243,786,738,Color(FOG,.37))
	if game.library:
		tag("THƯ VIỆN    /    KHU A",855,280,GOLD)
		var tip := "Chọn Gợi ý trong Sổ tay. Khi xếp ghế, chạm Hoàn tác để lùi một bước." if game.library.mobile else "Nhấn H để xin gợi ý, Q để hoàn tác khi xếp ghế. Mở sổ tay để đọc lại lời đã nghe."
		var end_y = paragraph(tip,855,341,615,24)
		end_y = paragraph("Trong phòng cách âm, nhìn bàn tay bên kia kính. Bản đồ có tùy chọn giữ chốt nếu em cần thêm thời gian.",855,end_y+30,615,24)
		paragraph("Khi nghe ba tiếng gõ, chạy về khe trả chìa cạnh cửa ra. Chớp đèn để giữ khoảng cách.",855,end_y+30,615,23,FOG)
		footer()
		return
	tag("KHI LOA GỌI TÊN",855,280,GOLD)
	var y = paragraph("Nó lần theo tiếng chạy và ánh đèn. Muốn cắt đuôi, hãy vòng qua cửa còn lại của lớp học, tắt đèn rồi núp vào tủ sắt.",855,341,619,24)
	y = paragraph("Nếu bị dồn, nhìn thẳng vào nó và bấm R. Đèn chớp cần 15 giây để nạp lại. Khi chuông cuối vang lên, tủ không còn an toàn.",855,y+31,605,24)
	paragraph("Nhấn H để xem gợi ý. Sổ tay lưu các nhãn băng. Khi đọc hoặc giải đố, thời gian trong game tạm dừng.",855,y+31,605,23,FOG)
	footer()
	var info := zone("credits",608,800,384,72)
	center("Giới thiệu và nguồn",800,842,20,WHITE if info else FOG,BOLD)
	if info:line(690,854,910,854,RED,2.)
	right("F11    Toàn màn hình",1488,843,19,FOG)

func credits():
	tag("HCM-UTE    /    CA TRỰC ĐÊM",108,110,RED)
	txt("Điểm Danh",101,218,76,WHITE,BOOK)
	right("PHOTOREALISTIC     /     " + str(ProjectSettings.get_setting("application/config/version")),1481,202,17,FOG,wide)
	line(108,261,1486,261,Color(FOG,.41))
	tag("CÂU CHUYỆN",110,333,GOLD)
	paragraph("Một ca trực tại trường vào lúc 02:17. Một cái tên lạ xuất hiện ở cuối sổ điểm danh. Mỗi lần loa gọi, hành lang lại có thêm một người.",110,397,620,25,WHITE,BOOK,1.52)
	paragraph("Nhân vật, sự kiện và cách bố trí phòng trong game đều là hư cấu. Công trình được dựng lại từ bộ mô hình HCM-UTE của dự án.",110,594,609,22,FOG)
	line(785,316,785,739,Color(FOG,.37))
	tag("HÌNH ẢNH VÀ ÂM THANH",855,333,GOLD)
	paragraph("Godot Engine 4.8 · giấy phép MIT. Các vật liệu và đạo cụ bổ sung từ Poly Haven được phát hành theo CC0.",855,393,608,22,WHITE)
	paragraph("Phông chữ Be Vietnam Pro, Literata và Oswald. Nhạc nền, tiếng mưa và hiệu ứng gốc được tạo bằng Sound, phối cùng âm thanh tổng hợp.",855,541,609,22,FOG)
	txt("godotengine.org/license",855,727,19,TEAL,BOLD)
	footer("Cách chơi")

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
	if game.library:rows.insert(3,["voice","Âm lượng thoại","%d %%"%game.library.record.volume])
	for i in range(rows.size()):
		var y := 300+i*(55 if rows.size()>8 else 58)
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

func draw_note():
	var key: String = game.note_key
	var page: Array = Story.page(key,str(game.tapes.get(key,"")))
	if page.size()<5:return
	var yoff = 13.*maxf(0.,1.-anim*6.)
	var x = 366
	var y = 93+yoff
	rect(x+14,y+17,871,681,Color(.0,.0,.0,.47))
	rect(x,y,868,674,PAPER)
	draw_texture_rect(page_texture,Rect2(x,y,868,674),false,Color(1,1,1,.22))
	rect(x+14,y+14,840,646,Color(DUST,.42),false,1.)
	line(x+73,y+68,x+792,y+68,Color(DUST,.72),1.35)
	txt(page[0],x+73,y+53,16,STAMP,BOLD)
	right("A11",x+790,y+53,16,DUST,wide)
	txt(page[1],x+70,y+157,44,INK,BOOK)
	var y1=paragraph(page[2],x+73,y+229,718,24,INK,FONT,1.54)
	paragraph(page[3],x+73,y1+37,714,24,INK,FONT,1.54)
	line(x+73,y+523,x+790,y+523,Color(DUST,.58))
	paragraph(page[4],x+73,y+575,701,24,STAMP,BOLD)
	tally(x+756,y+606,.82,STAMP)
	if Story.TAPES.has(key):
		var played:=minf(1.,anim/6.123)
		rect(x+73,y+481,711,3,Color(DUST,.41))
		rect(x+73,y+481,711*played,3,STAMP)
		txt("ĐANG PHÁT" if played<1. else "HẾT BĂNG",x+73,y+463,14,STAMP,wide)
		right("0:0"+str(floori(played*6.))+"   /   0:06",x+786,y+463,15,INK,BOLD)
	zone("read",x-70,y-61,1008,839)
	center("E   /   ENTER      Khép lại",800,833,20,WHITE,BOLD)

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
	if large:
		for name_pos in [["A2",-41,13],["A3",-41,-11],["A4",40,13],["A5",40,-11],
				["B",5,-239],["E0",-234,80],["E3",-174,60],["Vòm",49,-55],
				["Việt Đức",110,-66],["Maker",172,-79],["In",-231,-8],["Hàn",-266,12],
				["Siêu thị",-104,15],["L",-247,147],["Tennis",-279,77]]:
			var c: Vector2=project*Vector2(name_pos[1],name_pos[2])
			center(name_pos[0],c.x,c.y+5,14,FOG,BOLD)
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
	if large:
		txt("01   /   VÕ VĂN NGÂN",area.position.x+32,area.position.y+54,15,FOG,wide)
		txt("Cơ sở chính",area.position.x+29,area.position.y+108,38,WHITE,BOOK)
		var x := area.position.x+32
		var y := area.position.y+145
		line(x,y,x+k*50,y,TEAL,2.)
		line(x,y-4,x,y+4,TEAL,2.)
		line(x+k*50,y-4,x+k*50,y+4,TEAL,2.)
		txt("50 m",x+k*50+10,y+5,14,TEAL)
		txt("© OpenStreetMap contributors · ODbL",x,y+32,13,FOG)

func atlas() -> void:
	var places = game.world.campus.PLACES
	rect(0,0,1600,900,Color("0b1213"))
	txt("TRƯỜNG ĐẠI HỌC CÔNG NGHỆ KỸ THUẬT TP. HỒ CHÍ MINH",78,69,19,TEAL,BOLD)
	right("CA TRỰC    /    02 : 18" if game.follow!="" else "CA TRỰC    /    02 : 17",1515,68,16,RED,wide)
	campus_plan(Rect2(78,101,869,692),true)
	var locked: bool = game.stage==8
	tag("LỐI THOÁT" if locked else "CHỌN ĐIỂM ĐẾN",995,123,GOLD)
	for i in range(-1,places.size()):
		var y := 157+(i+1)*31
		var hover_row := zone("place_"+str(i),986,y-22,533,31) if not locked or i<0 else false
		var chosen: bool=game.guide.pin==i
		if hover_row:rect(986,y-22,533,31,Color(TEAL,.13))
		var tone := GOLD if i<0 else (TEAL if chosen or hover_row else FOG)
		if chosen:rect(986,y-19,3,25,tone)
		var name_text: String=game.goal_text() if i<0 else places[i][0]
		txt(name_text,1002,y,18,tone,BOLD if hover_row or chosen else FONT)
		if i<0:right("MỤC TIÊU",1508,y,13,GOLD,BOLD)
		else:
			var p: Vector3=game.player.position
			var metres := Vector2(p.x,p.z).distance_to(places[i][2])
			right("%d m"%roundi(metres),1508,y,16,tone)
	draw_circle(Vector2(87,838),6,RED)
	txt("Bạn đang ở đây",106,845,17,WHITE)
	line(290,838,324,838,GOLD if game.guide.pin<0 else TEAL,3.)
	txt("Đường đi",338,845,17,WHITE)
	right("M    Đóng bản đồ" if locked else "↑ ↓    Chọn     /     Enter    Dẫn đường     /     M    Đóng",1516,845,17,FOG,BOLD)

func location_name() -> String:
	if not game.world.outdoor:return "DÃY A11" if game.echo.step!="" else Story.LOCATIONS[game.stage]
	var p: Vector3=game.player.position
	if absf(p.x)<22. and p.z>20. and p.z<99.:return "SÂN TRƯỚC"
	if p.x< -210. and p.z<89.:return "KHU E  /  XƯỞNG THỰC HÀNH"
	if absf(p.x)<68. and absf(p.z)<32. and absf(p.x)>20.:
		if p.x<0.:return "GIẢNG ĐƯỜNG A2 – A3"
		return "GIẢNG ĐƯỜNG A4 – A5"
	if p.x>78. and p.z< -125. and p.z> -254.:return "KHU F  /  XƯỞNG THỰC HÀNH"
	if absf(p.x)<30. and p.z< -198. and p.z> -273.:return "KHU B  /  GIẢNG ĐƯỜNG"
	var campus = game.world.campus
	return campus.PLACES[campus.nearest(Vector2(p.x,p.z))][0].to_upper()

func journal():
	tag("CA TRỰC    /    02 : 18" if game.follow!="" else "CA TRỰC    /    02 : 17",116,96,RED)
	txt("Sổ tay",109,173,62,WHITE,BOOK)
	var here: Vector3 = game.player.position
	var outside: bool = game.world.outdoor
	var active_rooms = [game.echo.target()] if game.echo.step!="" else Story.targets(game.stage,game.tapes)
	rect(116,221,594,506,Color("142020"))
	rect(116,221,594,506,Color(ASH,.73),false)
	if not outside:
		for i in range(4):
			for side in range(2):
				var no := 107-i*2+side
				var x := 138+side*322
				var y := 240+i*108
				var inside := absf(here.z-(-15.+10.*i))<=5. and (here.x>2.23 if side else here.x< -2.23)
				var wanted := false
				for target in active_rooms:
					if target.ends_with(str(no)) or {"register":101,"panel":104,"keypad":107,"deck":107}.get(target)==no:
						wanted=true
				rect(x,y,229,92,Color(GOLD,.136) if wanted else Color(WHITE,.037))
				rect(x,y,229,92,GOLD if wanted else Color(ASH,.38),false,1.45)
				txt(str(no),x+15,y+36,24,GOLD if wanted else WHITE,BOLD)
				txt(Story.ROOMS[no],x+15,y+69,18,WHITE)
				if inside:draw_circle(Vector2(x+191,y+34),7,RED)
		line(413,244,413,674,Color(ASH,.47),2.)
		if absf(here.x)<=2.23:
			draw_circle(Vector2(413,clampf(464.+here.z*10.2,238.,665.)),7,RED)
		for i in range(4):
			var x = 437 if i%2==0 else 376
			rect(x,278+i*108,11,27,TEAL)
		center("THANG MÁY",413,706,15,GOLD if game.stage==7 or game.echo.step=="lift" else FOG,wide)
	else:
		campus_plan(Rect2(116,221,594,506),false)
		var selected := zone("campus",116,221,594,566)
		right("M   /   Mở bản đồ lớn",710,772,17,TEAL if selected else WHITE,BOLD)
	draw_circle(Vector2(129,765),6,RED)
	txt("Vị trí của bạn",148,772,17,WHITE)
	if not outside:
		rect(341,757,9,17,TEAL)
		txt("Tủ sắt",364,772,17,WHITE)
	tag("MỤC TIÊU",785,152,GOLD)
	paragraph(game.goal_text(),784,205,678,31,WHITE,BOLD)
	paragraph(game.goal_tip(),785,285,689,21,FOG)
	line(785,384,1454,384,Color(FOG,.35))
	tag("NHÃN BĂNG  /  PHÒNG TĂNG DẦN",785,425,WHITE)
	if not game.tapes.is_empty():right("Chọn để nghe lại",1452,425,17,TEAL)
	for i in range(3):
		var key: String = Story.ORDER[i]
		var x := 786+220*i
		var owned = game.tapes.has(key)
		var active = zone("doc_"+key,x-5,438,209,73) if owned else false
		if active:rect(x-6,441,211,69,Color(WHITE,.08))
		if owned:
			var tri:=PackedVector2Array([Vector2(x+171,464),Vector2(x+185,473),Vector2(x+171,482)])
			draw_colored_polygon(tri,RED if active else TEAL)
		txt(key.right(3),x,487,21,WHITE if owned else FOG,FONT)
		txt("—",x+68,486,19,ASH)
		txt(game.tapes.get(key,"?"),x+116,490,34,GOLD if owned else ASH,BOLD)
	line(785,525,1454,525,Color(FOG,.35))
	tag("HỒ SƠ   %d / 3"%game.docs.size(),785,572,WHITE)
	for i in range(3):
		var key: String = Story.DOCS[i]
		var owned = game.docs.has(key)
		var y := 623+i*44
		var active = zone("doc_"+key,783,y-29,651,41) if owned else false
		txt(key.right(3),785,y,19,TEAL if owned else ASH,BOLD)
		txt(Story.NOTES[key][1] if owned else "Chưa tìm thấy",855,y,21,WHITE if owned else ASH)
		if owned:right("Đọc lại  →",1448,y,18,RED if active else FOG)
	footer("Khép sổ")
	right("TAB    /    J",1491,844,16,FOG,wide)

func switchboard():
	tag("PHÒNG 104      /      ĐIỆN TỔNG",366,156,GOLD)
	txt("Cầu dao dãy A11",359,242,58,WHITE,BOOK)
	rect(359,287,882,363,Color("151e1c"))
	draw_texture_rect(source_texture,Rect2(359,287,882,363),false,Color(.48,.56,.49,.34))
	rect(359,287,882,363,Color(FOG,.55),false,1.4)
	for i in range(4):
		var x := 500+i*200
		var live = game.toggles[i]
		var active := zone("toggle"+str(i),x-88,302,175,332)
		center(["I","II","III","IV"][i],x,361,29,WHITE if active else FOG,BOLD)
		rect(x-46,390,92,143,Color("080c0b"))
		rect(x-46,390,92,143,GOLD if active else Color(FOG,.5),false,1.6)
		var yy = 406 if live else 473
		rect(x-57,yy+8,114,40,Color("060b0a"))
		rect(x-57,yy,114,40,TEAL if live else Color("8d4237"))
		for j in range(4):
			line(x-36,yy+11+j*6,x+36,yy+11+j*6,Color(INK,.77),1.3)
		center("BẬT" if live else "TẮT",x,593,17,TEAL if live else FOG,wide)
	center("Ghi chú ở bìa sổ    /    Lẻ bật, chẵn tắt",800,703,23,WHITE,FONT)
	center("1 – 4    Gạt từng cần           ENTER    Cấp điện",800,755,19,FOG)
	var selected := zone("power",1057,798,269,67)
	rect(1057,798,269,67,RED if selected else Color("9d3b31"))
	center("CẤP ĐIỆN",1191,838,18,WHITE,wide)
	footer()

func keypad():
	tag("KHÓA ĐIỆN TỬ      /      107",304,219,RED)
	txt("Phòng phát thanh",300,298,50,WHITE,BOOK)
	paragraph("Nhập chữ số trên ba cuộn băng theo thứ tự phòng từ nhỏ đến lớn.",305,371,479,23,FOG)
	for i in range(3):
		var key: String = Story.ORDER[i]
		txt("PHÒNG  "+key.right(3),307,492+58*i,19,FOG,wide)
		line(526,484+58*i,633,484+58*i,Color(ASH,.51))
		right(game.tapes.get(key,"?"),711,494+58*i,30,GOLD,BOLD)
	rect(882,131,420,627,Color("141d1c"))
	rect(914,161,356,103,Color("040b09"))
	for i in range(3):
		center(game.pin[i] if game.pin.length()>i else "–",1002+85*i,234,56,TEAL,title_font)
	var keys = ["1","2","3","4","5","6","7","8","9","XÓA","0","MỞ"]
	for i in range(keys.size()):
		var x := 916+(i%3)*122
		var y := 291+int(i/3.)*111
		var active := zone("pad"+keys[i],x,y,109,94)
		rect(x,y,109,94,Color("354442") if not active else Color("71513c"))
		rect(x,y,109,94,GOLD if active else Color(FOG,.26),false,1.22)
		center(keys[i],x+54,y+58,30 if keys[i].length()==1 else 20,WHITE if i!=11 else TEAL,BOLD)
	footer()
	right("0 – 9    Nhập mã      /      ENTER    Mở khóa",1472,843,18,FOG)

func deck():
	tag("PHÒNG 107   /   ĐANG PHÁT",303,171,RED)
	txt("Đến tên bạn.",295,284,75,WHITE,BOOK)
	paragraph("Hai cuộn băng dừng lại. Trong khoảng lặng giữa hai tiếng thở, tôi nghe thấy giọng mình gọi tên mình.",304,372,933,26,WHITE,BOOK)
	line(304,455,1279,455,Color(ASH,.44))
	choice("answer","Trả lời “Có mặt”",305,537,853)
	choice("erase","Xóa bản ghi và bỏ chạy",305,611,853)
	if game.docs.size()==3:
		choice("restore","Viết lại tên Linh rồi xóa bản ghi",305,685,953)
	else:
		txt("Nhãn trắng còn bỏ trống.    Hồ sơ  %d / 3"%game.docs.size(),306,683,23,ASH)
	footer("Chưa quyết định")

func final_page():
	var area := "THƯ VIỆN" if game.library else ("SÂN TRƯỚC" if game.stage==8 else "A11")
	tag(area+"    /    MẤT TÍN HIỆU",119,224,RED)
	txt("Đã bị gọi tên",111,354,76,WHITE,BOOK)
	var tip:="Hãy dùng R khi nó ở ngay trước mặt. Cắt tầm nhìn rồi trốn vào tủ trước khi nó đến sát."
	if game.stage>=7:tip="Giữ Shift để chạy. Khi nó áp sát, quay lại và chớp đèn bằng R. "+("Rẽ phải cuối sân để ra cổng." if game.stage==8 else "Tủ đã khóa. Chạy về thang máy.")
	if game.library:tip="Vòng qua kệ sách bên phải, trả chìa cạnh cửa chính và chạy ra sân. Chớp đèn khi nó đến gần."
	paragraph(tip,121,440,641,24,FOG)
	choice("checkpoint","Thử lại từ mốc đã lưu",123,626,643)
	choice("title","Về màn hình chính",123,694,580)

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
	if game.library or (game.stage>=3 and game.echo.step!="silence"):
		var f=game.player.charge
		var col=TEAL if f>=1. else FOG
		keycap("R",58,825,37,col)
		txt("CHỚP ĐÈN" if f>=1. else "NẠP   %d s"%ceili((1.-f)*15.),109,823,14,col,wide)
		rect(109,839,134,2,Color(WHITE,.19))
		rect(109,839,134*f,2,col)
	else:
		keycap("F",58,825,37,FOG)
		txt("ĐÈN PIN",110,823,14,FOG,wide)
	if not game.player.standing:
		txt("ĐANG CÚI",58,743,14,TEAL,wide)
	if game.library or game.world.outdoor:
		keycap("M",1186,825,37,TEAL)
		txt("BẢN ĐỒ",1238,823,14,TEAL,wide)
	keycap("H",1023,825,37,FOG)
	txt("GỢI Ý",1075,823,14,FOG,wide)
	keycap("TAB",1383,825,63,FOG)
	txt("SỔ TAY",1460,823,14,FOG,wide)

func hud():
	if game.player.hidden:
		center("ĐANG ẨN NẤP",800,83,16,TEAL,wide)
		center("E     Rời khỏi tủ",800,805,22,WHITE,BOLD)
		return
	if game.objective_time>0. or game.settings.assist or game.guide.pin>=0 or game.echo.step=="silence" or game.stage>=7:
		var text: String = game.goal_text()
		if game.guide.pin>=0:text="Đến "+game.world.campus.PLACES[game.guide.pin][0]
		if game.stage==4:text+="   %d / 3"%game.tapes.size()
		goal_banner(location_name(),text,game.stage>=7)
		if game.guide.pin<0 and (game.hint_time>0 or (game.settings.assist and game.progress_clock>38. and game.stage<7)):
			paragraph(game.goal_tip(),78,154,624,19,GOLD,BOLD)
	if game.save_clock>0:
		right("ĐÃ LƯU",1538,76,14,Color(TEAL,minf(1.,game.save_clock*1.4)),wide)
	reticle(game.nearest,game.prompt())
	if (game.settings.assist or game.hint_time>0 or game.guide.pin>=0) and not game.player.hidden:
		waypoint(game.marker(),TEAL if game.guide.pin>=0 else (GOLD if game.stage<7 else RED),game.stage>=7)
	shortcuts()
	if game.enemy and game.enemy.hunting and game.enemy.hurt<=0.:
		center("CHẠY",800,84,17,RED,wide)
	var radio=game.relay
	var speaking: bool=radio!=null and radio.sub_left>0
	if game.narration_time>0.:subtitle(game.narration,627 if speaking else 727)
	if speaking:spatial_subtitle(radio)

func spatial_subtitle(room):
	var direction: String=room.direction(room.source)
	subtitle((direction+"   /   " if direction!="" else "")+room.subtitle)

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

func goal_banner(area: String,text: String,danger: bool):
	rect(56,57,3,56,RED if danger else Color(GOLD,.77))
	txt(area+("    /    02:18" if game.follow!="" else "    /    02:17"),79,72,14,FOG,wide)
	objective(self,text)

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

func library_hud(room):
	if room.ending>=0:
		if room.sub_left<=0:subtitle("Một ô cửa còn sáng.")
	else:
		var danger: bool=room.pursuit>=0
		if game.settings.assist or room.rules.forced>0 or room.rules.idle<7.6 or danger:
			goal_banner(room.AREAS[room.region].to_upper(),room.rules.goal(),danger)
		if game.settings.assist or room.rules.forced>0:
			var hint: String=room.rules.hint()
			if hint!="":paragraph(hint,78,154,624,19,GOLD,BOLD)
			if room.focus_id=="" or room.focus_id!=room.rules.target():
				waypoint(game.project_marker(room.breadcrumb,true),RED if danger else GOLD,danger)
		if danger:center("CHẠY" if room.pursuit==0 else "BA TIẾNG GÕ",800,84,17,RED,wide)
		if room.seconds>0:subtitle(room.message,627 if room.sub_left>0 else 727)
	if room.sub_left>0:spatial_subtitle(room)
	if room.record.error:center("Không ghi được tiến độ.",875,20,RED,BOLD)

func _draw():
	if not game:return
	ratio = minf(size.x/1600.,size.y/900.)
	off = (size-Vector2(1600,900)*ratio)*.5
	draw_set_transform(off,0.,Vector2.ONE*ratio)
	targets.clear()
	if game.library:
		var room=game.library
		match room.mode:
			"pause":paused()
			"settings":options()
			"help":controls()
			"death":final_page()
			"play":
				library_hud(room)
				if room.ending<0 and room.site:
					reticle(room.focus_id,room.prompt())
					shortcuts()
		return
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
		"keypad": keypad()
		"choice": deck()
		"death": final_page()
		"play": hud()
		"transition":
			if game.ride.time>.7 and not game.ride.skip:
				if game.ride.entering:
					tag("THANG MÁY    /    A1",88,807,FOG)
					txt("02 : 18" if game.follow!="" else "02 : 17",88,844,19,WHITE,BOLD)
				right("E     Bỏ qua",1517,839,17,FOG,BOLD)
	if game.toast_time>0. and game.mode not in ["transition","boot"]:
		var wd=FONT.get_string_size(game.toast,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+54
		rect(800-wd*.5,59,wd,55,Color(.024,.033,.035,.96))
		center(game.toast,800,95,21,GOLD,BOLD)
	if game.show_fps:
		right(str(Engine.get_frames_per_second())+" FPS",1572,29,16,TEAL,BOLD)
