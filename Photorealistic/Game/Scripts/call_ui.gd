extends RefCounted
# Keep the campus in view. Paper, the switchboard and the tape each have
# different surfaces, while the original HUD still owns captions and hints.
const INK=Color("2f2921")
const PAPER=Color("dbc99e")
const LAMP=Color("d6efc6")

func draw(ch,ui) -> void:
	match ch.c.state:
		"listen","line":switchboard(ch,ui)
		"note":folded_note(ch,ui)
		"imprint":imprint(ch,ui)
		"peephole":peephole(ch,ui)
		"reel","glass":deck(ch,ui)
		"handset":callback(ch,ui)
		"footsteps","returning":
			var hunter=ch.hunter
			if not hunter:return
			var ready:bool=hunter.cooldown<=0.
			var text:="Để tiếng gõ lại" if ready else "Nạp lại   %.1f s"%hunter.cooldown
			if hunter.bait_left>0.:text="Gõ ở chỗ cũ"
			if hunter.dazzled and ch.r.remaining<=0.:ui.center("Nó sợ ánh đèn.",800,561,23,ui.TEAL,ui.BOOK)
			radio(ui,text,ready,hunter.pulse)
		"room","other_side":radio(ui,"Gửi ba tiếng gõ",ch.knock_index>=4,ch.pulse_left)

func radio(ui,text:String,ready:bool,pulse:float) -> void:
	var ink:Color=ui.TEAL if ready else ui.FOG
	ui.panel(Rect2(1241,818,303,59),Color("071013ce"),5)
	ui.keycap("R",1256,857,41,ink)
	ui.txt(text,1317,856,20,ink,ui.BOLD)
	if pulse>0.:ui.line(1244,876,1244+minf(297.,pulse*853.),876,ui.TEAL,3.)

func switchboard(ch,ui) -> void:
	ui.rect(-1600,-720,4800,2340,Color("03060779"))
	var live:bool=ch.c.state=="line"
	ui.panel(Rect2(320,132,960,498),Color("131f1ff5"),18,Color("627064"),2)
	ui.draw_texture_rect(ui.page_texture,Rect2(328,140,944,482),false,Color(.4,.39,.27,.14))
	for x in [348,1252]:
		for y in [159,599]:
			ui.draw_circle(Vector2(x,y),6.5,Color("837f6d"))
			ui.line(x-4,y+2,x+4,y-2,INK,2.1)
	ui.tag("TỔNG ĐÀI TRỰC ĐÊM",393,201,ui.FOG)
	ui.right("F   04",1201,200,18,ui.GOLD,ui.wide)
	ui.line(394,224,1206,224,Color("707569"))
	for i in 3:
		var x:=526+274*i
		var lit:bool=i==ch.channel
		var alpha:=.67 if lit else .08
		var color:Color=ui.GOLD if ch.alert>0. else ui.TEAL
		var on:bool=(1<<i)&ch.listened!=0
		ui.draw_circle(Vector2(x,277),17.,Color("070f11"))
		ui.draw_circle(Vector2(x,277),10.,Color(color,alpha))
		if lit:
			for j in 6:ui.draw_circle(Vector2(x,277),15.+4.*j,Color(color,.06+ch.line_gain*.13))
		ui.panel(Rect2(x-82,311,164,57),PAPER if lit else Color("908a74"),2)
		ui.center("0%d"%(i+1),x,351,31,INK,ui.BOLD)
		ui.draw_circle(Vector2(x,432),43.,Color("090e0f"))
		ui.draw_circle(Vector2(x,432),37.,Color("636358"))
		ui.draw_circle(Vector2(x,432),31.,Color("732c22") if lit else Color("363c38"))
		ui.draw_arc(Vector2(x,432),27.,PI,TAU,16,Color("d3be9d81"),2.2,true)
		ui.center(str(i+1),x,441,23,ui.WHITE,ui.BOLD)
		if on:
			var kind:int=posmod(i-ch.pole,3)
			ui.center(["Báo thức","Ba tiếng gõ","Gót giày"][kind],x,519,24,color if lit else ui.FOG,ui.BOOK)
	if live:ui.center("Đầu dây bên kia đã nhấc máy",800,585,25,LAMP,ui.BOOK)
	elif ch.alert>0.:ui.center("Có tiếng chân lại gần. Còn %d lần."%(3-ch.mistakes),800,585,23,Color("ff977d"),ui.BOLD)
	else:ui.center("Nghe lại tiếng báo thức trong phòng mình.",800,585,22,ui.WHITE,ui.BOOK)
	if not live:
		ui.right("1   2   3        Nghe thử từng đường dây",807,855,22,ui.WHITE,ui.BOLD)
		ui.panel(Rect2(843,812,234,71),Color("101d1cf0"),5,Color(ui.TEAL,.66),1)
		ui.center("E     Nối máy",960,855,22,ui.TEAL,ui.BOLD)

