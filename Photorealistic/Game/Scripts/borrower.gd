extends Node3D
# A temporary study register on the existing library approach, not a new room.
const HALL=Vector3(21.34,.89,-299.83)
const INDEX=Vector3(28.42,1.,-193.6)
const WATCH=Vector3(30.96,.04,-174.5)
const STATES={31:"porter",32:"index",33:"crossing",34:"receipt",35:"trail",36:"follow"}
var m
var c
var r
var g
var h
var f
var barrier:Node3D
var desk:Node3D
var porter:Node3D
var lamp:OmniLight3D
var writing:=true
var danger:=0.
var pushes:=0
var cycle:=-1
var feedback:=""
var cooldown:=0.
var selection:=0
var offset:=3
var clock:=0.
var clamped:=false
var card:Node3D
var packet:Node3D
var stamp:Label3D

func begin(ch,mark:int) -> void:
	m=ch
	c=m.c
	r=m.r
	h=m.h
	g=m.g
	f=m.a.field
	var lines:Dictionary=r.read_script("res://Story/chapter5.txt")
	for i in lines:r.script_lines[50+i]=lines[i]
	build()
	if mark==0:
		h.flashlight=true
		g.audio.play("page",-5.)
		c.change("porter")
		r.save(31)
	else:c.change(STATES[mark])
	if r.mark==31:
		say(1,int(m.last_given))
		say(1,2)
		g.audio.located("caster",HALL,-3.,.81,16.)
	if r.mark==32:say(3,2)
	if r.mark==33:say(4,1)
	if r.mark==34:say(5,0)
	if r.mark==35:say(7,0)
	if mark==36 and g.profile.active().get("tracking",false):
		c.change("motor")
		say(9,2)
	card.visible=r.mark==31
	f.double.visible=r.mark==33
	m.stage.crease.show()
	m.stage.dorm_light.light_energy=.53
	m.stage.room_glow.light_energy=.36
	if r.mark>=32:desk.position.x=22.08
	if r.mark>=34:lamp.light_energy=.16

func say(part:int,index:int) -> void:
	r.say(50+part,index)

func table(at:Vector3) -> Node3D:
	var root:Node3D=f.node(self,at-Vector3.UP*at.y)
	root.position.y=.04
	var wood:Material=f.s.pigment("653d29",.62)
	f.box(root,Vector3.UP*.79,Vector3(1.48,.074,.73),wood)
	f.box(root,Vector3(0,.61,-.28),Vector3(1.29,.33,.048),wood)
	for side in [-1,1]:
		for z in [-.27,.27]:
			var p:=Vector3(.626*side,0,z)
			f.bar(root,p,p+Vector3.UP*.777,.027,f.metal)
			f.box(root,p+Vector3.UP*.033,Vector3(.07,.066,.07),f.rubber)
		f.bar(root,Vector3(.626*side,.23,-.27),Vector3(.626*side,.23,.27),.019,f.metal)
	f.src.solid(root,Vector3.UP*.41,Vector3(1.48,.82,.73))
	return root

