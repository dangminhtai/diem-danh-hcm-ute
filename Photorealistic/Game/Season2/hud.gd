extends Control
const Classic=preload("res://Scripts/interface.gd")
const F=preload("res://Scripts/finishes.gd")
const PAPER=Classic.PAPER
const INK=Classic.INK
const LIGHT=Classic.WHITE
const MUTE=Classic.FOG
const GOLD=Classic.GOLD
const GREEN=Classic.TEAL
const RED=Classic.RED
const BACK=Color(.019,.052,.061,.91)
const STICK=Vector2(222,659)
var g
var ratio=1.
var off=Vector2.ZERO
var hits=[]
var index=0
var hide_ui=false

func local(v):return (v-off)/ratio
func hit(p,click):
	for i in hits.size():
		if hits[i][1].has_point(local(p)):
			index=i
			if click:g.action(hits[i][0])
			return true
	return false

func txt(t,x,y,s=24,c=LIGHT,font=F.MEDIUM,w=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string(font,Vector2(x,y),str(t),align,w,s,c)
func box(x,y,w,h,c=BACK):
	draw_rect(Rect2(x,y,w,h),c)
func paragraph(t,x,y,w,s=24,c=LIGHT):
	draw_multiline_string(F.MEDIUM,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,w,s,-1,c)
func ctr(t,y,s=24,c=LIGHT):
	txt(t,0,y,s,c,F.BOLD,1600,HORIZONTAL_ALIGNMENT_CENTER)
func btn(id,t,x,y,w=360,h=58):
	var a=hits.size()==index and g.mode!="play"
	hits.append([id,Rect2(x,y,w,h)])
	if g.mode!="play":
		Classic.menu_row(self,t,x+8,y+h*.5+8,a,22)
		return
	box(x,y,w,h,GOLD if a else Color(.055,.12,.13,.93))
	box(x,y,4,h,INK if a else GREEN)
	txt(t,x+16,y+h*.5+8,23,INK if a else LIGHT,F.BOLD,w-25)

func header(t):
	box(168,83,1264,729,Color(.018,.029,.029,.88))
	box(168,83,1264,4,GOLD)
	txt("ĐIỂM DANH     /     THƯ VIỆN                                         HCM-UTE     •     02:18",228,154,19,GREEN,F.BOLD)
	txt(t,223,235,51,LIGHT,F.SERIF)
	draw_line(Vector2(228,269),Vector2(1360,269),Color("46635d"),1.5)

func intro():
	box(-800,-800,3500,2500,Color("081718"))
	for i in 15:draw_line(Vector2(1020+i*79,-50),Vector2(732+i*79,960),Color(.23,.47,.44,.12),1)
	txt("Đ I Ể M   D A N H    /    M Ù A   2",111,116,21,GREEN,F.BOLD)
	txt("Người ký thay",102,228,81,LIGHT,F.SERIF)
	txt("01    /    PHÒNG ĐÃ CÓ NGƯỜI",112,300,28,GOLD,F.BOLD)
	txt("Chọn hồi ức mở đầu. Ca trực A11 vẫn được giữ riêng.",114,358,22,MUTE)
	var y=397
	if not g.record.run.is_empty() and not g.record.run.seen:
		btn("resume","Tiếp tục  ·  "+g.AREAS.get(g.record.run.checkpoint,"Phòng nhóm 02"),115,y,577)
		y+=68
	for key in ["neutral","absent","called","returned"]:
		var end="   •   đã đạt" if g.legacy.endings.get(key,false) else ""
		btn(key,("Bắt đầu" if g.record.run.is_empty() else "Chơi lại")+"   /   "+g.MEMORY[key]+end,115,y,577)
		y+=68
	btn("main","Về ca trực A11",115,y,577)
	box(890,142,540,621,Color("192725"))
	receipt(868,122,true)
	txt("Tình tiết và nhân vật hư cấu. Có âm thanh bất ngờ.",114,859,18,MUTE)

func receipt(x,y,preview=false):
	box(x,y,540,612,PAPER)
	for i in 27:
		draw_circle(Vector2(x+10+i*20,y),5,Color("081718"))
		draw_circle(Vector2(x+10+i*20,y+612),5,Color("081718"))
	txt("THƯ VIỆN  /  KHU A",x+38,y+60,20,INK,F.BOLD)
	txt("PHIẾU TRẢ PHÒNG",x+36,y+117,35,INK,F.BOLD)
	txt("02:18",x+38,y+185,43,Color("963623"),F.SERIF)
	txt("NHÓM  01    /    02",x+275,y+183,22,INK,F.BOLD)
	for n in [214,498]:
		for j in 35:box(x+40+j*13,y+n,8,2,INK)
	txt("MÁY GHI",x+324,y+322,16,INK,F.BOLD)
	draw_rect(Rect2(x+141,y+323,266,52),INK,false,3.)
	for p in [Vector2(132,414),Vector2(273,282),Vector2(419,414),Vector2(273,433)]:
		var v=Vector2(x,y)+p
		draw_circle(v,22,INK,false,3)
		if p.y==433:
			if not preview and g.d.printed>1:draw_circle(v,13,Color("a43127"))
			txt("04",v.x-11,v.y+48,17,INK,F.BOLD)
		else:draw_circle(v,9,INK)
	txt("Người nhận",x+38,y+558,21,INK)
	draw_line(Vector2(x+205,y+559),Vector2(x+472,y+559),INK,1.5)
	if not preview and g.d.decision!="signed":
		draw_polyline(PackedVector2Array([Vector2(x+216,y+548),Vector2(x+355,y+525),Vector2(x+293,y+568),Vector2(x+376,y+541)]),Color("183c57"),3,true)

func effects():
	if g.ending>=0 and g.sub_left<=0:
		ctr("Một ô cửa còn sáng.",796,23,LIGHT)
	if g.seconds>0:
		box(202,599,1196,61)
		ctr(g.message,639,22,GOLD)
	if g.sub_left>0:
		box(225,669,1150,71,Color(.012,.017,.02,.94))
		var dir=g.direction(g.source)
		ctr((dir+"   /   " if dir!="" else "")+g.subtitle,715,25,LIGHT)
	if g.record.error:ctr("Không ghi được tiến độ.",882,22,RED)

func overlay():
	if g.ending>=0:
		effects()
		return
	box(56,57,3,56,Color(GOLD,.77))
	txt(g.AREAS[g.region].to_upper()+"    /    02:18",79,72,14,MUTE,F.BOLD)
	Classic.objective(self,g.rules.goal())
	if g.rules.hint()!="":
		box(42,136,695,85)
		paragraph(g.rules.hint(),68,168,632,19,GOLD)
	if g.region=="read":
		box(824,37,293,92)
		for i in 3:txt("ABC"[i],851+i*97,73,24,GREEN if g.d.lights[i] else MUTE,F.BOLD)
		txt("  ".join(["TÊN" if g.d.lights[0] else "···","KÝ" if g.d.lights[1] else "···","THAY" if g.d.lights[2] else "···"]),848,112,23,PAPER)
	if g.region=="one" and not g.d.moved:
		box(810,38,320,92)
		txt("GHẾ   /   Q  hoàn tác",831,72,18,GREEN)
		for i in 3:
			var a=g.d.chairs[i]
			txt(["Trái","Giữa","Phải"][a],831+i*93,111,21,GREEN if a==g.site.TARGET[i] else GOLD,F.BOLD)
	if g.region=="two" and not g.d.doors.has("cut"):
		var hold=g.rules.held>0 or g.rules.latch
		var delay=maxf(g.rules.wait,g.rules.demo_time)
		box(531,153,538,64)
		var t="Kính cách âm  /  trễ 4 giây"
		if delay>0:t="Phát lại sau %.1f giây"%delay
		if hold:t="CHỐT XANH   /   "+("Đã giữ" if g.rules.latch else "%.1f giây"%g.rules.held)
		ctr(t,194,25,GREEN if hold else GOLD)
	if g.pursuit>=0:
		box(497,241,606,58,Color("591e1a"))
		ctr("Tiếng chân sau kệ   /   chạy ra sân" if g.pursuit<=0 else "Ba tiếng gõ   /   sắp có người đuổi",279,24)
	# Compass points to the next traversable waypoint instead of pointing through walls.
	if g.legacy.settings.assist or g.rules.forced>0:
		var v=g.hero.to_local(g.breadcrumb)
		var a=atan2(v.x,-v.z)
		var c=Vector2(800,450)
		var end=c+Vector2(0,-76).rotated(a)
		for dx in [-1,1]:draw_line(end,end+Vector2(dx*7,10).rotated(a),GOLD,2.6,true)
	if not g.host:
		draw_circle(Vector2(800,450),3,LIGHT)
		if g.focus_id!="":
			box(563,508,474,58)
			ctr(("Dùng   /   " if g.mobile else "E   /   ")+g.prompt(),546,22,GOLD)
	if g.d.printed>0 and g.d.printed<2:
		box(1137,185,419,212,Color(PAPER,.97))
		txt("02:18   /   MẶT SAU",1160,223,20,INK,F.BOLD)
		box(1199,243,282,17,INK)
		txt("MÁY IN",1302,280,16,INK)
		var delta=g.hero.to_local(Vector3(1.34,0,-2.22))
		var mark=Vector2(1344,307)+Vector2(delta.x,delta.z).limit_length(3.2)*20
		draw_circle(mark,13,INK,false,3)
		draw_circle(Vector2(1344,307),6,Color("9f341b"))
		txt("Bạn",1361,313,18,INK)
	if g.touch:
		for id in g.touch.BUTTONS:
			hits.append(["journal" if id=="book" else id,g.touch.BUTTONS[id]])
		if g.region=="one":btn("undo","Hoàn tác",1090,733,202,86)
	elif g.mobile:
		draw_circle(STICK,113,Color(.05,.14,.14,.48))
		draw_circle(STICK+g.stick*77,39,Color(.77,.8,.76,.6))
		btn("pause","Dừng",1405,39,142,72)
		btn("map","Bản đồ",1213,39,164,72)
		btn("journal","Sổ tay",1406,132,141,72)
		btn("flash","Chớp",1406,353,140,83)
		btn("lamp","Đèn",1406,454,140,83)
		btn("use","Dùng",1388,570,167,123)
		if g.region=="one":btn("undo","Hoàn tác",1365,722,192,80)
	elif not g.host:
		box(49,809,750,54)
		txt("E   Dùng      F   Đèn      M   Bản đồ      Tab   Phiếu      H   Gợi ý      Esc   Dừng",69,843,19,MUTE)
		if g.elapsed<14:txt("W A S D    Di chuyển      Shift    Chạy",1127,845,20,LIGHT,F.BOLD)
	effects()

func atlas():
	header("Khu A   /   trực thư viện")
	for a in [[-16,-24,11,24,"ĐỌC"],[-5,-24,10,14,"01"],[5,-24,11,24,"02"],[-5,-10,10,10,"QUẦY"],[-16,0,32,4,"SẢNH"],[-2,4,4,10,"SÂN"]]:
		var r=Rect2(553+a[0]*12,591+a[1]*12,a[2]*12,a[3]*12)
		draw_rect(r,Color("1b383b"))
		draw_rect(r,MUTE,false,2.)
		txt(a[4],r.position.x+8,r.position.y+26,17,GREEN,F.BOLD)
	var origin=Vector2(553,591)
	for a in g.site.data.solid:
		if a[1]<.1 or a[1]>1.57:continue
		var dim=Vector2(a[3],a[5])*12.
		draw_rect(Rect2(origin+Vector2(a[0],a[2])*12-dim*.5,dim),Color(.5,.61,.58,.39))
	for id in g.site.doors:
		var b=g.site.data.doors[id]
		draw_circle(origin+Vector2(b[0],b[1])*12,5,GREEN if g.d.doors.has(id) else RED)
	for i in range(0,g.trail.size(),4):draw_circle(origin+g.trail[i]*12,2,GOLD)
	var p=g.hero.position
	draw_circle(origin+Vector2(p.x,p.z)*12,7,LIGHT)
	txt("Bạn   /   "+g.AREAS[g.region],817,329,29,GREEN,F.BOLD)
	paragraph(g.rules.goal(),817,383,505,24)
	txt("Trắng  ·  vị trí       Vàng  ·  đường đi",817,465,20,MUTE)
	btn("close","Về mục tiêu",817,509,479)
	btn("hint","Gợi ý thêm",817,574,479)
	btn("reset","Về điểm an toàn của phòng",817,639,479)
	btn("assist","Giúp giữ chốt lâu hơn",817,704,479)

func _draw():
	if not g or hide_ui:return
	hits=[]
	ratio=minf(size.x/1600.,size.y/900.)
	off=(size-Vector2(1600,900)*ratio)*.5
	draw_set_transform(off,0.,Vector2.ONE*ratio)
	if g.mode=="pause":box(-1000,-600,3800,2300,Color(.01,.016,.016,.51))
	if g.mode not in ["play","pause"]:box(-1000,-600,3800,2300,Color(.015,.026,.037,.76))
	match g.mode:
		"intro":intro()
		"play":overlay()
		"map":atlas()
		"journal","paper":
			var slip=g.mode=="journal" or g.sheet=="slip"
			header(("Hồ sơ   /   "+g.MEMORY[g.d.memory]) if g.mode=="journal" else g.paper_title)
			if slip and g.d.printed>0:receipt(840,121)
			if g.mode=="journal":
				var info="Thẻ trực   /   "+("Chữ đã biến mất" if g.d.decision=="signed" else "Nét chữ còn nguyên")
				info+="\n\n"+(g.insight() if g.d.printed>0 else "Mình chỉ cần trả chìa khóa.")
				if g.d.number!="":info+="\n\nSố phiếu   "+g.d.number
				if g.d.empty:info+="      Ghế 04   /   trống"
				if g.d.proof.has("trace2"):info+="\n\nDấu A, B, C    /    Gọi tên • Ký hộ • "+("Mất chữ" if g.d.lights[2] else "····")
				if g.d.proof.has("loop"):info+="\nĐính chính 04   /   Mình tới trước mình."
				elif g.d.proof.has("secret"):info+="\nNgăn 03   /   Góc gãy đổi bên."
				paragraph(info,228,338,547,23)
				btn("hint","Gợi ý",227,633,201)
				btn("transcript","Lời đã nghe",434,633,211)
			else:paragraph(g.content,228,350,535 if slip else 993,27)
			btn("close","Trở lại",227,695,418)
		"sign","audit":
			header("Máy đối chứng" if g.mode=="audit" else "Ký vào cột người nhận?")
			if g.mode=="audit":
				paragraph("So số dưới ghế với phiếu trên máy. Dùng lỗ trống số 04 thay cho chữ ký.",228,355,944,27)
				txt("PHIẾU     /     "+str(g.rules.slips[g.rules.tumbler]),226,477,45,GOLD,F.BOLD)
				btn("next","Đổi phiếu",227,562,384)
				btn("witness","Áp dấu trống 04",631,562,476)
			else:
				paragraph("Mình đã thấy tên Tú biến mất. Nếu ký hộ, loa sẽ nói bằng giọng của mình. Có thể dùng máy in để đối chứng.",228,361,940,28)
				btn("close","Để bút xuống",227,560,422)
				btn("sign","Ký thay",671,560,422)
			if g.mode=="audit":btn("close","Trở lại",227,660)
			if g.seconds>0:txt(g.message,229,769,21,RED)
		"pause":
			Classic.pause_heading(self,"SÂN TRƯỜNG" if g.in_court else g.AREAS[g.region].to_upper(),"Một ô cửa còn sáng." if g.in_court else g.rules.goal())
			btn("close","Chơi tiếp",117,421,417)
			if not g.in_court:
				btn("journal","Sổ tay",117,480,417)
				btn("map","Bản đồ và hỗ trợ",117,539,417)
				btn("reset","Tải mốc đã lưu",117,598,417)
			btn("main","Về màn hình chính",117,657,417)
			if g.in_court:return
			box(708,309,619,460,Color(.01,.016,.016,.84))
			txt("Thoại    "+str(g.record.volume)+" %",761,371,26,GOLD,F.BOLD)
			btn("less","Giảm",760,404,170)
			btn("more","Tăng",944,404,170)
			btn("gentle","Giảm rung và chớp   /   "+("Bật" if g.record.gentle else "Tắt"),760,515,486)
			txt("Khi cần, chọn Bản đồ để giữ chốt lâu hơn.",761,719,22,MUTE)
		"death":
			header("Bị bắt ở quầy")
			paragraph("Nấp sau giá trả sách hoặc chạy vòng phía bên phải, qua chỗ trả chìa. Lựa chọn của bạn vẫn còn.",228,356,986,27)
			btn("retry","Thử lại từ quầy",228,553,432)
			btn("main","Về menu",678,553,376)
		"finish":
			header("Đã trả chìa khóa")
			txt("01    /    PHÒNG ĐÃ CÓ NGƯỜI",227,344,24,GOLD,F.BOLD)
			var final="Sau thẻ đã mất chữ. Loa học được thêm một giọng." if g.d.decision=="signed" else "Ghế 04 được ghi nhận trống. Tên mình vẫn còn sau thẻ."
			paragraph(final+"\n\nMình trả chìa rồi. Sao ô cửa đó vẫn còn sáng?",227,423,1040,29)
			btn("main","Về menu",228,653,411)
			btn("restart","Chơi lại",663,653,412)
