extends Node3D
# The three taps survive both the change of district and checkpoint reload.
# Positions are actual exterior positions. State alone never moves Tài.
const PALM=preload("res://UI/print_palm.svg")
const Kit=preload("res://Scripts/relay_set.gd")
const AID=Kit.AID
const HANDLE=Kit.HANDLE
const MIX=Kit.MIX
const CUT=Kit.CUT
const GATE=Kit.GATE
const GRILLE=Kit.GRILLE
const BIKES=Kit.BIKES
const PA=Kit.PA
const FADE=[5.12,4.28,3.71]
const SPEED=[3.67,4.72,5.37]
const LEVER=AID+Vector3(-.29,.27,.36)
const BOARD=MIX+Vector3(0,1.27,.41)
const RADIO=MIX+Vector3(.62,1.36,.24)
const SWITCH=CUT+Vector3(.0,1.31,-.49)
const KEY=CUT+Vector3(-.324,1.21,-.267)
const GATE_SLIP=GATE+Vector3(-.17,1.36,0)
const BARS=GRILLE+Vector3.UP*1.32
const LINE=[2,0,1]
const PAINT=["df935a","72c9c4","b8ad84"]
const SAVE_POINTS={
	15:Vector3(42.,.063,-63.85),16:Vector3(96.4,.04,-88.1),
	17:Vector3(103.2,.034,-88.54),18:Vector3(103.9,.034,-88.57),
	19:Vector3(142.82,.048,17.55),20:Vector3(143.,.04,17.32),
	22:Vector3(226.21,.046,-26.04)}
const NextCall=preload("res://Scripts/callback.gd")
var calling:NextCall
var c
var r
var h
var g
var field:=Kit.new()
var rolls:=0
var lift:=0.
var last_pump:=-1.
var freed:=0.
var progress:=0
var selected:=0
var flipped:=false
var errors:=0
var hint_time:=0.
var chase:=false
var fear:=0.
var cooldown:=0.
var lure:=0.
var target:=-1
var trigger:=-1.
var counts:=[0,0,0]
var bursts:=[.0,.0,.0]
var correct:=0
var inspected:=false
var siren:=0.
var siren_at:=0
var locked:=false
var gate_x:=3
var gate_y:=-2
var gate_bad:=0
var following:Array[Vector2]=[]
var lateral:=0.
var reply_delay:=-1.
var echo_count:=0
var gestures:=0
var point:=0.
var active:=false
var signal_clock:=0.
var route_turn:=false
var bearing_timer:=0.
var current_bearing:=Vector3.ZERO
var radio_light:=0.
var chase_beats:=0
var last_beat:=-1
var rattles:=0
var reaction:=""
var reaction_time:=0.
var watching:=0.
var away_time:=0.
var knock_origin:=Vector3.ZERO
var visual_knocks:=false
var last_speaker:=-1
var next_breath:=0.
var scratch_wait:=-1.
var cover_time:=0.
var hiding:=false
var aimed_index:=-1

func setup(owner_,at:int) -> void:
	c=owner_
	r=c.r
	h=c.h
	g=c.g
	add_child(field)
	if at>=13:deploy()
	if at<15:return
	# Versions before 1.0.8 stored marks 15–17 inside the old copy of D1.
	# Their positions are under the dome. Resume with the decoded slip.
	var old:Array=g.profile.active().get("at",[])
	if at<=17 and old.size()==5 and old[0]<7000:at=15
	begin(at,true)

func deploy() -> void:
	correct=(int(c.intervals[0]/100)+int(c.intervals[1]/100))%3
	field.build(c.scene,correct,r.kept)
	field.pilot.light_energy=.05

func begin(at:int,restoring:bool) -> void:
	active=true
	c.scene.last_page.hide()
	c.scene.seat_row(false)
	c.scene.near_lamp.light_energy=.16
	c.scene.far_lamp.light_energy=.21
	c.scene.lapis.hide()
	g.audio.hush=.09
	g.enemy.hide()
	if restoring:
		var anchor:Vector3=SAVE_POINTS.get(at,BIKES[correct]+Vector3.FORWARD*2.32)
		r.place(anchor,0.,-.1)
		r.mark=at
	rolls=3 if at>=17 else 0
	lift=1. if at>=17 else 0.
	freed=7. if at>=17 else 0.
	progress=3 if at>=18 else 0
	field.crank.visible=at<=16
	field.pump.visible=at>=17
	field.receiver.visible=at<18
	field.keys.visible=at<20
	field.raise_box(lift,0.)
	field.actor_tick(0.,freed,h.camera.global_position)
	for plug in field.plugs:plug.visible=at<18
	if at>=19:power_off()
	if at>=21:
		field.ticket.hide()
		locked=true
		field.lids[correct].rotation.x=0.
	match at:
		15:
			c.change("wire")
			if not restoring:
				r.clear_line()
				c.line(5)
				r.save(15)
		16:c.change("lever")
		17:c.change("panel")
		18:c.change("test")
		19:c.change("key")
		20:c.change("bikes")
		21:c.change("ticket")
		22:at_gate(false)
		_:
			if at>=23:continue_call(at)
	if restoring:r.face(goal())
	signal_clock=.0