func build() -> void:
	desk=table(HALL)
	# Another D1 door in the open. It has no wall behind it.
	barrier=m.stage.crease.duplicate()
	add_child(barrier)
	barrier.position=Vector3(22.06,1.12,-299.05)
	barrier.rotation.y=PI
	barrier.show()
	f.src.solid(barrier,Vector3.ZERO,Vector3(1.05,2.21,.08))
	for child in barrier.get_children():
		if child is Light3D:child.light_energy=1.1
	card=f.box(desk,Vector3(-.29,.834,.03),Vector3(.156,.008,.102),f.live)
	card.rotation.y=.24
	f.s.spot(self,HALL+Vector3(-.52,1.38,-.49),"ffbd70",4.55,1.78)
	# Reuse the polo rig, without Nhân's cut lip, note or portable light.
	porter=f.crew.duplicate()
	add_child(porter)
	for node in porter.get_children():
		if node is Light3D:node.hide()
	porter.get_node("Chest/Head/Bruise").hide()
	for node in porter.get_node("Chest/Arm-1/Hand").get_children():node.hide()
	porter.position=Vector3(20.94,.046,-299.22)
	porter.rotation.y=2.64
	var mask:Material=f.s.pigment("7ba199",.81)
	f.box(porter.get_node("Chest/Head"),Vector3(0,.058,.106),Vector3(.157,.081,.046),mask)
	for j in 3:f.bar(porter.get_node("Chest/Head"),Vector3(-.072,.035+.02*j,.13),Vector3(.072,.035+.02*j,.13),.003,f.stripe)
	var badge:Node3D=f.box(porter.get_node("Chest"),Vector3(-.085,.357,.151),Vector3(.129,.074,.012),f.stripe)
	f.label(badge,"LÂM",Vector3(0,0,.009),.029,"312520")
	var logbook:=table(INDEX)
	logbook.rotation.y=PI*.5
	f.box(logbook,Vector3(0,.862,0),Vector3(.63,.066,.42),f.stripe)
	for i in 4:f.bar(logbook,Vector3(0,.903,.135-i*.09),Vector3(.25,.903,.135-i*.09),.003,f.rubber)
	f.box(logbook,Vector3(0,1.039,-.28),Vector3(1.15,.31,.035),f.rubber)
	f.label(logbook,"SỔ MƯỢN PHÒNG",Vector3(0,1.055,-.258),.081)
	f.s.spot(logbook,Vector3(.08,1.63,.26),"ffc680",5.,2.17)
	var seat:=table(WATCH)
	seat.rotation.y=PI
	f.box(seat,Vector3(0,.835,.0),Vector3(.42,.01,.29),f.stripe)
	f.box(seat,Vector3(0,.583,-.65),Vector3(.44,.06,.42),f.rubber)
	lamp=f.s.spot(seat,Vector3(.02,1.75,.25),"da6146",6.,.1)
	f.double.position=WATCH+Vector3(0,0,.59)
	f.double.rotation.y=PI
	var hand:Node3D=f.double.get_node("Chest/Arm-1/Hand")
	f.bar(hand,Vector3(.0,-.31,-.092),Vector3(.0,-.206,.084),.009,f.rubber)
	packet=f.node(self,m.Stage.CLIP)
	f.box(packet,Vector3.ZERO,Vector3(.211,.297,.008),f.stripe)
	stamp=f.label(packet,"40",Vector3(0,.035,-.009),.064,"732f22")
	stamp.rotation.y=PI
	packet.visible=r.mark==35

func goal() -> Vector3:
	match c.state:
		"porter","hold_desk":return HALL
		"index","register":return INDEX
		"trail","chat":return m.Stage.CLIP
		"follow":return m.F1
		"motor":return m.a.box_pos(m.a.correct)
	return m.TV_FACE

func objective() -> String:
	match c.state:
		"porter","hold_desk":return "Giúp người ngoài hành lang"
		"index":return "Tra phiếu ở lối thư viện"
		"register":return "Tìm chỗ Tài từng ngồi"
		"crossing":return "Qua mặt người đang viết"
		"receipt","expose":return "Soi hai liên dưới đèn xe"
		"trail":return "Tìm liên gốc trên dây phơi"
		"chat":return "Điện thoại trong túi áo"
	if c.state=="motor":return "Lần theo tiếng máy ở nhà xe"
	return "Mang liên gốc về F1 cho Nhân"

func tip() -> String:
	match c.state:
		"porter","hold_desk":return "Ra cửa cũ. Canh lúc Lâm nhấc chân bàn rồi cùng đẩy."
		"index","register":return "Theo dãy đèn qua sân B. Đối chiếu hướng cửa sổ, vết nước và vị trí ổ cắm."
		"crossing":return death_tip()
		"receipt","expose":return "Áp thẻ lên phiếu, dịch đến khi cả hai lỗ bấm nằm trọn trên hai chấm mực."
		"trail","chat":return "Giữa tờ 14 và 16 trên dây phơi có tờ giấy mới."
	if c.state=="motor":return "Quay lại chiếc xe có tiếng gõ thứ tư. Nghe dưới yên xe."
	return "Nhân còn giữ đầu dây ở bàn trộn F1."

func death_tip() -> String:
	return "Ngòi bút ngừng cào là lúc nó nhìn. Tắt đèn và đứng yên cho đến khi nó cúi xuống."

func prompt() -> String:
	if not m.movable() or not r.close_to(goal(),2.25) or r.alignment(goal())<.3:return ""
	match c.state:
		"porter":return "Nắm cạnh bàn"
		"index":return "Mở sổ trực"
		"receipt":return "Đặt thẻ lên phiếu"
		"trail":return "Rút tờ giấy"
		"follow":return "Đưa Nhân xem"
		"motor":return "Áp tai vào cốp"
	return ""