func folded_note(ch,ui) -> void:
	ui.rect(-1600,-720,4800,2340,Color("0307086a"))
	var page:=Rect2(804,92,632,535)
	ui.draw_set_transform(Vector2.ZERO,-.018)
	ui.rect(812,108,632,535,Color("080b0da0"))
	ui.draw_rect(page,PAPER)
	ui.draw_texture_rect(ui.page_texture,page,false,Color(.61,.54,.45,.26))
	for i in 12:ui.line(805,158+i*38,1435,158+i*38,Color("45675e36"))
	ui.line(868,94,868,625,Color("a833346d"),1.4)
	ui.line(805,363,1434,361,Color("85623b42"),4.3)
	ui.line(805,365,1434,363,Color("f5e9c76e"),2.)
	ui.txt("Tài,",886,156,37,INK,ui.Type.HAND)
	var y:=205.
	for index in [0,2,3]:
		y=ui.paragraph(ch.script_text(6,index),886,y,513,26,INK,ui.Type.HAND,1.21)+18.
	ui.right("Nhân",1379,593,38,Color("734425"),ui.Type.HAND)
	ui.draw_set_transform(Vector2.ZERO)
	choices(ui,ch,["Buộc chỉ vào mic của Nhân","Giữ sợi chỉ trên chìa"])

func choices(ui,ch,options:Array) -> void:
	for i in 2:
		var x:=207+i*610
		var active:bool=ch.chosen==i
		var ink:Color=ui.GOLD if active else ui.FOG
		ui.panel(Rect2(x,811,578,68),Color("0b1416f1"),6,Color(ink,.65 if active else .23),1)
		ui.keycap(str(i+1),x+22,855,43,ink)
		ui.txt(options[i],x+87,854,24,ink,ui.BOLD)

func deck(ch,ui) -> void:
	var hold:bool=ch.c.state=="glass"
	var frame:int=ch.tape_frame
	var view:=Rect2(384,97,832,528)
	ui.rect(-1600,-720,4800,2340,Color("020707bc"))
	ui.panel(Rect2(336,54,928,685),Color("252828"),22,Color("6a6356"),3)
	ui.panel(Rect2(363,78,874,568),Color("080e0e"),16,Color("46473f"),2)
	if ch.stage.frame:ui.draw_texture_rect(ch.stage.frame,view,false,Color(.83,1.,.91))
	for j in 132:ui.line(384,97+j*4,1216,97+j*4,Color("03121923"))
	var stamp:="21:59:%02d"%(54+frame) if frame<6 else "22:00:0%d"%(frame-6)
	ui.rect(384,97,832,64,Color("08101290"))
	ui.draw_circle(Vector2(431,132),6.,ui.RED if not hold else ui.GOLD)
	ui.txt("CAM 04",452,141,21,LAMP,ui.wide)
	ui.right(stamp,1170,142,26,LAMP,ui.BOLD)
	ui.line(442,684,1158,684,Color("8e826c"),2.)
	for i in 9:
		var x:=442.+89.5*i
		ui.line(x,677,x,692,LAMP,2.)
		if i==frame:ui.rect(x-4,666,8,36,ui.GOLD)
	if not hold:
		var caption:="A    Tua lùi          D    Tua tới          E    Giữ hình khi bàn tay hiện rõ"
		if ch.alert>0.:caption="Hai giây trước báo thức. Thử dừng lúc 21:59:58."
		ui.center(caption,800,857,22,ui.GOLD if ch.alert>0. else ui.WHITE,ui.BOLD)