func continue_call(at:int) -> void:
	calling=NextCall.new()
	add_child(calling)
	calling.setup(self,at)

func inventory() -> Array:
	var items:=["carbon"] if r.mark<18 else []
	if c.state=="pump":items.append("rod")
	if r.mark>=18:items.append("radio")
	if r.mark==20:items.append("keys")
	if r.mark>=21:items.append("ticket")
	if r.mark>=23:items.append("dorm_key")
	if r.mark>=32:items.append("duty")
	return items

func location() -> String:
	var pos:Vector3=h.position
	if calling and pos.z< -300.:return "KÝ TÚC XÁ D    ·    D1-104"
	if calling and pos.z< -108. and pos.x<42.:return "KHU B" if pos.z< -206. else "LỐI SANG THƯ VIỆN"
	if pos.x>202. and pos.z< -15.:return "CỔNG F    /    LÊ VĂN CHÍ"
	if pos.x>155. and pos.z> -16.:return "NHÀ XE SINH VIÊN"
	if pos.x>85. and pos.x<155. and pos.z> -10.:return "SÂN BÓNG"
	if pos.x>83. and pos.z< -81. and pos.z> -127.:return "KHU F    /    F1"
	if pos.x>72. and pos.z< -44. and pos.z>= -81.:return "TRUNG TÂM VIỆT ĐỨC"
	if pos.x>27. and pos.x<69. and pos.z< -36. and pos.z> -81.:return "SÂN MÁI VÒM"
	return g.world.campus.PLACES[g.world.campus.nearest(Vector2(pos.x,pos.z))][0].to_upper()

func bike_at() -> int:
	var index:=0
	for i in 3:
		if r.flat(h.position-BIKES[i])<r.flat(h.position-BIKES[index]):index=i
	return index

func box_pos(i:int) -> Vector3:
	return BIKES[i]+Vector3(0,1.051,-.75)

func goal() -> Vector3:
	if calling:return calling.goal()
	match c.state:
		"wire":return AID+Vector3(-.51,.82,-.33)
		"lever":return HANDLE
		"pump":return LEVER
		"panel","patch":return BOARD
		"take":return RADIO
		"test":return PA[0]+Vector3.UP*1.68
		"run","cut":
			if not route_turn:return Vector3(144.,1.14,-85.62)
			return SWITCH
		"key":return KEY
		"bikes":return box_pos(bike_at())
		"open_box":return box_pos(correct)
		"ticket","join":return GATE_SLIP
		"gate":return BARS
	return h.position

func objective() -> String:
	if calling:return calling.objective()
	match c.state:
		"wire":return "Theo dây loa tới F1"
		"lever":return "Tìm cán kích bên cuộn dây"
		"pump":return "Nâng thùng loa    %d / 3"%rolls
		"panel":return "Tới bàn âm thanh"
		"patch":return "Ngắt đường thu"
		"take":return "Cầm máy số 01"
		"test":return "R   Phát thử ba tiếng gõ"
		"run":return "Chạy dọc dãy loa" if not route_turn else "Cắt nguồn loa sân bóng"
		"cut":return "Giữ cần xuống"
		"key":return "Lấy chùm chìa trên tủ"
		"bikes":return "Tìm xe gõ tiếng thứ tư"
		"open_box":return "Lấy nửa vé bên máy 02"
		"ticket":return "Đưa vé tới cổng F"
		"join":return "Ráp hai mép vé"
		"gate":return "Ai ở bên kia cổng?"
	return "Liên thứ hai"

func tip() -> String:
	if calling:return calling.tip()
	match c.state:
		"wire":return "Dây có vạch vàng ở loa sau bàn. Qua đường nội bộ rồi đi giữa F1 và Trung tâm Việt Đức. Nhấn M để xem đường."
		"lever":return "Cán thép có tay cầm màu cam. Soi sát cuộn dây trên đất, bên trái người bị kẹt."
		"pump":return "Nhìn xuống chân thùng loa. Nhấn E khi cần đã bật lên, đủ ba lần."
		"panel","patch","take":return "Tìm bàn cạnh thùng. Soi tờ giấy từ mặt sau rồi lần theo đường từ I, II, III tới các giắc."
		"test":return "R phát lại đúng nhịp bạn gõ ở sân. Nhìn chiếc loa vừa sáng rồi chạy về phía sân bóng."
		"run","cut":return "R nhử về loa vừa qua. Nhắm loa rồi bấm T để chọn. Tránh loa gãy. Tắt đèn, giữ Ctrl sau thùng để nấp. E kéo cầu dao."
		"key":return "Chùm chìa có thẻ vàng treo ngay bên cần ngắt."
		"bikes":return "R gọi ba xe. Ghé sát từng cốp, nghe sau khi đèn tắt. V bật hoặc tắt bộ đếm tiếng."
		"open_box":return "Nhìn xuống dưới nắp thùng vừa mở. Nửa tấm vé nằm bên cạnh viên pin."
		"ticket","join":return "Cổng F ở cuối đường Lê Văn Chí. Dùng phím mũi tên ráp răng cưa và vết mực, E để ép hai nửa vé."
		"gate":return "Cổng vẫn khóa. Thử bước ngang, gõ E lên song sắt hoặc phát lại bằng R. Đếm cả tiếng từ phía mình."
	return ""