func use() -> void:
	if m.movable() and prompt().is_empty():return
	match c.state:
		"porter":
			m.inspect("hold_desk")
			g.audio.play("caster",-6.)
			say(2,1)
		"hold_desk":
			if cycle==int(c.t/2.6):return
			if not lifted():
				wrong("Chân bàn còn mắc dưới gạch.")
				return
			cycle=int(c.t/2.6)
			pushes+=1
			g.audio.play("caster",-4.,.91)
			if pushes==3:
				m.resume("index")
				card.hide()
				r.save(32)
				g.audio.play("key",-5.)
				say(3,0)
				say(3,1)
				say(3,2)
		"index":
			m.inspect("register")
			g.audio.play("page",-5.)
		"register":
			if selection!=1:
				wrong("Bàn này không có ổ cắm." if selection==0 else "Không có vòng cà phê bên trái.")
				return
			m.resume("crossing")
			r.save(33)
			f.double.show()
			say(4,0)
			say(4,1)
		"receipt":
			m.inspect("expose")
			g.audio.play("carbon_rub",-6.)
		"expose":
			if offset!=0:
				wrong("Lỗ bấm còn lệch. Thử dịch thẻ.")
				return
			if not clamped:
				clamped=true
				g.audio.play("click",-4.)
				return
			m.resume("trail")
			packet.show()
			r.save(35)
			say(6,0)
			say(6,1)
			say(7,0)
		"trail":
			m.inspect("chat")
			packet.hide()
			g.audio.play("vibration",-6.)
		"chat":
			if c.t<4.:return
			m.resume("follow")
			say(7,1)
		"follow":
			g.audio.play("page",-5.)
			c.change("motor")
			r.save(36)
			m.stage.paper.show()
			say(9,int(m.answer=="quiet"))
			say(9,2)
		"motor":
			if r.remaining>0.:return
			g.audio.located("vibration",goal(),-3.,.85)
			say(9,3)
			say(9,4)
			f.lids[m.a.correct].rotation.x=-.42
			f.handprint.show()

func key(k:int) -> bool:
	if c.state not in ["register","expose"]:return false
	var dir:=int(k in [KEY_RIGHT,KEY_D])-int(k in [KEY_LEFT,KEY_A])
	if not dir:return false
	if c.state=="register":selection=posmod(selection+dir,3)
	elif not clamped:offset=clampi(offset+dir,-4,4)
	cooldown=0.
	g.audio.play("page",-13.)
	return true

func wrong(text:String) -> void:
	feedback=text
	cooldown=1.6
	g.audio.play("wrong",-11.,.7)

func lifted() -> bool:
	return fmod(c.t,2.6)>.88 and fmod(c.t,2.6)<2.23 and cycle!=int(c.t/2.6)

func tick(dt:float) -> void:
	clock+=dt
	cooldown=maxf(.0,cooldown-dt)
	var p:Vector3=h.position
	if p.z< -280.:
		var lift:bool=c.state=="hold_desk" and lifted()
		desk.position.y=move_toward(desk.position.y,.116 if lift else .04,dt*.53)
		desk.position.x=move_toward(desk.position.x,21.34+pushes*.245 if r.mark==31 else 22.08,dt*1.12)
		porter.position.x=desk.position.x-.61
		barrier.rotation.y=PI+(.13*absf(sin(c.t*4.)) if r.mark==31 else .0)
		if r.mark==31 and c.once(500+int(c.t/2.6),.2):g.audio.located("knock",barrier.position,-6.,.69)
		f.pose(porter,.0,.0,.35 if lift else .51,.72,h.camera.global_position)
		if lift and c.once(100+int(c.t/2.6),0.):g.audio.play("knock",-6.)
	match c.state:
		"porter":
			if r.close_to(HALL,4.) and c.once(1,.1):say(2,0)
		"index":
			if p.z> -260. and c.once(1,1.):say(3,3)
			if p.z> -228. and c.once(2,1.):say(3,4)
		"crossing":watch(dt)
		"motor":
			if r.close_to(goal(),24.) and c.once(3000+int(c.t/4.),.25):
				g.audio.located("vibration",goal(),-3.,.62,29.)
				f.brakes[m.a.correct].light_energy=2.5
			if r.close_to(goal(),5.):f.brakes[m.a.correct].light_energy=.8+.75*sin(c.t*3.)
		"trail":
			if p.z> -124.:m.stage.pin_glow.light_energy=1.12
		"chat":
			if c.once(1,2.1):g.audio.play("vibration",-10.)
			if c.once(2,3.8):g.audio.play("vibration",-8.)

