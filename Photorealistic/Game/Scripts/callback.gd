extends Node3D
# Cuộc gọi thứ mười lăm. Mark 22 remains a valid entry point. Only the key
# advances it, and no active chase, tape position or half-read line is saved.
const Stage=preload("res://Scripts/call_set.gd")
const Listener=preload("res://Scripts/listener.gd")
const Display=preload("res://Scripts/call_ui.gd")
const STORY="res://Story/chapter4.txt"
const OFFSET=31
const TAKES={1:[1],4:[2,3,4,5],5:[6],6:[0,7],8:[8,9],9:[0,0,10],11:[11],12:[2,3,12,3]}
const MARKS={23:"exchange",24:"footsteps",25:"nhan",26:"library",27:"tape",28:"returning",29:"hallway",30:"desk_call"}
const ROUTES=["turn","stay","flee"]
const F1=Vector3(102.23,1.34,-90.14)
const BOX_FACE=Stage.BOX+Vector3(.18,1.29,0)
const TV_FACE=Stage.TV+Vector3(-.232,1.39,.161)
const TRAY=Vector3(227.12,1.39,-25.69)
const TOP=Vector3(13.29,.12,-283.8)
const CABIN=Vector3(21.24,1.24,-303.2)
var stage:=Stage.new()
var display:=Display.new()
var hunter:Listener
var a
var c
var g
var r
var h
var route:="stay"
var tied:=false
var found:=0
var answer:=""
var visits:=0
var rubbed:=0.
var ticket_read:=false
var turns:=0
var last_message:=-1
var last_given:=false
var seal_t:=0.
var reply_hold:=0.
var last_was_key:=false
var pole:=0
var channel:=0
var listened:=0
var mistakes:=0
var dial_time:=0.
var sample_count:=0
var chosen:=0
var tape_frame:=8
var starting_flash:=false
var pulse_left:=.0
var sound_at:=Vector3.ZERO
var knock_index:=4
var knock_time:=0.
var line_gain:=.0
var room_timer:=.0
var alert:=0.
var memory_id:=-1
const Borrower=preload("res://Scripts/borrower.gd")
var borrower:Borrower

func borrow(mark:int) -> void:
	stage.close_feed()
	r.clear_line()
	a.field.touch(false)
	g.world.handset.set_callback(false)
	g.world.handset.set_screen(false)
	borrower=Borrower.new()
	add_child(borrower)
	borrower.begin(self,mark)

func setup(relay,mark:int) -> void:
	a=relay
	c=a.c
	g=a.g
	r=a.r
	h=a.h
	var script:Dictionary=r.read_script(STORY)
	for part in script:r.script_lines[OFFSET+part]=script[part]
	add_child(stage)
	stage.build(a.field)
	r.clear_line()
	g.stress=.21
	g.audio.hush=.12
	if mark==0:
		route=a.reaction if a.reaction in ROUTES else "turn"
		g.audio.located("key",TRAY,-3.,.77,24.)
		g.audio.located("breaker",TRAY,-8.,1.16,22.)
		c.change("tray")
	else:
		var data:Dictionary=g.profile.active()
		route=data.get("call_route","stay")
		tied=data.get("tied",false)
		answer=data.get("answer","")
		found=data.get("found",0)
		ticket_read=mark>=27 or data.get("ticket_read",false)
		turns=data.get("turns",0)
		last_message=data.get("message",-1)
		last_given=data.get("given",false)
		visits=1 if turns>0 else 0
		var anchor:Array=data.at
		r.place(Vector3(anchor[0],anchor[1],anchor[2])*.01,0.,-.1)
		stage.tag.hide()
		if mark>=31:borrow(mark)
		else:c.change(MARKS[mark])
		if mark in [24,28]:chase(mark==28,false)
		elif mark==30:
			if not answer.is_empty():c.change("other_side" if found==7 else "room")
			wake_desk()
		elif mark==23:line(2,ROUTES.find(route))
		elif mark==26 and ticket_read:c.change("monitor")
		elif mark==26:line(16)
	pole=(ROUTES.find(route)+int(c.intervals[0]/100)+int(c.intervals[1]/100))%3
	stage.paper.visible=r.mark<=25
	h.outdoor_rush=mark in [24,28]
	a.current_bearing=Vector3.ZERO
	a.bearing_timer=.0

func cleanup() -> void:
	h.outdoor_rush=false
	if stage.camera_feed:stage.close_feed()
	g.world.handset.set_callback(false)
	g.world.handset.inspect(false,0.,true)
	g.world.handset.set_screen(false)
	g.enemy.hide()
	if r.voiced:g.audio.end_speech()