func near(p:Vector3, radius:=2.24) -> bool:
	return r.close_to(p,radius) and r.alignment(p)>.55

func prompt() -> String:
	if calling:return calling.prompt()
	if not near(goal(),2.47 if c.state=="gate" else 2.24):return ""
	match c.state:
		"lever":return "Nhặt cán kích"
		"pump":return ("Lắp cán và nâng" if not rolls else "Bơm kích") if c.t-last_pump>.52 else ""
		"panel":return "Xem bàn trộn" if freed>=7.44 else ""
		"take":return "Lấy máy 01"
		"run":return "Kéo cần xuống" if route_turn else ""
		"key":return "Lấy chìa khóa"
		"bikes":return "Mở thùng xe %d"%(bike_at()+1) if inspected and siren<=0. else ""
		"open_box":return "Lấy vé xe" if c.t>.83 else ""
		"ticket":return "Đặt vé lên kính"
		"gate":return "Gõ lên song sắt" if reply_delay<0. and c.t>1.62 else ""
	return ""

func key(k:int) -> bool:
	if calling:return calling.key(k)
	if c.state=="patch":
		match k:
			KEY_1,KEY_2,KEY_3:unplug(k-KEY_1)
			KEY_KP_1,KEY_KP_2,KEY_KP_3:unplug(k-KEY_KP_1)
			KEY_A,KEY_LEFT: selected=(selected+2)%3
			KEY_D,KEY_RIGHT: selected=(selected+1)%3
			KEY_F:
				flipped=not flipped
				g.audio.play("page",-11.,1.12)
			_:return false
		return true
	if c.state=="join":
		match k:
			KEY_A,KEY_LEFT:gate_x=maxi(-5,gate_x-1)
			KEY_D,KEY_RIGHT:gate_x=mini(6,gate_x+1)
			KEY_W,KEY_UP:gate_y=maxi(-4,gate_y-1)
			KEY_S,KEY_DOWN:gate_y=mini(4,gate_y+1)
			_:return false
		g.audio.play("carbon_rub",-17.,1.32)
		return true
	if k==KEY_V and c.state=="bikes":
		visual_knocks=not visual_knocks
		return true
	if k==KEY_T and c.state=="run":
		var aimed:=aimed_index
		if aimed>=0:transmit(aimed)
		else:g.audio.play("static",-17.,1.3)
		return true
	if k==KEY_R and r.mark>=18:
		transmit()
		return true
	return false

func use() -> void:
	if calling:
		calling.use()
		return
	if c.state=="patch":unplug(selected);return
	if c.state=="join":
		if gate_x!=0 or gate_y!=0:
			gate_bad+=1
			hint_time=1.7
			g.audio.play("wrong",-12.,.68)
			return
		r.clear_line()
		at_gate(true)
		c.line(12)
		r.save(22)
		return
	if prompt().is_empty():
		g.hint_time=5.
		return
	match c.state:
		"lever":
			field.crank.hide()
			field.pump.show()
			g.audio.play("key",-8.,.93)
			c.change("pump")
		"pump":
			rolls+=1
			last_pump=c.t
			g.audio.located("caster",AID,-5.,.63+rolls*.12)
			if rolls==3:
				c.change("panel")
				last_pump=-1.
				r.clear_line()
				c.line(6,1)
				r.save(17)
		"panel":
			c.change("patch")
			r.clear_line()
			flipped=false
			g.audio.hush=.57
		"take":
			r.clear_line()
			field.receiver.hide()
			c.change("test")
			r.save(18)
			g.audio.play("key",-7.,1.3)
			c.line(7,1)
		"run":
			c.change("cut")
			g.audio.located("breaker",SWITCH,-4.,.62)
		"key":
			field.keys.hide()
			c.change("bikes")
			g.audio.play("key",-4.,.77)
			r.save(20)
		"bikes":
			var i:=bike_at()
			if i!=correct:
				siren=2.7
				siren_at=i
				g.audio.located("alarm_pulse",box_pos(i),-4.,.73,32.)
				g.audio.located("heel",BIKES[i]+Vector3(1.,0.,2.5),-4.,.94)
				g.hint_time=3.8
				return
			field.touch(false)
			g.audio.play("sliding_door",-9.,1.58)
			g.enemy.hide()
			siren=0.
			c.change("open_box")
			r.clear_line()
			c.line(11)
		"open_box":
			field.ticket.hide()
			field.handprint.show()
			g.audio.play("page",-8.,.72)
			g.audio.located("slam",BIKES[correct],-6.,.69)
			c.change("ticket")
			c.line(11,1)
			r.save(21)
		"ticket":
			r.clear_line()
			g.audio.play("page",-7.,.85)
			c.change("join")
		"gate":
			field.touch(false)
			reply_delay=.43
			g.audio.located("carbon_glass",BARS,-6.,.86)
			gestures+=1