func watch(dt:float) -> void:
	var phase:=fmod(c.t,6.4)
	var was:=writing
	writing=phase<4.16
	var near:bool=r.close_to(WATCH,16.)
	var warning:=writing and phase>3.43
	if was!=writing or c.once(5,.15):
		g.audio.located("carbon_rub" if writing else "pen_drop",WATCH+Vector3.UP,-3.,.74,26.)
	if writing and int(phase*2.1)>int((phase-dt)*2.1):g.audio.located("carbon_rub",WATCH+Vector3.UP,-11.,1.12,24.)
	lamp.light_energy=1.27 if writing else 3.2
	f.pose(f.double,0.,0.,.40,.79,h.camera.global_position)
	var neck:Node3D=f.double.get_node("Chest/Head")
	neck.rotation.x=.84 if writing else -.27
	neck.rotation.y=.0 if writing else neck.rotation.y
	var arm:Node3D=f.double.get_node("Chest/Arm-1")
	arm.rotation.y=.14*sin(c.t*13.) if writing else .0
	arm.rotation.x=-.71
	arm.rotation.z=.26
	arm.get_node("Hand").rotation.x=-.81 if writing else -1.14
	var exposed:bool=near and not writing and (h.flashlight or Vector2(h.velocity.x,h.velocity.z).length()>.42)
	danger=clampf(danger+dt*(1. if exposed else -1.65),0.,1.5)
	g.stress=.19+.52*danger
	if danger>=(1.12 if m.tied else .87):
		g.enemy.position=h.position-h.basis.z*1.03
		g.enemy.show()
		g.death_reason="Nó đã ngẩng đầu"
		g.caught()
		return
	if warning and near and c.once(10+int(c.t/6.4),.1):g.audio.play("clock_tick",-5.)
	if r.close_to(m.TV_FACE,2.35):
		f.double.hide()
		lamp.light_energy=.16
		g.stress=.15
		c.change("receipt")
		r.save(34)
		say(5,0)

func draw(ui) -> void:
	match c.state:
		"hold_desk":
			ui.panel(Rect2(492,134,616,70),Color("071010e6"),5)
			ui.center(("E     Đẩy cùng Lâm" if lifted() else "Chờ Lâm nhấc bàn") + "      %d / 3"%pushes,800,179,26,ui.TEAL if lifted() else ui.FOG,ui.BOLD)
		"crossing":
			if not r.close_to(WATCH,20.):return
			var cue:="Tiếng bút sột soạt" if writing else "Nó ngẩng lên"
			if writing and fmod(c.t,6.4)>3.43:cue="Ngòi bút khựng lại"
			ui.panel(Rect2(554,117,492,64),Color("030807de"),4)
			ui.center(cue,800,158,24,ui.GOLD if writing else ui.RED,ui.BOOK)
			ui.rect(554,179,492*minf(1.,danger/(1.12 if m.tied else .87)),4,ui.RED)
		"register","expose","chat":paper_ui(ui)
	if cooldown>0.:ui.center(feedback,800,693,23,ui.GOLD,ui.BOLD)

const INK=Color("30291e")
const RUST=Color("8a3021")
const PEN=Color("193f54")
func sheet(ui,x:int,y:int,w:int,height:int) -> void:
	ui.rect(x+11,y+16,w,height,Color("030604a8"))
	ui.rect(x,y,w,height,Color("ddcea9"))
	ui.draw_texture_rect(ui.page_texture,Rect2(x,y,w,height),false,Color(.44,.33,.26,.27))
	for j in range(1,10):ui.line(x,y+j*height*.1,x+w,y+j*height*.1,Color("53727d33"),1.)

func signature(ui,x:float,y:float,col:Color) -> void:
	var stroke:=PackedVector2Array()
	for p in [Vector2(0,33),Vector2(38,-31),Vector2(27,27),Vector2(12,42),Vector2(25,-13),Vector2(79,-25),Vector2(103,-41),Vector2(67,-28),Vector2(54,24),Vector2(78,2),Vector2(82,13),Vector2(99,-3),Vector2(97,19),Vector2(109,13),Vector2(116,-7),Vector2(110,21),Vector2(201,-2)]:
		stroke.append(p+Vector2(x,y))
	ui.draw_polyline(stroke,col,2.8,true)
	ui.line(x+74,y-22,x+87,y-14,col,2.8)
	ui.line(x+203,y+4,x+190,y+14,col,2.8)
	ui.draw_circle(Vector2(x+134,y-27),3.,col)

