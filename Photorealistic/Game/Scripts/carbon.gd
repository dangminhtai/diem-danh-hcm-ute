extends Node3D

const SetPiece=preload("res://Scripts/carbon_set.gd")
const TABLE=SetPiece.TABLE
const LAST=SetPiece.LAST
const SILL=SetPiece.SILL
const GLASS=SetPiece.GLASS
const PHONE=SetPiece.PHONE
const BUNK=SetPiece.BUNK
const PEN=TABLE+Vector3(-.26,.83,.09)
const PAGE=LAST+Vector3.UP*.84
const START=TABLE+Vector3(0,0,1.65)
const DESK_START=LAST+Vector3(0,0,1.32)
const DEFAULT_BEATS=[360,770]
const VOICES={51:"alarm",60:"hold_door",70:"missed",71:"sorry",72:"inside",80:"room"}
const SLOW=[1.64,1.21,.92]
const GRACE=[2.45,1.66,1.17]
const STILL=[2.48,3.05,3.47]
const DISTANT=[5.85,4.47,3.87]
var r
var g
var h
var scene:=SetPiece.new()
var state:="desk"
var t:=0.
var cues:=[]
var intervals:=DEFAULT_BEATS.duplicate()
var taps:=0
var last_tap:=-10.
var last_note:=-10.
var gaze:=0.
var risk:=0.
var watcher:=0.
var started:=false
var glances:=0
var gaze_age:=0.
var warning:=0.
var row:=0
var strokes:=0.
var rubbing:=0.
var on_back:=false
var pulse:=0.
var answer:=-1.
var under_bed:=-1.
var next_call:=0.
var heard_echo:=0
var intrusion:=0.
var knock_count:=0
var finished:=false

func setup(ritual, checkpoint:int) -> void:
	r=ritual
	g=r.g
	h=r.h
	add_child(scene)
	scene.build(r)
	r.stage_set.altar.hide()
	r.stage_set.heel_path.hide()
	r.stage_set.trail.hide()
	r.stage_set.prints.hide()
	r.stage_set.bells.hide()
	r.stage_set.pursuit.hide()
	g.enemy.hide()
	g.stress=.17
	g.audio.hush=.38
	h.flashlight=false
	intervals=g.profile.active().get("knocks",DEFAULT_BEATS).duplicate()
	if checkpoint<=12:
		if checkpoint==12:r.place(START,0.,-.35)
		else:r.face(PEN,.18)
		change("desk")
		return
	if checkpoint<=14:
		scene.seat_row(true)
		if checkpoint==13:
			r.place(TABLE+Vector3(-1.44,0,.18),.31,-.08)
			change("cross")
			line(2,2)
		else:
			r.place(DESK_START,0.,-.51)
			change("sheet")
		return
	scene.make_room()
	scene.last_page.hide()
	scene.near_lamp.light_energy=.16
	scene.far_lamp.light_energy=.18
	if checkpoint==15:
		r.place(DESK_START,0.,.01)
		change("door")
	else:
		r.place(SILL+Vector3(-.12,0,-2.01),.87,-.13)
		scene.swing(0.)
		if checkpoint==16:
			change("phone")
			r.face(PHONE)
		else:
			change("visitor")
			r.face(GLASS)

func change(next:String) -> void:
	state=next
	t=0.
	cues.clear()
	r.controls=.16
	r.stalled_time=0.
	r.best_goal_dist=INF
	g.hint_time=0.
	g.objective_time=5.65
	if not movable():
		h.velocity=Vector3.ZERO
		h.weight=0.
		h.running=false
		h.moving=false
		h.flashlight=false
		h.visual(0.,0.,false)

func once(n:int, time:float) -> bool:
	if t<time or n in cues:return false
	cues.append(n)
	return true

func line(part:int, n:=0) -> void:
	r.say(17+part,n)

func is_voiced(part:int, n:int) -> bool:
	return VOICES.has(part*10+n)

func line_duration(part:int, n:int, duration:float) -> float:
	var id:int=part*10+n
	if not VOICES.has(id):return maxf(2.53,duration)
	var sound:String="vo_"+str(VOICES[id])
	var at:Vector3={51:h.camera.global_position,60:GLASS+Vector3.BACK,70:PHONE,71:PHONE,72:BUNK,80:GLASS+Vector3.BACK*.36}[id]
	var voice:AudioStreamPlayer3D=g.audio.located(sound,at,-1.1 if part!=7 else -2.1,1.,22.)
	if id in [70,71]:
		voice.attenuation_filter_cutoff_hz=3200
		voice.attenuation_filter_db=-19.
	return maxf(1.71,g.audio.streams[sound].get_length()+.48)