func unplug(i:int) -> void:
	if c.state!="patch" or r.controls>0.:return
	selected=i
	r.controls=.24
	if not flipped or i!=LINE[progress]:
		errors+=1
		progress=0
		hint_time=2.47
		for plug in field.plugs:plug.show()
		g.audio.play("wrong",-9.,.72)
		g.audio.located("heel",MIX+Vector3(-3.6+minf(errors,3.),.0,1.),-6.,.69)
		field.feedback_hand.show()
		field.feedback_hand.position.x=MIX.x-.84+.13*minf(errors,3.)
		g.stress=.53
		return
	field.plugs[i].hide()
	progress+=1
	g.audio.play("key",-9.,1.+.12*progress)
	if progress==3:
		field.feedback_hand.hide()
		g.audio.hush=.01
		h.flashlight=true
		c.change("take")
		g.audio.located("overload",MIX,-11.,.71,25.)

func aimed_speaker() -> int:
	var best:=.966
	var index:=-1
	for i in PA.size():
		var head:Vector3=PA[i]+Vector3.UP*2.
		var dot:float=r.alignment(head)
		if dot>best and r.close_to(head,29.) and g.world.clear_between(h.camera.global_position,head):
			best=dot
			index=i
	return index

func transmit(manual:=-1) -> void:
	if cooldown>0. or not c.movable():return
	var span:=float(c.intervals[0]+c.intervals[1])*.001
	match c.state:
		"test","run","cut":
			if c.state=="test":
				c.change("run")
				chase=true
				g.enemy.visible=true
				g.enemy.position=MIX+Vector3(4.72,.03,2.27)
				g.enemy.repath=0.
				r.clear_line()
				c.line(8)
			# Aim for a speaker already passed so the player can break away.
			var best:=INF
			target=0
			for j in PA.size():
				var d:float=r.flat(h.position-PA[j])
				var passed:bool=PA[j].z<h.position.z-2.4 if j>1 else (h.position.x>PA[j].x+1.8 or route_turn)
				if passed and d<best and j!=Kit.DEAD_PA:
					target=j
					best=d
			if manual>=0:target=manual
			if target==Kit.DEAD_PA:
				g.audio.play("static",-9.,.82)
				cooldown=.63
				return
			lure=maxf(FADE[g.settings.difficulty],span+1.)
			# A repeated call from the same pole only holds it through the recording.
			if last_speaker==target:lure=span+.53
			elif manual>=0:lure+=.85
			last_speaker=target
			g.enemy.repath=0.
			cooldown=lure+2.06
			trigger=0.
			last_beat=-1
		"bikes":
			trigger=0.
			counts=[0,0,0]
			inspected=false
			scratch_wait=-1.
			cooldown=span+3.31
		"gate":
			if reply_delay>=0.:return
			reply_delay=.0
			gestures=3
			cooldown=span+2.15
			echo_count=0
		_:
			g.audio.play("static",-16.,1.16)
			return
	field.touch(true)
	radio_light=.32
	g.audio.play("click",-7.,1.12)

func power_off() -> void:
	field.breaker.rotation.x=1.72
	for bulb in field.pole_lights:bulb.light_energy=0.
	field.cabinet_lamp.light_energy=.54

func step_beat(age:float) -> int:
	var v:=0
	if age>=.16:v=1
	if age>=.16+c.intervals[0]*.001:v=2
	if age>=.16+(c.intervals[0]+c.intervals[1])*.001:v=3
	if age>=.97+(c.intervals[0]+c.intervals[1])*.001:v=4
	return v

func behind_cases() -> bool:
	if h.standing or h.flashlight or h.moving:return false
	for p in g.world.F1_CASES:
		if r.close_to(p,2.15) and not g.world.clear_between(g.enemy.position+Vector3.UP*1.45,h.position+Vector3.UP*.87):
			return true
	return false

