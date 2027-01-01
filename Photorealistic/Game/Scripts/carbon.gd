extends Node3D

const SetPiece=preload("res://Scripts/carbon_set.gd")
const TABLE=SetPiece.TABLE
const LAST=SetPiece.LAST
const PEN=TABLE+Vector3(-.26,.83,.09)
const PAGE=LAST+Vector3.UP*.84
const START=TABLE+Vector3(0,0,1.65)
const DESK_START=LAST+Vector3(0,0,1.32)
const DEFAULT_BEATS=[360,770]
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
var heard_echo:=0
var relay:=preload("res://Scripts/relay.gd").new()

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
	add_child(relay)
	relay.setup(self,checkpoint)
	if checkpoint>=15:return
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

func change(next:String) -> void:
	state=next
	if relay.calling:r.sync_mouse_mode()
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

func movable() -> bool:
	if relay.calling:return relay.calling.movable()
	return state not in ["reply","rub","patch","join"]

func can_aim() -> bool:
	if relay.calling:return relay.calling.movable()
	return state not in ["rub","patch","join"]

func show_pin() -> bool:
	if relay.calling and not relay.calling.show_pin():return false
	if state=="cross" and watcher>0.:return false
	if state in ["bikes","gate"] and r.close_to(goal(),4.):return false
	return true

func goal() -> Vector3:
	if relay.active:return relay.goal()
	match state:
		"desk","reply":return PEN
		"cross","sheet","rub":return PAGE

	return h.position

func objective() -> String:
	if relay.active:return relay.objective()
	match state:
		"desk":return "Gõ ba tiếng lên bàn"
		"reply":return "Nghe tiếng đáp"
		"cross":
			if watcher>0.:return "Tắt đèn. Đứng yên."
			return "Đến bàn cuối sân"
		"sheet":return "Xem tờ giấy than"
		"rub":return "Đọc liên thứ hai"

	return "Liên thứ hai"

func tip() -> String:
	if relay.active:return relay.tip()
	match state:
		"desk","reply":return "Tới bàn có đèn vàng cạnh ghế đá. Nhấn E ba lần theo một nhịp bạn nhớ được."
		"cross":return "Đi giữa hai hàng áo trắng. Khi nghe gót giày hoặc thấy cả lớp ngẩng lên, tắt đèn và thả phím di chuyển. Chờ họ cúi xuống."
		"sheet","rub":return "Dùng thân bút miết qua nét hằn. Di chuột ngang hoặc nhấn E cho từng dòng."

	return ""

func prompt() -> String:
	if relay.active:return relay.prompt()
	if not movable() or not r.close_to(goal(),2.08) or r.alignment(goal())<.56:return ""
	match state:
		"desk":return "Gõ bằng đuôi bút" if taps==0 else ("Gõ thêm hai tiếng" if taps==1 else "Gõ tiếng cuối")
		"sheet":return "Lấy tờ giấy than"

	return ""

func key(k:int) -> bool:
	if relay.active and relay.key(k):return true
	if state=="rub" and k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
		if r.controls<=0.:use()
		return true
	if k==KEY_F and not movable():return true
	return false

func use() -> void:
	if relay.active:
		relay.use()
		return
	if state=="rub":
		if row<3:rub(1.)
		elif not on_back:
			on_back=true
			r.clear_line()
			g.audio.play("page",-7.,.84)
			r.controls=1.35
		else:
			relay.begin(15,false)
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

func tap_pen() -> void:
	if t-last_tap<.12:return
	if taps:intervals[taps-1]=clampi(roundi((t-last_tap)*1000.),120,2500)
	last_tap=t
	scene.lapis.show()
	g.audio.located("carbon_tap",PEN,-5.,1.+.038*taps)
	taps+=1
	if taps==3:
		relay.deploy()
		r.clear_line()
		change("reply")
		last_tap=0.

func rub_motion(delta:Vector2) -> bool:
	if relay.calling and state=="imprint":
		relay.calling.rub(absf(delta.x)/725.)
		return true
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
	return .95+(intervals[0]*.001 if i>0 else 0.)+(intervals[1]*.001 if i>1 else 0.)

func echo_sequence() -> void:
	for i in 3:
		if once(10+i,echo_time(i)):
			heard_echo+=1
			pulse=1.
			g.audio.located("carbon_tap",PAGE,1.75,1.+.038*i,48.)
			g.audio.play("carbon_tap",-13.,.95+.038*i,true)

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

func tick(dt:float) -> void:
	t+=dt
	rubbing=maxf(0.,rubbing-dt)
	pulse=move_toward(pulse,0.,dt*4.52)
	if relay.active:
		relay.tick(dt)
		return
	if state in ["desk","reply"]:desk_tick(dt)
	elif state=="cross":crossing(dt)
	elif state=="sheet":scene.watch_class(.0,h.position,dt)
	elif state=="rub":
		if not on_back and row>=3 and r.remaining>0.:r.controls=.2
	h.torch.light_energy*=.73
	h.spill.light_energy*=.78

func draw(ui) -> void:
	if state=="rub":
		draw_paper(ui)
	elif relay.active:relay.draw(ui)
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
		var entries:=["40","Bàn thu  A5-401","Tài"]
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
		ui.txt("F1     /     ĐỘI ÂM THANH",-300,-203,26,ink,ui.BOLD)
		ui.txt("Phiếu mượn thiết bị",-304,-130,47,ink,ui.BOOK)
		ui.txt("Giải bóng đá    •    N. ký nhận",-301,-77,24,faded,ui.FONT)
		ui.line(-305,-49,308,-49,faded)
		for i in 3:
			var x:=197.-i*197.
			var end:float=(1-relay.LINE[i])*197.
			var y:=48.+i*34.
			ui.center(["I","II","III"][i],x,16,29,ink,ui.BOLD)
			ui.draw_polyline(PackedVector2Array([Vector2(x,26),Vector2(x,y),Vector2(end,y),Vector2(end,157)]),ink,2.6,true)
		ui.txt("Vết hằn này ngược chiều…",-289,226,39,Color("671e19"),ui.Type.HAND)
	ui.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if r.remaining<=0.:
		if row<3:
			ui.center("Di chuột ngang để miết giấy hoặc nhấn E",800,797,23,ui.WHITE,ui.FONT)
		else:ui.close_note("Gấp lại" if on_back else "Lật mặt sau",801)