func callback(ch,ui) -> void:
	ui.rect(-1600,-720,4800,2340,Color("03060892"))
	var picture:Texture2D=ch.g.world.handset.picture
	if picture:ui.draw_texture_rect(picture,Rect2(839,17,534,801),false)
	ui.tag("D1-104",204,218,ui.TEAL)
	ui.txt("Cuộc gọi đi",197,310,65,ui.WHITE,ui.BOOK)
	ui.line(205,350,701,350,Color(ui.FOG,.45))
	ui.txt("Kẻ phiền phức",205,408,30,ui.GOLD,ui.BOLD)
	var y:=466.
	for index in [1,2,3]:
		y=ui.paragraph(ch.script_text(11,index),205,y,534,24,ui.WHITE,ui.FONT,1.3)+12.
	if ch.r.remaining<=0.:choices(ui,ch,["Đáp lại đầu dây","Im lặng, úp điện thoại xuống"])

func imprint(ch,ui) -> void:
	ui.rect(-1600,-720,4800,2340,Color("05070898"))
	ui.draw_set_transform(Vector2(800,394),-.036,Vector2.ONE)
	ui.rect(-358,-220,734,469,Color("010305a7"))
	ui.rect(-367,-231,734,462,PAPER)
	ui.draw_texture_rect(ui.page_texture,Rect2(-367,-231,734,462),false,Color(.55,.45,.34,.42))
	for j in 21:
		ui.draw_circle(Vector2(350-j*35,-230),5.,ui.NIGHT)
	ui.txt("LIÊN GIAO NGƯỜI GỬI", -309,-151,19,INK,ui.wide)
	ui.right("014",298,-146,36,Color("882518"),ui.BOLD)
	ui.line(-309,-115,309,-115,Color(INK,.38),2.)
	ui.txt("14 cuộc gọi đến", -308,-49,32,INK,ui.Type.HAND)
	for k in 3:
		var y:float=20+k*62
		var fraction:=clampf(ch.rubbed*3.-k,.0,1.)
		for j in 15:
			var dx:=8.*sin(k+j*68.)
			ui.line(-296+dx,y-13+j*2,-296+fraction*(592.-dx*2.),y-16+j*2,Color("383432",.038+.093*fraction),3.)
		var message:String=ch.script_text(16,3).split("    ")[k]
		ui.center(message,0,y+10,36,Color(INK,smoothstep(.1,.8,fraction)),ui.BOLD)
	ui.draw_set_transform(Vector2.ZERO)
	var tip:="Di chuột ngang hoặc nhấn E để miết thân bút"
	if ch.rubbed>=1.:tip="E    Cất nửa vé"
	ui.center(tip,800,854,22,ui.WHITE,ui.BOLD)

func peephole(ch,ui) -> void:
	ui.rect(-1600,-720,4800,2340,Color("050708fa"))
	if ch.stage.frame:
		ui.draw_texture_rect(ch.stage.frame,Rect2(74,155,888,564),false,Color(.89,.96,.92))
	# Use a circular aperture with a narrow tarnished brass edge.
	var centre:=Vector2(514,434)
	ui.draw_arc(centre,490.,0,TAU,144,Color("070a09"),421.,true)
	ui.draw_arc(centre,274.,0,TAU,128,Color("100d09"),14.,true)
	ui.draw_arc(centre,278.,.17,PI+.8,82,Color("735c3e"),2.,true)
	for j in 17:
		ui.draw_arc(centre,268.-j*3.,0,TAU,124,Color("040708",.6*pow(1.-j/17.,2.)),5.,true)
	var rise:=smoothstep(0.,.85,ch.reply_hold)
	ui.draw_set_transform(Vector2(1165,434+rise*38.),-.064,Vector2.ONE)
	ui.rect(-244,-179,488,358,PAPER)
	ui.draw_texture_rect(ui.page_texture,Rect2(-244,-179,488,358),false,Color(.52,.41,.24,.32))
	for j in 8:ui.line(-244,-122+j*38,244,-122+j*38,Color("4f696143"))
	ui.line(-213,-179,-213,179,Color("a4342877"))
	ui.txt("PHIẾU MƯỢN PHÒNG",-186,-123,17,INK,ui.wide)
	ui.txt("D1-104",-189,-73,33,INK,ui.BOOK)
	if rise<.1:ui.paragraph(ch.slip_text(),-186,-12,378,28,Color("432519"),ui.Type.HAND,1.28)
	ui.draw_set_transform(Vector2.ZERO)
	ui.center("1    Gõ lên kính           2    Cho mượn bút           E    Rời mắt cửa",800,851,22,ui.WHITE,ui.BOLD)
	if ch.turns>0:ui.center("F     Soi mặt sau và lấy phiếu",800,792,25,ui.GOLD,ui.BOLD)