func hunt(dt:float) -> void:
	var e=g.enemy
	if not route_turn and (h.position.x>=141.6 or h.position.z> -79.):
		route_turn=true
		g.objective_time=5.
		c.line(8,1)
	lure=maxf(.0,lure-dt)
	var chasing:=lure<=0.
	aimed_index=aimed_speaker() if cooldown<=0. else -1
	var hidden_now:=chasing and behind_cases()
	if hidden_now:cover_time+=dt
	else:cover_time=maxf(0.,cover_time-dt*.45)
	hiding=hidden_now and cover_time<2.65
	if hiding and cover_time<=dt:g.audio.play("breath",-15.,.86)
	var dest:Vector3=h.position if chasing else PA[target]
	if trigger>=0.:
		trigger+=dt
		var n:=mini(3,step_beat(trigger))
		if n>last_beat and n>0:
			last_beat=n
			g.audio.located("carbon_tap",PA[target]+Vector3.UP*1.4,-1.,.84+.04*n,49.)
			radio_light=.22
	for j in PA.size():
		var bulb:OmniLight3D=field.pole_lights[j]
		if j==Kit.DEAD_PA:
			bulb.light_energy=0.
			continue
		bulb.light_energy=.82 if chasing or j!=target else 2.47+radio_light*18.
	e.repath-=dt
	var direction:Vector3=e.find_way(dest)
	var gap:float=r.flat(dest-e.position)
	var rate:float=SPEED[g.settings.difficulty] if chasing else 6.63
	if gap>.45 and not hiding:
		e.position+=direction*minf(gap,rate*dt)
		e.rotation.y=lerp_angle(e.rotation.y,atan2(direction.x,direction.z),1.-exp(-dt*12.))
		e.gait+=dt*rate*2.84
		if floori(e.gait/PI)!=chase_beats:
			chase_beats=floori(e.gait/PI)
			g.audio.located("heel",e.position,-4.,.85+.09*(chase_beats%2),25.)
	e.elapsed+=dt
	e.animate(dt)
	var close:float=r.flat(e.position-h.position)
	fear=1.-smoothstep(.95,15.,close)
	g.stress=lerpf(.33,.94,fear)
	var capture_radius:=1.27 if chasing else (.81 if target>0 else 0.)
	if not hiding and close<capture_radius and g.world.clear_between(e.position+Vector3.UP,h.position+Vector3.UP):
		g.death_reason="Tiếng loa ngay sau gáy"
		g.caught()
		return
	if c.state!="cut":return
	if not r.close_to(SWITCH,2.63):
		field.breaker.rotation.x=0.
		c.change("run")
		return
	field.breaker.rotation.x=smoothstep(0.,1.06,c.t)*1.72
	if c.t<1.09:return
	e.hide()
	chase=false
	g.stress=.19
	power_off()
	g.audio.play("breaker",-5.,.63)
	g.audio.play("static",-14.,.67)
	c.change("key")
	r.clear_line()
	c.line(9)
	r.save(19)

func investigate(dt:float) -> void:
	siren=maxf(.0,siren-dt)
	if c.state=="bikes":
		if r.close_to(BIKES[0],14.) and c.once(3,0.):
			c.line(10)
			c.line(10,1)
		if trigger>=0.:trigger+=dt
		for i in 3:
			var count:=mini(step_beat(trigger),3)
			if i==correct and step_beat(trigger-1.42)==4:count=4
			if count>counts[i]:
				counts[i]=count
				if count==4:
					g.audio.located("carbon_tap",box_pos(i),-11.,.61,9.)
					scratch_wait=.36
				else:
					bursts[i]=.26
					g.audio.located("carbon_tap",box_pos(i),-8.,1.,29.)
			bursts[i]=maxf(0.,bursts[i]-dt)
			var alarm:=siren>0. and i==siren_at
			field.brakes[i].light_energy=2.4+2.*sin(siren*21.) if alarm else (.38+bursts[i]*18.)
		if scratch_wait>=0.:
			scratch_wait-=dt
			if scratch_wait<0.:g.audio.located("trunk_scratch",box_pos(correct),-12.,1.,8.)
		if trigger>0. and counts[correct]==4:inspected=true
		if siren>0.:
			var e=g.enemy
			e.show()
			e.position=BIKES[siren_at]+Vector3(0.,0.,1.55+siren*1.67)
			e.rotation.y=PI
			e.gait+=dt*9.
			e.elapsed+=dt
			e.animate(dt)
		else:g.enemy.hide()
	if c.state=="open_box":field.lids[correct].rotation.x=1.38*smoothstep(.0,.72,c.t)
	if c.state=="ticket":
		field.handprint.visible=c.t<1.46 and not locked
		field.lids[correct].rotation.x=1.38*(1.-smoothstep(.82,1.26,c.t)) if not locked else 0.
		if not locked and c.once(14,.82):g.audio.located("wet0",BIKES[correct],-4.,.64)
		field.gate_lamp.light_energy=2.6+1.2*cos(c.t*3.6)

func at_gate(fresh:bool) -> void:
	c.change("gate")
	field.slip.hide()
	field.copy_ink.show()
	field.double.position=field.grill.to_global(Vector3(0.,.0,-3.41 if fresh else -.59))
	field.double.show()
	if fresh:g.audio.play("caster",-8.,.76)
	g.stress=.42