func movable() -> bool:
	return state not in ["reply","rub","call"]

func can_aim() -> bool:
	return state not in ["rub","call"]

func indoors() -> bool:
	return state in ["phone","call","visitor","inside","ajar"] or (state=="enter" and h.position.z<SILL.z)

func show_pin() -> bool:
	if state in ["ajar","visitor","inside"]:return g.hint_time>0.
	if state=="cross" and watcher>0.:return false
	return true

func goal() -> Vector3:
	match state:
		"desk","reply":return PEN
		"cross","sheet","rub":return PAGE
		"door","visitor","ajar":return GLASS
		"enter":return SILL+Vector3(-.12,1.1,-2.25)
		"phone","call":return PHONE
		"inside":return BUNK
	return h.position

func objective() -> String:
	match state:
		"desk":return "Gõ ba tiếng lên bàn"
		"reply":return "Nghe tiếng đáp"
		"cross":
			if watcher>0.:return "Tắt đèn. Đứng yên."
			return "Đến bàn cuối sân"
		"sheet":return "Xem tờ giấy than"
		"rub":return "Đọc liên thứ hai"
		"door":return "Tìm tiếng báo thức"
		"enter":return "Bước vào D1-104"
		"phone","call":return "Điện thoại trên bàn"
		"visitor":return "Nghe phía ngoài cửa"
		"inside":return "Tiếng gõ dưới giường"
		"ajar":return "Tay nắm đang hạ xuống"
	return "Liên thứ hai"

func tip() -> String:
	match state:
		"desk","reply":return "Tới bàn có đèn vàng cạnh ghế đá. Nhấn E ba lần theo một nhịp bạn nhớ được."
		"cross":return "Đi giữa hai hàng áo trắng. Khi nghe gót giày hoặc thấy cả lớp ngẩng lên, tắt đèn và thả phím di chuyển. Chờ họ cúi xuống."
		"sheet","rub":return "Dùng thân bút miết qua nét hằn. Di chuột ngang hoặc nhấn E cho từng dòng."
		"door":return "Đến gần cánh cửa dưới biển số phòng. Để ý chiếc áo sau ô kính."
		"enter":return "Đi hẳn qua ngưỡng cửa. Chiếc bàn quen ở cuối phòng bên trái."
		"phone","call":return "Nhìn xuống điện thoại còn nguyên dưới giường tầng, cạnh đồng hồ đỏ."
		"visitor":return "Đứng sát cửa, nhắm vào ô kính rồi gõ đáp."
		"inside":return "Rọi xuống gầm giường bên cạnh cửa, phía chiếc đồng hồ."
		"ajar":return "Chốt vẫn cài. Mỗi lần mình gõ, người ngoài cửa lại gõ theo. Còn cái tay vừa thò ra thì sao?"
	return ""

func prompt() -> String:
	if not movable() or not r.close_to(goal(),2.08) or r.alignment(goal())<.56:return ""
	match state:
		"desk":return "Gõ bằng đuôi bút" if taps==0 else ("Gõ thêm hai tiếng" if taps==1 else "Gõ tiếng cuối")
		"sheet":return "Lấy tờ giấy than"
		"door":return "Vặn tay nắm"
		"phone":return "Xem điện thoại" if t>.85 else ""
		"visitor":return "Gõ lên kính" if finished else ""
		"inside":return "Nhìn dưới gầm giường" if t>1.68 and r.remaining<=0. else ""
		"ajar":return "Gõ thử lần nữa"
	return ""

func key(k:int) -> bool:
	if state=="rub" and k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
		if r.controls<=0.:use()
		return true
	if k==KEY_F and not movable():return true
	return false