func write_memory(data:Dictionary) -> void:
	data.call_route=route
	if data.court==36 and borrower:data.tracking=c.state=="motor"
	if data.court>=26:data.tied=tied
	if data.court==26 and ticket_read:
		data.ticket_read=true
		data.at=g.Profile.CLIP_ANCHOR.duplicate()
	if data.court>=30 and not answer.is_empty():
		data.answer=answer
		data.found=found
		if turns>0:
			data.turns=turns
			data.message=last_message
			data.given=last_given

func take_for(part:int,n:int) -> int:
	var tracks:Array=TAKES.get(part,[])
	return int(tracks[n]) if n<tracks.size() else 0

func line(part:int,n:=0) -> void:
	r.say(OFFSET+part,n)

func script_text(part:int,index:int) -> String:
	return r.script_lines[OFFSET+part][index][1]

func movable() -> bool:
	if borrower:return c.state not in ["register","expose","hold_desk","chat"]
	return c.state not in ["listen","line","note","reel","glass","handset","imprint","peephole"]

func show_pin() -> bool:
	return movable() and not r.close_to(goal(),2.4)

func clue() -> int:
	var order:Array=[2,0,1] if answer=="voice" else [1,2,0]
	for index in order:
		if (found & (1<<index))==0:return index
	return -1

func goal() -> Vector3:
	if borrower:return borrower.goal()
	match c.state:
		"tray":return TRAY
		"exchange","listen","line":return BOX_FACE
		"footsteps","nhan","note":return F1
		"library","reverse","imprint":return Stage.CLIP
		"monitor","tape","reel","glass":return TV_FACE
		"returning":return TOP
		"hallway":return CABIN
		"desk_call","handset":return Stage.DESK
		"room":return Stage.TRACE[clue()]
	return Stage.SEAM

func objective() -> String:
	if borrower:return borrower.objective()
	match c.state:
		"tray":return "Có gì vừa rơi vào khay vé?"
		"exchange","listen","line":return "Lần theo sợi dây đỏ"
		"footsteps":return "Về chỗ Nhân ở F1"
		"nhan","note":return "Đọc mảnh giấy của Nhân"
		"library":return "Tìm chiếc kẹp trống"
		"reverse":return "Sang mặt kia của dây phơi"
		"imprint":return "Đọc vết hằn trên nửa vé"
		"monitor":return "Tìm xe trên lối sang thư viện"
		"tape","reel","glass":return "Xem lại tám giây trước báo thức"
		"returning":return "Qua sân B về ký túc xá"
		"hallway":return "Về phòng D1-104"
		"desk_call","handset":return "Có ai đang dùng máy mình?"
		"room":return ["Có tiếng rung dưới laptop","Có tiếng cào bên nệm","Ngoài cửa có người"][clue()]
	if turns:return "Soi mặt sau phiếu qua mắt thần"
	return "Nhìn qua mắt thần" if visits else "Ai đang thử chìa bên kia?"

func tip() -> String:
	if borrower:return borrower.tip()
	match c.state:
		"tray":return "Chiếc chìa mắc ngay ở máy trả vé, phía trong rào."
		"exchange","listen","line":return "Nghe thử từng đường dây. Tìm đúng tiếng báo thức đã đánh thức Tài."
		"footsteps":return "Đi về bàn trộn ở F1. Tắt đèn, bấm R để máy gõ ở chỗ cũ rồi lách qua góc khuất."
		"nhan","note":return "Nhân không nói được. Tới gần đọc mẩu giấy trên bàn trộn."
		"library":return "Đi về phía thư viện. Đứng trước chỗ trống giữa tờ 14 và 16 trên dây phơi."
		"reverse","imprint":return "Lách sang bên kia dây phơi để soi mặt sau tờ vé. Dùng cây bút nhặt trong phòng A5-401."
		"monitor":return "Từ dãy bài treo, đi về biển chỉ thư viện. Tìm màn hình xanh bên lề đường, đối diện khu A."
		"tape","reel","glass":return "Lùi băng đến khi bàn tay hiện rõ nhất trên mép giường, hai giây trước khi đồng hồ báo thức reo."
		"returning":return "Lần theo đèn thấp trên sân. Bật đèn pin rọi vào mặt nó nếu nghe bước chân áp sát."
		"hallway":return "Cửa phòng vẫn mở. Máy vẫn nằm cạnh laptop."
		"desk_call","handset":return "Nhấc điện thoại bên laptop lên xem ai đã gọi."
		"room":return "Máy 01 gõ lại đúng nhịp ở sân. Nghe tiếng đáp rồi đến gần nơi phát ra."
	return "Có thể gõ vào kính, luồn bút qua khe rồi nhìn lại. Bấm R ngoài phòng để đối chiếu tiếng gõ." if visits else "Đứng sát vệt sáng trên tường và thử chìa. Nghe lại bằng máy 01 rồi nhìn về cửa cũ."