# Let the gate finish speaking before the ticket slot comes to life.
func live_gate(dt:float) -> void:
	var local:Vector3=field.grill.to_local(h.position)
	following.append(Vector2(c.t,local.x))
	while following.size()>1 and following[1].x<c.t-.52:following.pop_front()
	if point<=.01:lateral=following[0].y
	if rattles>0:
		respond_at_gate(dt,local)
		if not reaction.is_empty() and reaction_time>2.8 and r.remaining<=0.:
			continue_call(0)
			return
		if reaction.is_empty() and reaction_time>9. and absf(r.alignment(BARS))<=.62:
			reaction="turn"
			field.double.hide()
			field.rail_hand.show()
			reaction_time=0.
	if field.double.visible:
		field.mirror(dt,.56,lateral,h.camera.global_position,point)
		if reaction=="stay":
			field.double.get_node("Chest/Head").rotation.x+=.69*smoothstep(.53,1.6,reaction_time)
	field.gate_beam.light_energy=smoothstep(.0,1.47,c.t)*(3.8+sin(c.t*1.4))
	field.rear.light_energy=1.73+radio_light*6.
	if c.once(1,1.21):g.audio.located("step3",field.double.position,-4.,.74)
	if r.close_to(GRILLE,6.2) and c.once(2,1.76):c.line(13)
	if reply_delay<0.:return
	reply_delay-=dt
	if reply_delay>0.:return
	if gestures<3:
		g.audio.located("carbon_glass",field.double.position,-5.,.75)
		radio_light=.26
		reply_delay=-1.
		return
	if echo_count<3:
		g.audio.located("carbon_glass",field.double.position,-4.,.76+.07*echo_count)
		radio_light=.28
		reply_delay=c.intervals[echo_count]*.001 if echo_count<2 else .84
		echo_count+=1
		return
	g.audio.play("carbon_tap",-3.,.54)
	g.audio.located("wet4",h.position+h.basis.z*1.26,-4.,.87)
	radio_light=.46
	if rattles==0:
		knock_origin=h.position
		c.line(14)
		c.line(14,1)
	point=1.
	gestures=0
	echo_count=0
	reply_delay=-1.
	rattles+=1

# Resolve once per visit. Leaving wins over the glance needed to run away.
func respond_at_gate(dt:float,local:Vector3) -> void:
	reaction_time+=dt
	if not reaction.is_empty():return
	var gaze:float=r.alignment(BARS)
	var retreat:float=r.flat(h.position-GRILLE)-r.flat(knock_origin-GRILLE)
	if retreat>2.25:
		reaction="flee"
		g.audio.play("static",-8.,.78)
		c.line(14,3)
		c.line(14,4)
	elif gaze<-.24 or away_time>0.:
		away_time+=dt
		if away_time<.85 and gaze<.25:return
		reaction="turn"
		field.double.hide()
		field.rail_hand.position.x=clampf(roundf(local.x*5.)*.2+.2,-2.6,2.6)
		field.rail_hand.show()
		g.audio.located("caster",field.rail_hand.global_position,-5.,1.37)
	elif gaze>.62:
		watching+=dt
		if watching<5.5:return
		reaction="stay"
		lateral+=-.88 if lateral>0. else .88
		g.audio.play("static",-12.,1.24)
		c.line(14,2)
	if not reaction.is_empty():reaction_time=0.

func tick(dt:float) -> void:
	signal_clock+=dt
	bearing_timer-=dt
	cooldown=maxf(0.,cooldown-dt)
	radio_light=maxf(0.,radio_light-dt)
	hint_time=maxf(0.,hint_time-dt)
	g.audio.is_outside=true
	if not active:return
	field.view_hand(dt,h.camera,g.settings.reduced)
	if r.close_to(MIX,72.):field.actor_tick(dt,freed,h.camera.global_position)
	if calling:
		calling.tick(dt)
		return
	if c.state in ["lever","pump"] and signal_clock>=next_breath:
		next_breath=signal_clock+2.94+.38*sin(signal_clock)
		g.audio.located("breath",field.crew.position+Vector3.UP,-14.,1.09,7.)
	if c.state in ["wire","lever","pump","panel"]:
		lift=move_toward(lift,rolls/3.,dt*.92)
		var a:=sin(PI*clampf((c.t-last_pump)/.51,.0,1.))
		field.raise_box(lift,a)
		field.beacon.light_energy=1.82+maxf(0.,cos(signal_clock*8.))*1.18
	match c.state:
		"wire":
			field.pilot.light_energy=.32+1.32*absf(sin(c.t*4.2))
			if c.once(1,.52):g.audio.located("carbon_tap",Kit.LEAD[0],-1.,.92)
			if c.once(2,.52+c.intervals[0]*.001):g.audio.located("carbon_tap",Kit.LEAD[0],-1.,1.01)
			if c.once(3,.52+(c.intervals[0]+c.intervals[1])*.001):g.audio.located("carbon_tap",Kit.LEAD[0],-1.,1.16)
			if r.close_to(AID,17.) and c.once(4,.0):
				g.audio.located("caster",AID,-4.,.79,25.)
				c.line(5,1)
			if r.close_to(AID,4.7):
				c.change("lever")
				r.save(16)
				c.line(6)
		"panel":
			freed+=dt
			if c.once(5,2.43):c.line(6,2)
			if c.once(6,4.91):c.line(6,3)
			if c.once(9,6.31):c.line(6,4)
			if c.once(10,9.14):
				c.line(6,5)
				c.line(6,6)
				c.line(6,7)
		"patch":
			g.stress=move_toward(g.stress,.28,dt*.11)
		"run","cut":hunt(dt)
		"key":
			if c.once(7,1.97):c.line(9,1)
			if c.once(8,1.63):g.audio.located("alarm_pulse",BIKES[0],-6.,.87,39.)
		"bikes","open_box","ticket":investigate(dt)
		"gate":live_gate(dt)