func use() -> void:
	if state=="rub":
		if row<3:rub(1.)
		elif not on_back:
			on_back=true
			r.clear_line()
			g.audio.play("page",-7.,.84)
			r.controls=1.35
		else:
			r.clear_line()
			line(5)
			scene.make_room()
			scene.last_page.hide()
			scene.seat_row(false)
			scene.near_lamp.light_energy=.16
			scene.far_lamp.light_energy=.18
			g.audio.play("caster",-12.,.74,true)
			change("door")
			r.save(15)
		return
	if state=="call":
		if t>6.2 and r.remaining<=0.:
			scene.cell.show()
			g.audio.play("key",-11.,.91)
			change("visitor")
		return
	if prompt().is_empty():
		if movable():g.hint_time=4.5
		return
	match state:
		"desk":tap_pen()
		"sheet":
			change("rub")
			r.clear_line()
			g.audio.play("page",-9.,.81)
			g.audio.hush=.67
			r.controls=.53
		"door":
			g.audio.located("sliding_door",GLASS,-11.,1.17)
			change("enter")
		"phone":
			r.clear_line()
			scene.cell.hide()
			g.audio.play("vibration",-10.,.96)
			g.audio.hush=.85
			change("call")
		"visitor":
			g.audio.located("carbon_glass",GLASS,-5.,.98)
			r.clear_line()
			change("inside")
			answer=.52
			under_bed=1.67
			knock_count+=1
		"inside":
			if t<1.69:return
			if r.remaining>0. and r.section==26:return
			reveal()
		"ajar":
			if answer<0.:
				g.audio.located("carbon_glass",GLASS,-6.,.93)
				answer=.53
				knock_count+=1

func tap_pen() -> void:
	if t-last_tap<.12:return
	if taps:intervals[taps-1]=clampi(roundi((t-last_tap)*1000.),120,2500)
	last_tap=t
	scene.lapis.show()
	g.audio.located("carbon_tap",PEN,-5.,1.+.038*taps)
	taps+=1
	if taps==3:
		r.clear_line()
		change("reply")
		last_tap=0.

func rub_motion(delta:Vector2) -> bool:
	if state!="rub":return false
	if row<3 and t>.58 and r.controls<=0.:rub(absf(delta.x)/378.)
	return true

func rub(amount:float) -> void:
	if amount<=0. or row>=3:return
	if rubbing<=0.:
		g.audio.play("carbon_rub",-11.,.76+.11*row)
		rubbing=.62
	strokes+=amount
	if strokes<1.:return
	strokes=0.
	row+=1
	r.controls=.45
	if row==3:
		line(4)
		line(4,1)
		line(4,2)
		r.controls=1.15

func echo_time(i:int) -> float:
	return (.95 if state=="reply" else 1.5)+(intervals[0]*.001 if i>0 else 0.)+(intervals[1]*.001 if i>1 else 0.)

func echo_sequence() -> void:
	for i in 3:
		if once(10+i,echo_time(i)):
			heard_echo+=1
			pulse=1.
			if state=="reply":
				g.audio.located("carbon_tap",PAGE,1.75,1.+.038*i,48.)
				g.audio.play("carbon_tap",-13.,.95+.038*i,true)
			else:g.audio.located("carbon_glass",GLASS,-3.,.96+.022*i,18.)

func desk_tick(dt:float) -> void:
	var since:=t-last_tap
	scene.lapis.position.y=.822+.066*sin(PI*clampf(since/.26,0.,1.))
	scene.lapis.rotation.x=.05+1.33*(1.-smoothstep(0.,.37,since))
	if state=="desk":
		if once(1,.29):
			g.audio.located("carbon_tap",r.BENCH,-5.,.75)
			g.audio.play("click",-16.,1.38)
		if once(2,.63):g.audio.located("carbon_tap",r.BENCH,-6.,.75)
		if once(3,.86) and taps==0:line(1)
		if once(4,1.33):line(1,1)
		return
	echo_sequence()
	scene.far_lamp.light_energy=.73+3.4*pulse
	var extra:=t-echo_time(2)
	if once(13,echo_time(2)+.73):
		g.audio.located("carbon_tap",PEN,-2.,.52)
		g.audio.play("underfloor",-13.,1.32)
		scene.claw.show()
		h.shake=.02
		line(2)
	scene.claw.position.y=TABLE.y+.584+.108*smoothstep(.72,1.11,extra)-.135*smoothstep(3.2,3.56,extra)
	if once(14,echo_time(2)+1.59):line(2,1)
	if once(15,echo_time(2)+2.94):
		scene.seat_row(true)
		g.audio.located("murmur",TABLE.lerp(LAST,.43)+Vector3.UP,-4.,.92,29.)
		g.audio.play("page",-11.,.63,true)
		line(2,2)
	if extra>3.58 and r.remaining<=0.:
		scene.claw.hide()
		scene.lapis.hide()
		change("cross")
		r.save(13)
		g.audio.hush=.30