func death_tip() -> String:
	if borrower:return borrower.death_tip()
	if c.state=="listen":return "Nghe thử từng kênh trước khi nối máy. Chỉ tiếng báo thức từ phòng D1-104 mới dẫn về đúng đầu dây."
	if c.state=="returning":return "Lùi lại, bật đèn pin và giữ luồng sáng trên mặt nó. Khi có khoảng trống, phát tiếng gõ rồi chạy về phía đèn thấp trên sân."
	return "Tiếng chân và ánh đèn đều làm lộ chỗ đứng. Tắt đèn, bấm R rồi vòng qua góc nhà. Đừng nán lại cạnh tiếng gõ."

func prompt() -> String:
	if borrower:return borrower.prompt()
	if not movable():return ""
	if c.state in ["room","other_side"] and r.remaining>0.:return ""
	if not r.close_to(goal(),2.54 if c.state=="nhan" else 2.16):return ""
	if r.alignment(goal())<.33:return ""
	match c.state:
		"tray":return "Lấy chiếc chìa mắc chỉ đỏ"
		"exchange":return "Nhấc ống nghe"
		"nhan":return "Đọc nét chữ của Nhân"
		"library":return "Kẹp nửa vé 014" if h.position.z>Stage.CLIP.z+.18 else "Lật nửa vé lên kẹp"
		"reverse":return "Xem mặt sau vé" if h.position.z<Stage.CLIP.z-.22 else ""
		"tape":return "Xem lại camera 04"
		"desk_call":return "Xem cuộc gọi"
		"room":return ["Lật tấm ảnh","Vén mép nệm","Nhìn dưới khe cửa"][clue()]
		"other_side":return ("Áp mắt vào lỗ cửa" if visits else "Thử chìa từ bên này") if pulse_left<=0. else ""
	return ""

func pointer(pos:Vector2,click:bool) -> void:
	if r.controls>0.:return
	if c.state=="listen":
		if not click:return
		for i in 3:
			if Rect2(417+274*i,248,218,278).has_point(pos):
				sample(i)
				return
		if Rect2(843,812,234,71).has_point(pos):connect_line()
		return
	if c.state=="handset" and r.remaining>0.:return
	for i in 2:
		if Rect2(207+i*610,811,578,68).has_point(pos):
			if chosen!=i:g.ui_sound()
			chosen=i
			if click:choose(i)
			return

func inspect(state:String) -> void:
	starting_flash=h.flashlight
	r.clear_line()
	c.change(state)
	chosen=0
	r.face(goal())

func resume(state:String) -> void:
	c.change(state)
	h.flashlight=starting_flash

func use() -> void:
	if borrower:
		borrower.use()
		return
	if movable() and prompt().is_empty():return
	match c.state:
		"tray":
			stage.tag.hide()
			g.audio.play("key",-4.)
			hold_key()
			c.change("exchange")
			r.save(23)
			line(1)
			line(1,1)
			line(2,ROUTES.find(route))
		"exchange":
			inspect("listen")
			g.audio.play("click",-5.)
			sample(channel)
		"listen":connect_line()
		"nhan":
			inspect("note")
			g.audio.play("page",-7.)
			line(6,1)
		"note":choose(chosen)
		"library":
			a.field.touch(false)
			c.change("reverse")
			stage.suspended.show()
			g.audio.play("page",-6.)
			line(16,1)
		"reverse":
			inspect("imprint")
			g.audio.play("carbon_rub",-13.)
			rubbed=0.
			line(16,2)
		"imprint":
			if rubbed>=1.:read_ticket()
			else:rub(.34)
		"peephole":leave_eye()
		"tape":
			inspect("reel")
			stage.open_feed()
			tape_frame=8
			g.audio.play("overload",-14.,.82)
			line(8)
			line(8,1)
		"reel":hold_frame()
		"desk_call":
			inspect("handset")
			a.field.touch(false)
			g.audio.play("vibration",-12.)
			line(11)
			line(12)
		"handset":choose(chosen)
		"room":
			if r.remaining<=0.:discover()
		"other_side":try_key()