func draw(ui) -> void:
	if calling:
		calling.draw(ui)
		return
	if c.state=="patch":
		draw_panel(ui)
		return
	if c.state=="join":
		draw_ticket(ui)
		return
	if c.state in ["run","cut"]:
		if hiding:
			ui.center("Nó dừng lại…" if cover_time<1.78 else "Nó đang vòng qua!",800,523,21,ui.FOG,ui.BOOK)
		elif c.state=="run" and cooldown<=0.:
			var aimed:=aimed_index
			if aimed>=0:
				var hint:="Mất tín hiệu" if aimed==Kit.DEAD_PA else "T   Phát ở loa %02d"%(aimed+1)
				ui.center(hint,800,523,21,ui.GOLD,ui.BOLD)
		if fear>.08:
			var opacity:=fear*.36
			ui.rect(-120,0.,1840.,900.,Color(.26,.03,.0,opacity))
			ui.draw_arc(Vector2(800.,436.),54.,.12*PI,.88*PI,30,Color(ui.RED,opacity*2.),4.,true)
		if c.state=="cut":
			ui.rect(657,473,286,7,Color("141415"))
			ui.rect(657,473,286*minf(1.,c.t/1.09),7,ui.GOLD)
	if c.state in ["test","run","cut","bikes","gate"]:
		var prompt:="Phát lại" if cooldown<=.0 else "Nạp   %.1f s"%cooldown
		if c.state=="run" and lure>0.:prompt="Đang nhử    %.1f s"%lure
		ui.panel(Rect2(1231,781,307,61),Color("061113dd"),6)
		ui.keycap("R",1247,823,38,ui.TEAL if cooldown<=0. else ui.FOG)
		ui.txt(prompt,1305,822,21,ui.WHITE,ui.BOLD)
	if c.state=="bikes" and r.close_to(BIKES[bike_at()],27.):
		ui.center("V   Ẩn bộ đếm" if visual_knocks else "V   Hiện bộ đếm âm thanh",800,128,18,ui.FOG,ui.FONT)
		if siren>0.:ui.center("Nó nghe thấy rồi.",800,260,29,ui.RED,ui.BOOK)
		if not visual_knocks:return
		ui.panel(Rect2(484,144,632,72),Color("061113eb"),5)
		for i in 3:
			var x:=510+209*i
			ui.txt("0"+str(i+1),x,188,22,ui.GOLD if i==bike_at() else ui.FOG,ui.BOLD)
			for j in 4:
				ui.rect(x+47+j*27,170,18,21,ui.TEAL if j<counts[i] else Color("374043"))
	if c.state=="open_box" and c.t>.42:
		ui.center("MÁY 02      /      NHÂN       ·       PIN ĐÃ THÁO",800,195,18,ui.GOLD,ui.wide)
	if c.state=="gate" and radio_light>0.:
		ui.draw_arc(Vector2(800,450),25.+(1.-radio_light)*51.,0,TAU,48,Color(ui.GOLD,radio_light*2.),2.,true)

# The mirrored stencil and the patch leads are drawn from the actual socket map.
func draw_panel(ui) -> void:
	ui.rect(-1600,-800,4800,2500,Color("030809df"))
	ui.panel(Rect2(224,71,1152,740),Color("102021"),11,Color("506060"),2)
	ui.tag("F1     /     BÀN THỬ LOA",281,130,ui.TEAL)
	ui.txt("Ngắt đường thu",278,201,48,ui.WHITE,ui.BOOK)
	ui.right("%d   /   3"%progress,1314,185,26,ui.GOLD,ui.BOLD)
	ui.rect(286,230,1028,281,Color("cac1a4"))
	ui.draw_texture_rect(ui.page_texture,Rect2(286,230,1028,281),false,Color(.4,.35,.3,.21))
	var deep:=Color("282e2d")
	for j in 3:
		var order:int=LINE[j]
		var x:float=484.+316.*(j if flipped else 2-j)
		var end:float=484.+316.*(order if flipped else 2-order)
		var y:=339.+j*43.
		ui.center(["I","II","III"][j],x,285,33,deep,ui.BOLD)
		var cable:=PackedVector2Array([Vector2(x,296),Vector2(x,y-15),Vector2(x+27,y),Vector2(end-27,y),Vector2(end, y+16),Vector2(end,493)])
		var ink:Color=[Color("823727"),Color("1c464c"),Color("56512d")][j]
		ui.draw_polyline(cable,Color("e1d6b7"),13.,true)
		ui.draw_polyline(cable,ink,5.,true)
		ui.draw_circle(cable[-1],8.,ink)
		ui.draw_circle(cable[0],5.,ink)
	if not flipped:
		ui.rect(286,230,1028,281,Color("1726298a"))
		ui.panel(Rect2(585,336,430,56),Color("071717f4"),5)
		ui.center("F    Soi từ mặt sau",800,373,25,ui.GOLD,ui.BOLD)
	for i in 3:
		var x:=484+316*i
		var active_socket:=field.plugs[i].visible
		ui.draw_circle(Vector2(x,588),55.,Color("060a0b"))
		ui.draw_arc(Vector2(x,588),57.,0.,TAU,48,ui.GOLD if selected==i else Color("5f6e6f"),4.,true)
		if active_socket:ui.draw_circle(Vector2(x,588),40.,Color(PAINT[i]))
		ui.center(str(i+1) if active_socket else "×",x,602,36,deep if active_socket else ui.TEAL,ui.BOLD)
	if hint_time>0.:
		# A wet print forms on the far side of the slip. Each mistake brings it closer.
		var stain:=smoothstep(.0,1.28,hint_time)
		var size:=minf(135.+errors*34.,242.)
		var y_pos:=256.+(1.-stain)*38.
		ui.draw_texture_rect(PALM,Rect2(1150.-errors%3*44.,y_pos,size*.71,size),false,Color(.39,.036,.016,.53*stain))
		var msg:="Rít loa! Bắt đầu lại từ I." if flipped else "Nét hằn đang bị ngược."
		if errors>=3 and flipped:msg="Lần dây I từ trái sang phải. Nó tới giắc 3."
		ui.center(msg,800,705,24,Color("ffb498"),ui.BOLD)
	elif not flipped:
		var line:Array=r.script_lines[24][0]
		ui.center(line[0]+"  ·  "+line[1],800,705,22,ui.WHITE,ui.FONT)
	else:ui.center("Lần theo từng dây từ I, II, III xuống giắc. Rút theo thứ tự ấy.",800,705,23,ui.WHITE,ui.FONT)
	ui.center("F   Lật giấy       1  2  3   Rút giắc       ←  →   Chọn       E   Rút",800,772,20,ui.FOG,ui.FONT)