func start_watch() -> void:
	started=true
	glances+=1
	watcher=.01
	gaze_age=0.
	warning=0.
	g.audio.located("heel",h.position+Vector3(1.76,.05,-2.),-4.,.86)
	if glances==1:
		r.clear_line()
		line(3)

func crossing(dt:float) -> void:
	var diff:int=g.settings.difficulty
	var advance:float=r.flat(h.position-TABLE)
	if not started and (advance>3.06 or t>11.):start_watch()
	if watcher>0.:
		watcher+=dt
		var limit:float=SLOW[diff]
		gaze=move_toward(gaze,1.,dt*2.15/limit)
		var during:bool=watcher>limit
		if during:
			if warning==0.:
				warning=1.
				g.audio.located("heel",h.position+Vector3(-1.24,.08,-1.),-4.,.72)
			if h.moving or h.flashlight:
				risk+=dt*(1.36 if h.running else 1.)/GRACE[diff]
			else:risk=maxf(0.,risk-dt*.25)
		var here:Vector3=h.position
		var direction:=Vector3(.315,0,.95).normalized()
		# She takes one measured step even when the player holds perfectly still.
		var approach:float=(1.-smoothstep(.05,1.,risk))*(4.9-1.38*smoothstep(.36,limit+1.4,watcher))
		var side:=1. if glances%2 else -1.
		var track:Vector3=direction.rotated(Vector3.UP,-side*.185)
		var enemy=g.enemy
		enemy.visible=true
		enemy.position=here-track*(.81+approach+.26*(1.-gaze))
		enemy.rotation.y=atan2(track.x,track.z)
		enemy.elapsed+=dt
		enemy.gait+=dt*(6.2 if risk>.12 else .86)
		enemy.animate(dt)
		scene.watch.position=enemy.position+Vector3.UP*1.61+track*.92
		scene.watch.light_energy=gaze*(1.37+risk*.72)
		g.stress=minf(1.,.48+risk*.72)
		h.shake=maxf(h.shake,risk*.011)
		if risk>=1.:
			g.death_reason="Giữa hai hàng áo trắng"
			g.audio.hush=.17
			g.caught()
			return
		if watcher>limit+STILL[diff]:
			watcher=0.
			gaze_age=0.
			risk=0.
			enemy.hide()
			g.audio.play("page",-8.,.72,true)
			g.objective_time=2.77
	else:
		gaze_age+=dt
		gaze=move_toward(gaze,0.,dt*3.9)
		scene.watch.light_energy=0.
		g.stress=move_toward(g.stress,.23,dt*.48)
		if t-last_note>1.04:
			last_note=t
			g.audio.located("carbon_rub",h.position+Vector3(1.6*sin(t*8.),1.,-1.2),-18.,.81+.17*sin(t))
		if started and gaze_age>DISTANT[diff]:start_watch()
		if glances==1 and gaze_age>1.1 and once(32,0.) and r.remaining<=0.:line(3,1)
		if watcher<=0. and r.close_to(LAST,2.45):
			g.enemy.hide()
			scene.watch_class(0.,h.position,dt)
			change("sheet")
			r.save(14)
			return
	scene.watch_class(gaze,h.position,dt)