func hold_key() -> void:
	last_was_key=true
	stage.prop_key.show()
	a.field.touch(false)

func key(k:int) -> bool:
	if borrower:return borrower.key(k)
	if c.state=="peephole" and k==KEY_F and turns>0:
		if reply_hold<=0. and r.controls<=0.:borrow(0)
		return true
	if c.state=="peephole" and k in [KEY_1,KEY_2,KEY_KP_1,KEY_KP_2,KEY_R]:
		if r.controls<=0.:exchange(k in [KEY_2,KEY_KP_2])
		return true
	if c.state=="imprint" and k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		if r.controls<=0. and rubbed<1.:rub(.34)
		return true
	if k==KEY_R:
		if hunter:hunter.divert(self)
		elif c.state in ["room","other_side"] and knock_index>=4:send_knocks()
		return true
	if c.state not in ["listen","reel","note","handset"]:return false
	if r.controls>0.:return true
	var index:int=[KEY_1,KEY_2,KEY_3].find(k)
	if index<0:index=[KEY_KP_1,KEY_KP_2,KEY_KP_3].find(k)
	var dir:=int(k in [KEY_RIGHT,KEY_D])-int(k in [KEY_LEFT,KEY_A])
	match c.state:
		"listen":
			if index>=0:sample(index)
			elif dir:sample(posmod(channel+dir,3))
			else:return false
		"reel":
			if not dir:return false
			tape_frame=clampi(tape_frame+dir,0,8)
			g.audio.play("clock_tick",-8.,.75+tape_frame*.041)
			stage.seek(tape_frame)
		"note","handset":
			if index in [0,1]:choose(index)
			elif dir:
				chosen=1-chosen
				g.ui_sound()
			else:return false
	return true

func sample(n:int) -> void:
	channel=n
	listened|=1<<channel
	dial_time=0.
	sample_count=0
	g.audio.play("click",-7.,1.+.06*n)
	r.controls=.21

func signal_kind() -> int:
	return posmod(channel-pole,3)

func play_sample(dt:float) -> void:
	dial_time+=dt
	if dial_time>3.8:return
	var threshold:=.19+.54*sample_count
	if signal_kind()==1 and sample_count>0:
		threshold=.18+c.intervals[0]*.001
		if sample_count==2:threshold+=c.intervals[1]*.001
	if sample_count>=3 or dial_time<threshold:return
	match signal_kind():
		0:
			if sample_count==0:g.audio.play("alarm_pulse",-12.,1.)
			sample_count=3
		1:
			g.audio.play("carbon_tap",-6.,.94)
			sample_count+=1
		2:
			g.audio.play("heel",-4.,.84+sample_count*.03)
			sample_count+=1
	line_gain=.3

func connect_line() -> void:
	if dial_time<.25:return
	g.audio.play("breaker",-6.,1.07)
	if channel!=pole:
		mistakes+=1
		alert=2.4
		var behind:Vector3=h.position+h.basis.z*(5.3-1.68*mistakes)
		g.audio.located("wet2",behind,-3.,.87)
		if mistakes==1:line(3,1)
		if mistakes>=3:
			r.clear_line()
			g.enemy.position=behind
			g.enemy.rotation.y=h.rotation.y+PI
			g.enemy.show()
			g.death_reason="Nhấc nhầm đường dây"
			g.caught()
		else:
			g.stress=.38+.2*mistakes
			r.controls=.53
		return
	r.clear_line()
	c.change("line")
	alert=0.
	for j in 5:line(4,j)

func chase(across:bool,live:bool) -> void:
	if live:resume("returning" if across else "footsteps")
	h.outdoor_rush=true
	hunter=Listener.new()
	hunter.start(self,across)
	if live:r.save(28 if across else 24)
	if across:
		line(10)
		line(10,1)
	else:
		line(5)
		line(5,1)
		line(5,2)

func refuge(across:bool) -> void:
	g.enemy.hide()
	hunter=null
	g.stress=.19
	h.outdoor_rush=false
	r.clear_line()
	c.change("hallway" if across else "nhan")
	r.save(29 if across else 25)
	if across:g.audio.located("vibration",Stage.DESK,-4.,1.,30.)
	else:
		g.audio.located("page",F1,-3.,.76,22.)
		a.field.beacon.light_energy=1.68