func draw_ticket(ui) -> void:
	ui.rect(-1600,-800,4800,2500,Color("030b0de8"))
	ui.tag("CỔNG F    /    ĐỐI CHIẾU",279,132,ui.TEAL)
	ui.txt("Hai nửa vé",275,214,59,ui.WHITE,ui.BOOK)
	var paper:=Color("d0c4a3")
	var ink:=Color("29312e")
	var stamp:=Color("902f24")
	var aligned:=gate_x==0 and gate_y==0
	var shape:=PackedVector2Array()
	for i in 15:shape.append(Vector2([0,17,6,-12,-18,9,28,3,-6,8,-21,19,-6,-17,0][i],i*27.))
	for i in 2:
		var dx:=gate_x*24. if i else 0.
		var dy:=gate_y*21. if i else 0.
		var offset:=Vector2(800+dx,265+dy)
		var poly:=shape.duplicate()
		var edge:float=388. if i else -388.
		poly.append(Vector2(edge,378))
		poly.append(Vector2(edge,.0))
		for j in poly.size():poly[j]+=offset
		ui.draw_colored_polygon(poly,paper if not i else Color("c1b795"))
		poly.append(poly[0])
		ui.draw_polyline(poly,ui.TEAL if aligned else ink,2.4,true)
		var x:=offset.x+edge*.53
		ui.center("VÉ GIỮ XE    /    F",x,offset.y+55,24,ink,ui.BOLD)
		ui.center("014",x,offset.y+156,62,ink,ui.BOOK)
		ui.center("VÀO",x,offset.y+237,41,stamp,ui.BOLD)
		ui.center("02 : 14",x,offset.y+312,31,ink,ui.FONT)
		ui.draw_arc(offset+Vector2(.0,181.),77.,PI*(1.5 if i else .5),PI*(2.5 if i else 1.5),48,stamp,5.,true)
		ui.draw_arc(offset+Vector2(.0,181.),69.,PI*(1.5 if i else .5),PI*(2.5 if i else 1.5),48,stamp,2.,true)
	if aligned:ui.center("Hai dấu VÀO trùng khít.",800,783,25,ui.TEAL,ui.BOLD)
	elif hint_time>0.:ui.center("Đưa hai nửa dấu đỏ thành một vòng tròn.",800,783,24,ui.GOLD,ui.FONT)
	ui.center("W A S D   hoặc   ↑ ↓ ← →    Dịch nửa phải         E    Ép vé",800,847,23,ui.FOG,ui.FONT)

# The HUD arrow turns at the same corners as the path on M.
func bearing() -> Vector3:
	var p:=goal()
	if r.close_to(p,7.) or g.world.clear_between(h.position+Vector3.UP,p+Vector3.UP*.5):return p
	if bearing_timer<=0. or current_bearing==Vector3.ZERO:
		bearing_timer=.36
		var route:PackedVector2Array=g.guide.route_from(h.position,p)
		current_bearing=p
		for j in range(mini(38,route.size()-1),0,-1):
			var turn:=Vector3(route[j].x,1.04,route[j].y)
			if g.world.clear_between(h.position+Vector3.UP,turn):
				current_bearing=turn
				break
	return current_bearing