func room_tick(dt:float) -> void:
	if not scene.room:return
	scene.phone_pulse(t)
	match state:
		"door":
			g.audio.hush=.35
			if t>next_call:
				next_call=t+1.72
				g.audio.located("alarm_pulse",PHONE,-7.,1.,27.)
			if once(1,.26):g.audio.located("breaker",GLASS,-10.,.9)
		"enter":
			scene.swing(smoothstep(.0,.86,t))
			if once(2,.18):line(5,1)
			if h.position.z<SILL.z-1.68 and absf(h.position.x-SILL.x)<3. and h.position.z>SILL.z-6.22:
				change("phone")
				r.clear_line()
				line(6)
				g.audio.hush=.64
				next_call=1.79
				r.save(16)
		"phone":
			# A restored checkpoint starts with the door closed. Keep the latch shut.
			if scene.door.rotation.y>.001 and h.position.z>SILL.z-.42:
				change("enter")
				t=.87
				return
			if scene.door.rotation.y>.001 and h.position.z<SILL.z-.96:
				scene.swing(maxf(0.,scene.door.rotation.y/1.57-dt*1.67))
				if scene.door.rotation.y<=.001:
					g.audio.located("slam",GLASS,-8.,.91)
					h.shake=.016
			if once(2,2.56) and scene.door.rotation.y<=.001:line(6,1)
			if t>next_call:
				next_call=t+3.44
				g.audio.located("vibration",PHONE,-7.,.97)
		"call":
			scene.swing(0.)
			if once(1,.52):line(7)
			if once(2,2.3):line(7,1)
			if once(3,4.66):
				line(7,2)
				g.audio.located("wet2",BUNK,-12.,.61)
		"visitor":
			g.audio.hush=.81
			echo_sequence()
			if once(4,echo_time(2)+.69):line(8)
			if once(5,echo_time(2)+2.29):line(8,1)
			if t>echo_time(2)+2.37:finished=true
			scene.beyond(t,pulse,0.)
		"inside","ajar":
			if answer>=0.:
				answer-=dt
				if answer<0.:
					pulse=1.
					g.audio.located("carbon_glass",GLASS,-4.,.87)
			if under_bed>=0.:
				under_bed-=dt
				if under_bed<0.:
					g.audio.located("carbon_tap",BUNK,-3.,.57)
					scene.bedside.light_energy=1.51
					line(9)
					g.objective_time=6.
			if state=="inside":
				if t>4.5 and r.remaining<=0. and r.close_to(BUNK,1.9) and r.alignment(BUNK)>.76:reveal()
				if t>1.68 and once(21,1.68):g.audio.located("underfloor",BUNK,-9.,.88)
			else:
				intrusion=smoothstep(1.66,3.21,t)
				if once(9,1.9):
					g.audio.located("key",GLASS,-4.,.65)
					g.audio.hush=.94
				if once(10,3.28):
					g.audio.located("carbon_tap",BUNK,-4.,.53)
					g.audio.located("breath",GLASS,-11.,.92)
				if once(11,4.79):
					g.audio.hush=.38
					g.objective_time=0.
					g.stress=.26
			scene.beyond(t,pulse,intrusion)
			if state=="ajar" and intrusion>.7:
				scene.crowd_at_glass(dt,h.camera.global_position,pulse)
				if r.alignment(GLASS)>.66 and once(14,3.3):
					g.audio.located("page",GLASS,-6.,.61)
					g.audio.located("murmur",GLASS,-12.,.78)
					pulse=1.
					h.shake=.009
					if g.settings.assist:g.hint_time=0.

func reveal() -> void:
	change("ajar")
	line(9,1)
	g.stress=.83
	g.objective_time=0.
	r.save(17)

func tick(dt:float) -> void:
	t+=dt
	rubbing=maxf(0.,rubbing-dt)
	pulse=move_toward(pulse,0.,dt*4.52)
	if indoors():g.audio.is_outside=false
	if state in ["desk","reply"]:desk_tick(dt)
	elif state=="cross":crossing(dt)
	elif state=="sheet":scene.watch_class(.0,h.position,dt)
	elif state=="rub":
		if not on_back and row>=3 and r.remaining>0.:r.controls=.2
	else:room_tick(dt)
	var close_glass:bool=state in ["visitor","inside","ajar"] and r.close_to(GLASS,2.15) and r.alignment(GLASS)>.62
	h.torch.light_energy*=.087 if close_glass else (.31 if indoors() else .73)
	h.spill.light_energy*=.68 if indoors() else .78

func draw(ui) -> void:
	if state=="rub":
		draw_paper(ui)
	elif state=="call":
		ui.rect(0,0,1600,900,Color("05090d89"))
		var phone:Texture2D=g.world.handset.picture
		if phone:ui.draw_texture_rect(phone,Rect2(549,-47,502,753),false)
		if t>6.2 and r.remaining<=0.:ui.close_note("Đặt điện thoại xuống",840)
	elif state=="cross" and watcher>0. and r.remaining<=0. and (h.moving or h.flashlight):
		var msg:="Tắt đèn" if h.flashlight else "Đứng yên"
		var ink:Color=ui.GOLD if risk<.17 else ui.RED
		ui.panel(Rect2(629,115,342,54),Color("070d0ddd"),5)
		ui.center(msg,800,151,27,ink,ui.Type.HAND)
		if risk>.08:
			var opacity:=clampf(risk*.56,0.,.58)
			ui.rect(0,0,1600,900,Color(.38,.012,.009,opacity*.29))
	elif state=="reply" and pulse>0.:
		ui.draw_arc(Vector2(800,450),7.+(1.-pulse)*19.,0.,TAU,36,Color(ui.GOLD,pulse*.66),1.6,true)