func choose(index:int) -> void:
	if c.state=="note":
		if c.t<.36:return
		tied=index==0
		resume("library")
		g.audio.play("carbon_rub" if tied else "key",-6.)
		a.field.touch(tied)
		r.save(26)
		line(7,index)
		line(16)
	elif c.state=="handset":
		if r.remaining>0. or c.t<1.:return
		answer="voice" if index==0 else "quiet"
		g.world.handset.inspect(false,0.,true)
		g.world.handset.set_callback(true,true)
		g.audio.play("click",-9.,.63)
		resume("room")
		if answer=="voice":line(12,1)
		else:
			line(12,2)
			line(12,3)
		line(13,index)
		r.save(30)
		room_timer=2.
		send_knocks()

func hold_frame() -> void:
	if tape_frame!=4:
		alert=2.8
		g.audio.play("wrong",-11.,.68)
		return
	alert=0.
	r.clear_line()
	c.change("glass")
	g.audio.play("static",-15.,.6)
	line(8,2)
	line(9)
	line(9,1)
	line(9,2)

func wake_desk() -> void:
	g.world.handset.set_callback(true,answer!="",[script_text(11,1),script_text(11,2),script_text(11,3)])
	g.world.handset.set_screen(true)
	stage.room(self)
	if c.state=="room":send_knocks()

func send_knocks() -> void:
	a.field.touch(true)
	knock_index=0
	knock_time=.17
	sound_at=goal()
	pulse_left=.22

func echo_tick(dt:float) -> void:
	if knock_index>3:return
	knock_time-=dt
	if knock_time>0.:return
	if knock_index<3:
		g.audio.play("carbon_tap",-11.,.85+.08*knock_index)
		knock_time=c.intervals[knock_index]*.001 if knock_index<2 else .72
		knock_index+=1
		pulse_left=.23
	else:
		g.audio.located("carbon_glass",sound_at,-3.,.72,10.)
		knock_index=4
		pulse_left=.85
		g.objective_time=3.3

func discover() -> void:
	var index:=clue()
	found|=1<<index
	a.field.touch(false)
	g.audio.play(["page","trunk_scratch","carbon_rub"][index],-6.)
	line(14,index)
	if found==7:
		line(14,3)
		line(14,4)
		c.change("other_side")
		g.audio.located("caster",Stage.SEAM,-6.,.61)
	else:
		c.change("room")
		if index==2:
			line(13,3)
			line(13,4)
		else:line(13,2)
		send_knocks()
	room_timer=2.7
	r.save(30)

func try_key() -> void:
	if r.remaining>0. or pulse_left>0.:return
	if visits>0:
		inspect("peephole")
		stage.open_eye(self)
		reply_hold=.0
		if turns==0:line(17,1)
		return
	visits=1
	pulse_left=1.04
	hold_key()
	g.audio.located("key",Stage.SEAM,-2.,.84)
	g.audio.located("heel",Stage.DOOR,-6.,.86,12.)
	line(15,ROUTES.find(route))
	line(17)
	room_timer=1.66