func paper_ui(ui) -> void:
	ui.rect(-1600,-800,4800,2500,Color("020807b5"))
	if c.state=="chat":
		ui.panel(Rect2(485,115,630,609),Color("152328fa"),33,Color("61716a"),2)
		ui.center("Kẻ phiền phức",800,196,34,ui.WHITE,ui.BOLD)
		ui.center("Tin nhắn vừa đồng bộ",800,237,19,ui.FOG,ui.FONT)
		for i in 3:
			if c.t<[.0,2.1,3.8][i]:break
			var x:=648 if i==1 else 533
			var y:=286+i*117
			ui.panel(Rect2(x,y,421,99),Color("255454" if i==1 else "293739"),18)
			ui.paragraph(r.script_lines[58][i][1],x+21,y+37,382,24,ui.WHITE,ui.FONT,1.27)
		if c.t>4.:ui.center("E     Cất điện thoại",800,805,23,ui.WHITE,ui.BOLD)
		return
	if c.state=="register":
		sheet(ui,241,155,1118,472)
		ui.txt("CA TỐI     •     PHÒNG TỰ HỌC",300,216,22,RUST,ui.wide)
		ui.right("Liên giữ tại bàn trực",1291,216,22,INK,ui.BOOK)
		ui.txt("Cửa sổ",320,290,25,INK,ui.BOLD)
		ui.right("Lối đi",1266,290,25,INK,ui.BOLD)
		for i in 3:
			var x:=315+337*i
			ui.draw_rect(Rect2(x,310,280,128),RUST if i==selection else Color("55433177"),false,4. if i==selection else 1.)
			ui.center(str(14+i),x+140,377,46,INK,ui.BOOK)
			if i!=0:
				ui.draw_rect(Rect2(x+204,323,61,28),INK,false,2.)
				for d in [219,229,241,251]:ui.draw_circle(Vector2(x+d,337),3.,INK)
			if i!=2:
				for j in 3:ui.draw_arc(Vector2(x+76,396),28.+j,0.,TAU-.33,35,Color("7240197a"),1.2,true)
			ui.center(["Thiếu ổ cắm","Ổ đôi","Ổ đôi"][i],x+140,474,20,INK,ui.FONT)
		ui.txt("Tài, nhớ chỗ tụi mình ngồi không? Anh cắm sạc laptop,",316,545,30,PEN,ui.Type.HAND)
		ui.txt("em để ly cà phê ngay bên trái. Cái vòng đó lau hoài không ra.",316,584,30,PEN,ui.Type.HAND)
		ui.center("A    D     Chọn bàn                      E     Mở ngăn",800,805,23,ui.WHITE,ui.BOLD)
		return
	sheet(ui,342,143,916,481)
	ui.txt("BIÊN NHẬN BÀI KIỂM TRA",408,211,23,RUST,ui.wide)
	ui.right("A5-401     •     40",1192,211,23,RUST,ui.BOLD)
	ui.txt("Người ký nhận",409,274,26,INK,ui.BOOK)
	signature(ui,677,394,PEN)
	for x in [546,1029]:ui.draw_circle(Vector2(x,454),6.,PEN)
	var shift:=offset*43
	ui.panel(Rect2(481+shift,305,640,191),Color("93b4a652"),9,Color("1d524b99"),2)
	for x in [546,1029]:ui.draw_circle(Vector2(x+shift,454),11.,PEN,false,2.,true)
	ui.txt("THẺ TRỰC      LÂM      •      PHIẾU MƯỢN PHÒNG",501+shift,336,16,PEN,ui.BOLD)
	signature(ui,677+shift,394,Color("a33026af"))
	if clamped:
		ui.draw_arc(Vector2(811,367),16.,0.,TAU,40,RUST,2.5,true)
		ui.center("Cả giọt cà phê trên phiếu cũng được chép qua bằng mực.",800,563,28,RUST,ui.BOOK)
		ui.center("E     Gỡ hai liên",800,805,23,ui.WHITE,ui.BOLD)
	else:
		ui.center("Canh hai lỗ trên thẻ theo dấu bấm của biên nhận.",800,562,25,INK,ui.BOOK)
		ui.center("A    D     Dịch thẻ                      E     Soi ngược sáng",800,805,23,ui.WHITE,ui.BOLD)