func draw_paper(ui) -> void:
	ui.rect(0,0,1600,900,Color("030808ae"))
	ui.draw_set_transform(Vector2(800,397),-.029 if not on_back else .014,Vector2.ONE)
	var ink:=Color("203447")
	var faded:=Color("405465")
	var paper:=Rect2(-400,-296,800,592)
	ui.rect(-393,-284,808,599,Color("060805ca"))
	ui.rect(-415,-288,807,598,Color("203247"))
	ui.rect(-400,-296,800,592,Color("d1c7a7"))
	ui.draw_texture_rect(ui.page_texture,paper,false,Color(.64,.52,.39,.33))
	for k in 13:
		ui.draw_circle(Vector2(-380,-265+k*44),4.5,Color("302f27"))
	ui.line(-354,-263,-354,262,Color("9652508c"),1.4)
	if not on_back:
		ui.txt("A5-401     ·     MACHINE LEARNING",-321,-228,17,ink,ui.wide)
		ui.right("LIÊN  2",335,-228,19,ink,ui.BOLD)
		ui.line(-317,-201,336,-201,faded)
		ui.txt("Biên nhận trả bài",-322,-123,48,ink,ui.BOOK)
		ui.txt("Có mặt    40                         Đã thu    39",-316,-63,24,faded,ui.FONT)
		var fields:=["Bài số","Nơi nhận","Ký nhận"]
		var entries:=["40","Ký túc xá    D1-104","Tài"]
		for i in 3:
			var y:float=32.+i*86.
			ui.line(-317,y+12,326,y+12,Color(faded,.41))
			ui.txt(fields[i],-317,y,22,faded,ui.FONT)
			var amount:=1. if i<row else (strokes if i==row else .0)
			if i<=row:
				for j in 18:
					var dx:=sin(j*9.73)*7.
					var z:=y-36.+j*2.34
					ui.line(-133+dx,z,-133+amount*(443.+dx),z+cos(j)*6.,Color("30496531"),2.8)
			ui.txt(entries[i],-116,y,42,Color(ink,.033+.95*amount),ui.Type.HAND)
			if i==row:
				var x:float=-127.+strokes*438.
				ui.line(x,y-8.,x+79.,y-94.,Color("14273e"),11.)
				ui.line(x+7.,y-18.,x+62.,y-78.,Color("80899a"),1.6)
				ui.line(x,y-7.,x-7.,y+1.,Color("66503f"),4.)
		if row>=3:
			# The interrupted flourish is what Tài recognises as his own.
			var marks:=[Vector2(-157,217),Vector2(-41,205),Vector2(44,187),Vector2(92,164),Vector2(102,146),Vector2(94,142),Vector2(76,154),Vector2(40,219)]
			for j in range(1,marks.size()):ui.draw_line(marks[j-1],marks[j],ink,2.,true)
			ui.draw_line(Vector2(36,225),Vector2(29,236),ink,2.,true)
			ui.draw_line(Vector2(29,236),Vector2(166,201),ink,1.5,true)
			ui.draw_arc(Vector2(235,157),62.,.15,6.1,66,Color("873528b6"),2.1,true)
			ui.draw_arc(Vector2(235,157),57.,0.,TAU,66,Color("8735288a"),1.7,true)
			ui.center("ĐÃ TRẢ",235,165,24,Color("873528c6"),ui.BOLD)
	else:
		ui.txt("14",-297,-126,49,Color("52262794"),ui.Type.HAND)
		for i in 14:
			var x:=float(i*29-187)
			ui.line(x,-172,x-9.,-131,Color("692920bd"),2.1)
		ui.txt("Em gọi đến cuộc thứ mười bốn",-294,-14,52,Color("72271e"),ui.Type.HAND)
		ui.txt("thì anh bắt máy.",-292,60,52,Color("72271e"),ui.Type.HAND)
		for i in 14:
			ui.draw_circle(Vector2(131.+109.*sin(i*12.13),163.+41.*cos(i*6.91)),1.4+i%5,Color("71231372"))
	ui.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if r.remaining<=0.:
		if row<3:
			ui.center("Di chuột ngang để miết giấy hoặc nhấn E",800,797,23,ui.WHITE,ui.FONT)
		else:ui.close_note("Gấp lại" if on_back else "Lật mặt sau",801)