func tick(dt:float) -> void:
	alert=maxf(0.,alert-dt)
	line_gain=maxf(0.,line_gain-dt)
	pulse_left=maxf(0.,pulse_left-dt)
	g.audio.is_outside=h.position.z> -303.1
	stage.road(self)
	if borrower:
		borrower.tick(dt)
		return
	if last_was_key and (not a.field.wrist.visible or a.field.device.visible):
		stage.prop_key.hide()
		last_was_key=false
	if not movable():
		h.energy=minf(1.,h.energy+dt*.143)
		if h.energy>.32:h.exhausted=false
	match c.state:
		"tray":
			stage.tag.position.z=lerpf(-.105,.222,smoothstep(.0,.79,c.t))
			if c.once(1,1.22):g.audio.located("key",TRAY,-4.,.84)
		"exchange":
			if r.close_to(BOX_FACE,18.) and c.once(1,.9):line(2,3)
			if int(c.t*.38)!=memory_id:
				memory_id=int(c.t*.38)
				g.audio.located("bell",BOX_FACE,-6.,1.23,42.)
		"listen":play_sample(dt)
		"line":
			if c.once(1,3.1):g.audio.located("knock",h.position+h.basis.z*2.,-7.,.71)
			if r.remaining<=0.:chase(false,true)
		"footsteps","returning":
			var across:bool=c.state=="returning"
			if r.close_to(goal(),4.68) or (across and h.position.z< -284.):refuge(across)
			else:hunter.update(self,dt)
		"nhan":
			if r.close_to(F1,4.8) and c.once(1,.45):g.audio.located("breath",F1,-9.,.94)
		"library","reverse","monitor":
			if h.position.x<71. and c.once(1,.5):
				g.audio.located("caster",stage.streaks.position,-3.,.83,37.)
				line(7,2)
			if r.close_to(stage.streaks.position,8.) and c.once(2,1.):
				g.audio.play("page",-7.,.56,true)
				a.field.double.position=Vector3(45.4,.05,-111.94)
				a.field.double.rotation.y=.04
				a.field.double.show()
			if h.position.x<44. or h.position.z< -119.:a.field.double.hide()
			if c.state=="monitor" and r.close_to(TV_FACE,4.36):
				a.field.double.hide()
				c.change("tape")
				r.save(27)
				g.audio.play("static",-16.,.81)
		"imprint":
			seal_t=maxf(.0,seal_t-dt)
		"peephole":
			reply_hold=maxf(.0,reply_hold-dt)
			stage.watch(self,dt)
		"glass":
			if c.t>2.18 and c.t<4.35:
				stage.seek(4,smoothstep(2.18,3.95,c.t))
			if c.once(1,3.84):
				g.audio.play("carbon_glass",-3.,.74)
				g.stress=.64
			if r.remaining<=0.:
				stage.close_feed()
				chase(true,true)
		"hallway":
			if h.position.z< -300. and c.once(1,.33):g.audio.located("alarm_pulse",Stage.DESK,-9.,.93,21.)
			if h.position.z< -304. and r.close_to(Stage.DESK,4.54):
				c.change("desk_call")
				r.save(30)
				wake_desk()
		"desk_call","handset","room","other_side":
			stage.room(self)
			if c.state=="desk_call" and c.once(1,1.2):g.audio.located("vibration",Stage.DESK,-5.,1.)
			if c.state=="handset":g.world.handset.inspect(true,c.t,g.settings.reduced)
			if c.state in ["room","other_side"]:
				echo_tick(dt)
				room_timer-=dt
				if room_timer<=0. and r.remaining<=0.:
					room_timer=8.4
					if c.state=="room":g.audio.located(["vibration","trunk_scratch","heel"][clue()],goal(),-6.,.82)
					else:g.audio.located("key" if (visits+turns)%2 else "caster",Stage.SEAM,-7.,.76)

func draw(ui) -> void:
	if borrower:borrower.draw(ui)
	else:display.draw(self,ui)

func rub(amount:float) -> void:
	if c.state!="imprint" or r.controls>0. or rubbed>=1.:return
	if seal_t<=0.:
		g.audio.play("carbon_rub",-7.,.77+.42*rubbed)
		seal_t=.32
	rubbed=minf(1.,rubbed+amount)
	if rubbed>=1.:
		g.audio.play("pen_drop",-8.)
		g.audio.located("wet1",h.position+h.basis.z*1.1,-6.,.8)
		r.controls=.3

func read_ticket() -> void:
	ticket_read=true
	resume("monitor")
	stage.suspended.hide()
	a.field.touch(false)
	g.audio.play("page",-7.,.79)
	a.field.double.hide()
	r.save(26)
	line(16,4)

func exchange(give:bool) -> void:
	if reply_hold>0. or c.t<.47:return
	if r.remaining>0. and turns>0:return
	r.clear_line()
	reply_hold=.86
	last_given=give
	if give:g.audio.play("pen_drop",-6.,.8)
	else:g.audio.play("carbon_glass",-4.,.92)
	var id:int
	# For the first three messages the other side remembers a specific choice,
	# then the replies form an open correspondence. No auto-ending or credit roll.
	match turns:
		0:id=int(give)
		1:id=2+int(answer=="quiet")
		2:id=4+int(not tied)
		3:id=6
		4:id=7
		_:
			id=8+posmod(2*turns+int(give)+3*ROUTES.find(route),9)
			if id==last_message:id=8+(id-7)%9
	last_message=id
	turns=mini(turns+1,1000000) if turns<1000000 else 6
	visits+=1
	stage.reposition(self)
	r.save(30)

func slip_text() -> String:
	if last_message<0:return script_text(17,3)
	return script_text(18,last_message) if last_message<8 else script_text(19,last_message-8)

func leave_eye() -> void:
	if reply_hold>0.:return
	stage.close_feed()
	r.clear_line()
	resume("other_side")
	room_timer=5.2
	a.field.touch(false)
	if turns>0:line(15,3)
	else:line(17,2)
