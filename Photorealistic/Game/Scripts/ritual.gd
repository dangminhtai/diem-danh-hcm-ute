extends Node3D

const SetPiece = preload("res://Scripts/ritual_set.gd")
const SCRIPT_TEXT = "res://Story/chapter2.txt"
const WINDOW = Vector3(50.343,12.79,-17.88)
const VOW = ["Gỡ bùa", "Giữ nguyên"]
const END_KEEP_ACTIONS = ["Thử lại lựa chọn vòng bùa", "Về màn hình chính"]
# Closed beats lock walking, not pause / journal / settings or subtle head look.
const WALK = ["torch","approach","escort","posts","seat"]

var g
var h
var stage_set:=SetPiece.new()
var script_lines:Dictionary={}
var phase:="ledge"
var t:=0.
var mark:=0
var section:=0
var index:=-1
var duration:=0.
var remaining:=0.
var speaker:=""
var caption:=""
var choice:=0
var end_choice:=0
var start:Vector3
var from_yaw:=0.
var from_pitch:=0.
var echo:=0.
var hoof:=0
var repeat_seal:=false
var follower: Array[Vector3]=[]
var last_pos:=Vector3.ZERO
var held:Node3D
var fingers:Node3D
var cuts:=[]
var controls:=0.
var look_offset:=Vector2.ZERO
var best_goal_dist:=INF
var stalled_time:=0.
var choice_rects: Array[Rect2]=[]

static func parse_text(text:String) -> Dictionary:
	var result:Dictionary={}
	var number:=0
	for raw in text.split("\n"):
		var line:=raw.strip_edges()
		if line.begins_with("["):
			number=int(line.substr(1,2))
			if number!=result.size()+1 or line.substr(3,1)!="]":return {}
			result[number]=[]
		elif number and line.contains(" — "):
			var parts:=line.split(" — ",true,1)
			if parts[0].is_empty() or parts[1].is_empty():return {}
			result[number].append(parts)
	return result

# The optional external preview file supplies text only. Never turn its prose
# into instructions or allow it to change the order of the timed interactions.
static func compatible(original:Dictionary, edited:Dictionary) -> bool:
	if original.size()!=17 or edited.size()!=original.size():return false
	for id in original:
		if not edited.has(id) or edited[id].size()!=original[id].size():return false
		for n in original[id].size():
			if original[id][n][0]!=edited[id][n][0] or edited[id][n][1].length()>210:return false
	return true

func load_lines() -> void:
	script_lines=parse_text(FileAccess.get_file_as_string(SCRIPT_TEXT))
	var base:=OS.get_executable_path().get_base_dir()
	var path:=base.path_join("chapter2.txt")
	if not FileAccess.file_exists(path):return
	var file:=FileAccess.open(path,FileAccess.READ)
	if file and file.get_length()<131072:
		var edited:=parse_text(file.get_as_text())
		if compatible(script_lines,edited):
			script_lines=edited
			return
	g.notify("Lời thoại ngoài sai định dạng. Đang dùng bản có sẵn.",5.)

func setup(game, checkpoint:int) -> void:
	g=game
	h=g.player
	mark=checkpoint
	load_lines()
	add_child(stage_set)
	stage_set.build(g)
	fingers=g.world.fingers.duplicate()
	stage_set.last.add_child(fingers)
	fingers.position=Vector3(-.22,.262,.315)
	fingers.scale=Vector3.ONE*1.37
	fingers.hide()
	held=g.world.fingers.duplicate()
	add_child(held)
	held.hide()
	g.enemy.hide()
	h.outdoor_rush=false
	h.shake=0.
	h.velocity=Vector3.ZERO
	g.nearest=""
	g.hint_time=0.
	g.save_clock=0.
	g.shock=0.
	g.stress=.25
	stage_set.torch.visible=mark<=1
	# Master & oil lantern only appear once Tài has recovered his torch and walks down the path.
	stage_set.master.visible=mark>=2 and mark<11
	stage_set.marks(clampi(mark-4,0,4),mark>=4 and mark<=7)
	if mark>=4:stage_set.master.position=SetPiece.ALTAR
	if mark>=1:g.dialogue.cancel(g)
	match mark:
		0:
			set_phase("ledge")
			hide_gear()
		1:
			place(SetPiece.LAND,.21,-.52)
			set_phase("torch")
			hide_gear()
		2:
			place(SetPiece.LAND,.18,-.06)
			set_phase("approach")
		3:
			place(SetPiece.MEET+Vector3.BACK*2.,.21,-.1)
			escort()
		4,5,6,7:
			var dest:=SetPiece.GATE if mark==4 else station(mark-5)
			place(dest,0.,0.)
			set_phase("posts")
			face(goal())
		8:
			place(station(3),0.,0.)
			set_phase("seat")
			face(goal())
		9,10:
			sit()
			if mark==10:
				enter_choice()
		11:bench()
	stage_set.pose(.5,h.position,false)

func enter_choice() -> void:
	choice=0
	set_phase("choice")
	controls=.22 if g.qa_mode!="" else .48
	index=-1
	caption=""
	speaker=""
	remaining=0.
	section=0
	freeze_rain(true)
	stage_set.master.show()
	stage_set.master.position=SetPiece.ALTAR
	stage_set.marks(4,false)
	stage_set.ignite(1.,1.,2.75,1)
	g.fade=0.

func retry_choice() -> void:
	stage_set.last.hide()
	stage_set.girl.hide()
	fingers.hide()
	save(10)
	place(SetPiece.CENTER,0.,.014)
	h.view.position.y=.98
	enter_choice()

func sync_mouse_mode() -> void:
	if g.qa_mode!="" or g.mode!="play":return
	var menu_like:=phase in ["choice","end_keep"]
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if menu_like else Input.MOUSE_MODE_CAPTURED

func release() -> void:
	freeze_rain(false)
	g.audio.hush=0.
	for fixture in stage_set.ground_lights:fixture.visible=true
	hide()
	queue_free()

func freeze_rain(stop:bool) -> void:
	for drops in g.world.weather.rain:
		var mat:ShaderMaterial=drops.multimesh.mesh.material
		mat.set_shader_parameter("frozen",stop)
		if stop:mat.set_shader_parameter("freeze_time",fmod(Time.get_ticks_msec()*.001,1024.))
	g.audio.hush=.89 if stop else 0.

func station(i:int) -> Vector3:
	var p:Vector3=SetPiece.POSTS[i]
	return Vector3(p.x+(1.36 if i<2 else -1.36),.064,p.z)

func place(p:Vector3,yaw:float,pitch:float) -> void:
	h.reset_at(p,yaw,pitch)
	h.camera.current=true

func hide_gear() -> void:
	h.flashlight=false
	h.visual(0.,0.,false)

func set_phase(next:String) -> void:
	phase=next
	t=0.
	cuts.clear()
	controls=.2
	look_offset=Vector2.ZERO
	choice_rects.clear()
	start=h.position
	from_yaw=h.rotation.y
	from_pitch=h.pitch
	h.velocity=Vector3.ZERO
	best_goal_dist=INF
	stalled_time=0.
	if next in ["approach","talk","escort","arrive","posts","dropped","invitation","seat","seated","bells","chant","light","mind","choice","keep","tear"]:
		stage_set.master.show()
	elif next in ["ledge","fall","wake","torch","call","bench","turn","empty","heels","end"]:
		stage_set.master.hide()
	if next=="end_keep":
		end_choice=0
		controls=.22 if g.qa_mode!="" else .45
	if not movable():
		h.moving=false
		h.running=false
		h.weight=0.
		hide_gear()
	else:
		h.flashlight=phase!="torch"
		g.objective_time=6.4
		g.progress_clock=0.
	sync_mouse_mode()

func aim_look(delta:Vector2) -> void:
	if g.settings.reduced or phase in ["ledge","fall","wake","turn","choice","end","end_keep"]:
		return
	look_offset.x=clampf(look_offset.x-delta.x*.0015*h.sense,-.42,.42)
	look_offset.y=clampf(look_offset.y-delta.y*.0013*h.sense,-.26,.26)

func hover_mouse(pos:Vector2) -> void:
	if phase not in ["choice","end_keep"] or choice_rects.is_empty():return
	var ui=g.interface
	var cursor:Vector2=(pos-ui.off)/ui.ratio
	for i in choice_rects.size():
		if choice_rects[i].has_point(cursor):
			if phase=="choice" and choice!=i:
				choice=i
				g.ui_sound()
			elif phase=="end_keep" and end_choice!=i:
				end_choice=i
				g.ui_sound()
			return

func click_mouse(pos:Vector2) -> bool:
	if phase not in ["choice","end_keep"]:return false
	if controls>0. or choice_rects.is_empty():return true
	var ui=g.interface
	var cursor:Vector2=(pos-ui.off)/ui.ratio
	for i in choice_rects.size():
		if choice_rects[i].has_point(cursor):
			if phase=="choice":
				choice=i
				choose(i)
			else:
				end_choice=i
				activate_ending()
			return true
	# Swallow stray clicks outside buttons on choice/ending screens to prevent accidental selection!
	return true

func activate_ending() -> void:
	if phase=="end_keep":
		if end_choice==0:retry_choice()
		else:g.to_menu()

func save(at:int) -> void:
	mark=at
	g.save_progress()

func movable() -> bool:
	return phase in WALK

func carrying_torch() -> bool:
	return phase not in ["fall","wake","torch"]

func active_seals_left() -> int:
	if phase in ["posts","dropped"]:
		return clampi(8-mark,1,4)
	return 0

func goal() -> Vector3:
	match phase:
		"torch":return SetPiece.TORCH
		"approach":return SetPiece.MEET+Vector3.UP*1.24
		"escort":return SetPiece.GATE+Vector3.UP*1.32
		"posts":return SetPiece.POSTS[clampi(mark-4,0,3)]
		"seat":return SetPiece.CENTER+Vector3.UP*.18
	return Vector3.ZERO

func goal_text() -> String:
	match phase:
		"torch":return "Nhặt lại đèn pin"
		"approach":return "Tới chỗ ánh đèn dầu"
		"escort":return "Dẫn thầy tới sân mái vòm"
		"posts":return "Dán bùa lên cột   %d / 4"%(mark-4)
		"seat":return "Ngồi vào giữa trận"
		"choice":return "Gỡ bùa hay giữ nguyên?"
		"end_keep":return "Vòng son khép lại"
		"end":return "Còn ai chưa nộp bài không?"
		"ledge","fall","wake":return "Cửa sổ tầng 4"
		"bench","turn","empty","heels":return "Đừng để nó biết…"
	return "Kẻ theo sau"

func tip() -> String:
	match phase:
		"torch":return "Nhìn xuống vệt sáng trên sân và nhấn E."
		"approach":return "Đèn dầu vừa hiện ra ở đầu lối đi. Tới gần để gọi người cầm đèn."
		"escort":return "Đi về phía mái cong, tới vệt sáng giữa hai hàng cột."
		"posts":return "Tìm dấu son sáng ở mặt trong cột. Khi lá bùa rơi, thử dán lại."
		"seat":return "Bước vào tâm vòng son dưới mái vòm rồi nhấn E."
		"choice":return "Phím 1 để gỡ, phím 2 để giữ. Có thể dùng chuột hoặc phím mũi tên rồi nhấn E."
		"end_keep":return "Bấm 1 hoặc E để quay lại khoảnh khắc lựa chọn vòng bùa."
		"end":return "Tiếng gót giày vọng từ phía khu A."
	return "Nhấn E hoặc chuột trái để đọc tiếp. Esc để tạm dừng."

func prompt() -> String:
	if not movable():return ""
	var delta:Vector3=goal()-h.camera.global_position
	if Vector2(delta.x,delta.z).length()>(2.64 if phase in ["approach","escort"] else 1.84):return ""
	if phase not in ["seat","escort"] and delta.length()>.4 and delta.normalized().dot(-h.camera.global_basis.z)<.27:return ""
	match phase:
		"torch":return "Nhặt đèn pin"
		"approach":return "Gọi bác cầm đèn"
		"escort":return "Đưa thầy vào sân"
		"posts":return "Dán lại lá bùa" if repeat_seal else "Dán lá bùa thứ %d"%(mark-3)
		"seat":return "Ngồi xuống"
	return ""

func face(p:Vector3,amount:=1.) -> void:
	var v:Vector3=p-h.camera.global_position
	if v.length_squared()<.0001:return
	var target_yaw:=atan2(-v.x,-v.z)+look_offset.x
	var target_pitch:=clampf(asin(v.normalized().y)+look_offset.y,-1.36,1.36)
	h.rotation.y=lerp_angle(h.rotation.y,target_yaw,amount)
	h.pitch=lerpf(h.pitch,target_pitch,amount)
	h.view.rotation.x=h.pitch

func shot(p:Vector3,yaw:float,pitch:float,height:=1.635) -> void:
	h.position=p
	h.rotation.y=yaw
	h.pitch=pitch
	h.view.position.y=height
	h.view.rotation.x=pitch

func cue(id:int) -> void:
	section=id
	index=-1
	advance()

func advance() -> void:
	if section==0:return
	index+=1
	if index>=script_lines[section].size():
		var old:=section
		caption=""
		speaker=""
		section=0
		remaining=0.
		finish(old)
		return
	var line=script_lines[section][index]
	speaker=line[0]
	caption=line[1]
	duration=clampf(1.25+float(caption.length())*.062,2.2,7.8)
	remaining=duration
	controls=.20
	if section==4 and index==3:
		g.audio.play("bell",-10.,1.16,true)
		g.audio.located("caster",Vector3(50.,8.,-21.),-4.,.76,32.)
		g.audio.play("slam",-16.,.74,true)
	if section==4 and index>=15:stage_set.shadow.show()
	if section==11 and index==4:g.audio.play("heel",-13.,.87,true)
	if section==12 and index==6:g.audio.play("vibration",-13.,.85)
	if section==13 and index==0:
		# Audible roll-call reply from the 39 students around the circle.
		g.audio.located("vo_far",SetPiece.CENTER+Vector3(0.,1.5,-3.2),-2.5,.94,24.)
	if section==16 and index==1:
		fingers.show()
		g.audio.play("underfloor",-12.,1.22)
		if not g.settings.reduced:h.shake=.043
	if section==17 and index==0:
		# Play actual recorded cô Trang voiceover ("Còn ai chưa nộp bài không?") from Wing A!
		var len_vo:float=g.audio.streams["vo_teacher"].get_length()
		g.audio.located("vo_teacher",h.position+Vector3(0.,1.6,12.),-1.2,1.,38.)
		duration=maxf(duration,len_vo+.45)
		remaining=duration

func finish(id:int) -> void:
	match id:
		2:
			set_phase("torch")
			save(1)
		3:
			set_phase("approach")
			save(2)
		4:
			escort()
			save(3)
		5:
			set_phase("posts")
			save(4)
			stage_set.marks(0,true)
		6:
			stage_set.reflection.hide()
			set_phase("posts")
			repeat_seal=true
			stage_set.marks(3,true)
			face(goal())
		7:
			set_phase("seat")
			save(8)
		8:set_phase("bells")
		9:set_phase("light")
		10:cue(11)
		11:cue(12)
		12:
			enter_choice()
			save(10)
		13:
			# Branching Ending B ("Giữ nguyên") — wait forkeep animation to settle into end_keep.
			pass
		15:set_phase("turn")
		16:set_phase("heels")
		17:set_phase("end")

func escort() -> void:
	stage_set.shadow.hide()
	set_phase("escort")
	follower.clear()
	last_pos=h.position
	stage_set.master.position=SetPiece.MEET
	stage_set.down_glow.visible=false
	stage_set.master.rotation.y=PI

func post() -> void:
	var count:=mark-3
	g.audio.play("page",-7.,1.2)
	if count==4 and not repeat_seal:
		set_phase("dropped")
		stage_set.reflection.show()
		place(station(3)+Vector3(-.27,0,.18),-1.4,-.68)
		hide_gear()
		stage_set.marks(3,false)
		cue(6)
		return
	stage_set.marks(count,count<4)
	if count==2:
		g.audio.play("breaker",-10.,.8)
		g.world.blackout=.24 if g.settings.reduced else .91
	elif count==3:
		g.audio.located("caster",SetPiece.POSTS[2]+Vector3.RIGHT,-6.,.54)
		if not g.settings.reduced:h.shake=.039
	elif count==4:
		stage_set.ignite(0.,0.,0.,0)
		set_phase("invitation")
		cue(7)
		return
	save(4+count)
	g.objective_time=5.4
	controls=.32

func sit() -> void:
	place(SetPiece.CENTER,0.,.014)
	set_phase("seated")
	stage_set.master.position=SetPiece.ALTAR
	h.view.position.y=.99
	stage_set.ignite(0.,0.,0.,0)
	g.audio.play("page",-7.,.76)
	cue(8)

func bench() -> void:
	freeze_rain(false)
	stage_set.reveal()
	stage_set.down_glow.show()
	place(SetPiece.BENCH+Vector3(.18,0,1.88),.31,.04)
	set_phase("bench")
	h.view.position.y=.38
	g.fade=1.
	g.stress=.21
	cue(15)

func choose(which:int) -> void:
	if phase!="choice" or controls>0.:return
	if which==0:
		set_phase("tear")
		g.audio.play("page",-4.,.64)
		g.audio.play("bell",-8.,1.43,true)
		g.stress=.93
		if not g.settings.reduced:g.shock=.6
		cue(14)
	else:
		set_phase("keep")
		g.audio.play("bell",-8.,.88,true)
		cue(13)

func key(k:int) -> bool:
	if phase=="choice":
		match k:
			KEY_1,KEY_KP_1:choose(0)
			KEY_2,KEY_KP_2:choose(1)
			KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D:
				choice=1-choice
				g.ui_sound()
			KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER:choose(choice)
			_:return false
		return true
	if phase=="end_keep":
		match k:
			KEY_1,KEY_KP_1:
				end_choice=0
				activate_ending()
			KEY_2,KEY_KP_2:
				end_choice=1
				activate_ending()
			KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_S,KEY_A,KEY_D:
				end_choice=1-end_choice
				g.ui_sound()
			KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER:
				activate_ending()
			_:return false
		return true
	if k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		use()
		return true
	if k==KEY_R or (k==KEY_F and (not movable() or phase=="torch")):return true
	return false

func use() -> void:
	if controls>0.:return
	if phase=="choice":
		choose(choice)
		return
	if phase=="end_keep":
		activate_ending()
		return
	if phase=="end":
		g.to_menu()
		return
	if section>0 and section not in [1,13,14]:
		advance()
		return
	if prompt().is_empty():
		g.hint_time=4.
		g.objective_time=maxf(g.objective_time,4.)
		return
	match phase:
		"torch":
			stage_set.torch.hide()
			g.audio.play("click",-9.)
			set_phase("call")
			cue(3)
		"approach":
			set_phase("talk")
			cue(4)
		"escort":
			set_phase("arrive")
			cue(5)
		"posts":post()
		"seat":
			sit()
			save(9)

func once(id:int,at:float) -> bool:
	if t<at or id in cuts:return false
	cuts.append(id)
	return true

func follow(dt:float) -> bool:
	var delta:Vector3=h.position-last_pos
	if delta.length()>.22:
		follower.append(last_pos)
		last_pos=h.position
	if follower.size()<6:return false
	var target:Vector3=follower[0]
	target.y=.057
	var next:=stage_set.master.position.move_toward(target,dt*6.3)
	stage_set.master.position=next
	if next.distance_to(target)<.12:follower.pop_front()
	return true

func step() -> void:
	if phase=="approach":echo=.172

func fall(dt:float) -> void:
	match phase:
		"ledge":
			var a:=smoothstep(0.,1.75,t)
			shot(start.lerp(WINDOW,a),lerp_angle(from_yaw,0.,a),lerpf(from_pitch,-.74,a))
			if once(1,.85):g.audio.play("wet2",-10.,.84)
			if t>1.84 and g.narration_time<=0.:
				g.dialogue.cancel(g)
				set_phase("fall")
		"fall":
			if once(1,0.):
				g.audio.play("underfloor",-6.,1.47)
				stage_set.behind.show()
			# [01] Glance into the remaining jagged glass shard on the upper-left window frame
			# where a pale face looms right beside Tài's ear, rather than spinning 180 deg backward.
			var a:=smoothstep(.0,.38,t)-smoothstep(.58,.92,t)
			if g.settings.reduced:a=0.
			shot(WINDOW,.28*a,lerpf(-.74,.14,a))
			if t<.91:return
			if once(2,.91):
				stage_set.behind.hide()
				cue(1)
			var v:=maxf(0.,t-.91)
			var dy:=minf(12.73,4.905*v*v)
			var p:=WINDOW.lerp(SetPiece.LAND,minf(v/1.63,1.))
			p.y=WINDOW.y-dy+sin(minf(1.,v/.53)*PI)*.36
			shot(p,0.,-.72-.46*smoothstep(.2,1.25,v))
			held.visible=v>.49 and v<1.34
			held.global_transform=h.camera.global_transform*Transform3D(Basis(Vector3.BACK,.48),Vector3(.13,.07,-.25))
			g.fade=smoothstep(.85,1.41,v)
			if v>=1.62:
				held.hide()
				g.audio.play("slam",-6.,.61,true)
				g.audio.play("wet1",-6.,.68)
				g.fade=1.
				section=0
				caption=""
				g.stress=.12
				place(SetPiece.LAND,PI,.98)
				set_phase("wake")
		"wake":
			g.fade=1.-smoothstep(.61,1.87,t)
			var a:=smoothstep(1.89,4.,t)
			shot(SetPiece.LAND,lerp_angle(PI,.23,a),lerpf(1.14,-.61,a),lerpf(.17,1.62,a))
			if once(1,1.47):cue(2)
			if t<4.:controls=.35
		"call":
			# Keep looking down the wet path while unseen footsteps splash behind; master reveals on finish(3).
			face(SetPiece.MEET+Vector3.UP*1.2,minf(1.,dt*1.9))

func action(dt:float) -> void:
	match phase:
		"talk":
			var p:=SetPiece.MEET+Vector3(.23,.0,2.04)
			h.position=start.lerp(p,smoothstep(0.,.72,t))
			stage_set.master.position=SetPiece.MEET
			var pos:=SetPiece.MEET+Vector3.UP*(.08 if index>=15 else 1.29)
			if index>=15:pos.z+=1.32
			face(pos,minf(1.,dt*4.))
			if index==3:stage_set.lamp.rotation.z=sin(t*10.)*.36
		"arrive":
			var p:=SetPiece.GATE+Vector3(.64,0,-1.63)
			stage_set.master.position=stage_set.master.position.move_toward(p,dt*4.2)
			face(stage_set.master.position+Vector3.UP*1.21,minf(1.,dt*3.))
		"dropped":
			h.view.position.y=1.63-.83*smoothstep(.17,.95,t)
			face(stage_set.reflection.position,minf(1.,dt*6.))
			if index>0:stage_set.reflection.hide()
		"invitation":face(SetPiece.CENTER+Vector3.UP*.3,minf(1.,dt*3.))
		"seated","bells","chant","light","mind","choice","keep","tear":
			rite(dt)
		"bench":
			g.fade=1.-smoothstep(1.67,3.38,t)
			h.view.position.y=.38+.84*smoothstep(2.,4.,t)
			if t<3.56:controls=.24
			face(stage_set.girl.position+Vector3(0.,.54,0.),minf(1.,dt*3.))
		"turn":
			var a:=0. if g.settings.reduced else (smoothstep(.2,1.44,t)-smoothstep(2.09,3.14,t))
			if g.settings.reduced:
				g.fade=smoothstep(.4,1.15,t)-smoothstep(1.65,2.45,t)
			shot(start,from_yaw+a*PI,from_pitch-.083*a,1.22)
			if once(1,1.42):
				stage_set.girl.hide()
				stage_set.curl.hide()
			if t>3.23:
				if g.settings.reduced:g.fade=0.
				set_phase("empty")
				cue(16)
		"empty":
			if index>0:
				face(SetPiece.BENCH+Vector3(-.22,.32,.4),minf(1.,dt*4.))
				fingers.position.z=move_toward(fingers.position.z,.773,dt*.8)
		"heels":
			face(Vector3(50.,2.,-19.),minf(1.,dt*1.93))
			for i in 3:
				if once(i,.48+i*1.09):
					g.audio.located("heel",h.position+Vector3(1.,0,9.-3.*i),-6.+i,.94)
					hoof+=1
			if once(4,3.59):cue(17)
			g.fade=smoothstep(4.95,7.05,t)
		"end","end_keep":
			g.fade=1.

func rite(dt:float) -> void:
	var soft:bool=g.settings.reduced
	match phase:
		"seated":
			h.view.position.y=lerpf(1.6,.94,smoothstep(0.,1.1,t))
			face(SetPiece.ALTAR+Vector3.UP*1.29,minf(1.,dt*3.))
			if once(1,.67):g.audio.play("page",-9.,.96)
			if once(2,1.21):g.audio.play("page",-11.,.74)
		"bells":
			for i in 3:
				if once(i,.22+i*.71):g.audio.play("bell",-10.,1.16-i*.11,true)
			stage_set.ignite(0.,0.,0.,ceili(16.*smoothstep(0.,1.76,t)))
			if t>=2.31:
				freeze_rain(true)
				set_phase("chant")
				cue(9)
		"chant":
			stage_set.ignite(.038+.064*index,0.,0.,16)
			h.view.position.y=.98
		"light":
			var force:=smoothstep(0.,.76,t)
			if once(0,.01):g.audio.play("overload",-13.,.63,true)
			if once(1,3.):g.audio.play("underfloor",-13.,.74,true)
			if once(2,4.):g.audio.play("knock",-12.,.7)
			stage_set.ignite(force,smoothstep(4.,4.82,t),5.45 if t>=3. else 0.,16)
			g.stress=.29+.2*force
			face(SetPiece.ALTAR+Vector3(-.67,1.03,0),dt*2.)
			if t>=5.:
				set_phase("mind")
				cue(10)
		"mind":
			var proximity:=clampi(index-5,0,6) if section==12 else 0
			stage_set.ignite(.93,1.,5.45-.45*proximity,16-ceili(2.5*proximity))
			g.stress=.4+proximity*.046
			var look:=0. if soft else ((.21*sin(t*.24)+.17 if section!=12 else .0)+look_offset.x)
			h.rotation.y=lerp_angle(h.rotation.y,look,minf(1.,dt*2.7))
			h.pitch=lerpf(h.pitch,.014+look_offset.y,minf(1.,dt*2.7))
			h.view.rotation.x=h.pitch
			if section==10 and index>=15 and once(0,0.):
				g.audio.play("beat",-9.,.8)
				if not soft:h.shake=.023
			if section==11 and index==4 and once(1,0.):
				g.audio.located("wet0",h.position+Vector3.LEFT,-9.)
		"choice":
			g.stress=.62
			stage_set.ignite(.96,1.,2.75,1)
		"keep":
			# Branching Ending B: the array holds, 39 figures recede into the rain, fade into end_keep.
			stage_set.ignite(lerpf(.96,.18,smoothstep(.2,2.4,t)),1.,2.75+smoothstep(.35,2.45,t)*4.2,maxi(0,1-int(t>1.2)))
			g.stress=move_toward(g.stress,.18,dt*.4)
			g.fade=smoothstep(1.45,2.75,t)
			if t>=2.95 and section==0:
				freeze_rain(false)
				caption=""
				speaker=""
				set_phase("end_keep")
		"tear":
			if once(3,.28):g.audio.play("overload",-9.,.7)
			var a:=smoothstep(.1,1.31,t)
			stage_set.ignite(1.,1.,2.76-2.49*a,0)
			stage_set.master.position=SetPiece.ALTAR+Vector3.BACK*a*.59
			g.fade=smoothstep(.75 if soft else 1.02,1.35,t)
			if t>=2.67:
				bench()
				save(11)

func tick(dt:float) -> void:
	t+=dt
	controls=maxf(0.,controls-dt)
	g.save_clock=maxf(0.,g.save_clock-dt)
	g.hint_time=maxf(0.,g.hint_time-dt)
	g.objective_time=maxf(0.,g.objective_time-dt)
	g.blink=move_toward(g.blink,0.,dt*2.25)
	if phase not in ["keep","tear","heels","end","end_keep","fall","wake","bench","turn"]:
		g.fade=move_toward(g.fade,0.,dt*1.54)
	if phase=="ledge":g.dialogue.tick(g,dt)
	# Keep wet rain footsteps across all outdoor & covered-court walking beats.
	g.audio.is_outside=phase in ["fall","wake","torch","call","approach","talk","escort","posts","seat"]
	if echo>0.:
		echo-=dt
		if echo<=0.:g.audio.located("wet3",h.position+h.basis.z*1.54,-9.,1.22)
	if section:
		remaining-=dt
		if remaining<=0.:advance()
	var following:=false
	if movable():
		look_offset=Vector2.ZERO
		h.tick(dt,g.stress,true,g.auto_walk,g.qa_vector,g.qa_fast,g.qa_low)
		var d_goal:float=h.position.distance_to(goal())
		if d_goal<best_goal_dist-.8:
			best_goal_dist=d_goal
			stalled_time=0.
		else:
			stalled_time+=dt
		if phase=="torch":hide_gear()
		if phase=="escort":following=follow(dt)
		if phase=="posts" and stage_set.master.position.distance_to(SetPiece.ALTAR)>.09:
			stage_set.master.position=stage_set.master.position.move_toward(SetPiece.ALTAR,dt*2.68)
			following=true
	else:
		look_offset=look_offset.move_toward(Vector2.ZERO,dt*.35)
		h.visual(dt,g.stress,false)
		fall(dt)
		action(dt)
	g.world.tick(dt,h.camera.global_position)
	var focus:Vector3=follower[0] if following and not follower.is_empty() else h.position
	if phase=="posts" and following:focus=SetPiece.ALTAR
	stage_set.pose(dt,focus,following)
	if phase=="talk" and index in [9,10]:stage_set.head.rotation.x=.42

func draw_ending_screen(ui, tag_label:String, headline:String, body_text:String, actions:Array) -> void:
	choice_rects.clear()
	ui.tag(tag_label,120,196,ui.TEAL if phase=="end_keep" else ui.RED)
	ui.txt(headline,112,306,68,ui.WHITE,ui.BOOK)
	ui.line(120,348,960,348,Color(ui.FOG,.28))
	ui.paragraph(body_text,122,412,860,25,ui.FOG,ui.BOOK,1.45)
	for i in actions.size():
		var y:=632+i*66
		var box:=Rect2(101,y-36,640,54)
		choice_rects.append(box)
		var active:bool=end_choice==i
		ui.menu_row(ui,actions[i],123,y,active,27)
		ui.keycap(str(i+1),735,y,38,ui.GOLD if active else ui.ASH)
	ui.right("↑ ↓  hoặc  Chuột   Chọn        E / Enter   Xác nhận",1480,836,18,ui.FOG,ui.FONT)

# Unvoiced lines are essential text; voiced lines (window & teacher) play real audio.
func draw_hud(ui) -> void:
	choice_rects.clear()
	if phase=="ledge" and g.narration_time>0.:ui.subtitle(g.narration)
	if phase=="end_keep":
		draw_ending_screen(ui,
			"KẾT THÚC NHÁNH   ·   GIỮ NGUYÊN ẤN BÙA",
			"Vòng son khép lại",
			"Tiếng chân trần lùi dần vào màn mưa ngoài rìa sân. Lá bùa giữ Tài bình an tới sáng, nhưng cậu không bao giờ biết người đã đỡ lấy mình dưới chân tòa A5 là ai.",
			END_KEEP_ACTIONS)
		return
	if phase=="end":
		ui.center(goal_text(),800,433,40,ui.WHITE,ui.BOOK)
		ui.center("E    Về màn hình chính",800,761,20,ui.FOG,ui.FONT)
		return
	if movable():
		var hint:bool=g.hint_time>0.
		var auto_remind:bool=g.settings.assist and stalled_time>24. and fmod(stalled_time-24.,38.)<6.5
		var show_banner:bool=hint or auto_remind or g.objective_time>0.
		if show_banner:
			ui.rect(56,57,3,56,ui.GOLD)
			ui.txt(g.location_title(),79,72,14,ui.FOG,ui.wide)
			ui.objective(ui,goal_text())
			if hint or auto_remind:
				ui.paragraph(tip(),78,154,596,26,ui.GOLD,ui.Type.HAND,1.2)
		var prompt_text:=prompt()
		ui.reticle("court" if prompt_text!="" else "",prompt_text)
		var show_pin:bool=(g.settings.assist and (g.objective_time>0. or phase in ["approach","escort"] or stalled_time>14.)) or hint
		if show_pin and prompt_text.is_empty():
			ui.waypoint(g.project_marker(goal(),true),ui.GOLD,false)
		if phase=="posts":
			var gy:=206 if (show_banner and (hint or auto_remind)) else (136 if show_banner else 58)
			for i in 4:
				var pos:=Rect2(81+i*35,gy,20,60)
				ui.draw_texture_rect(SetPiece.GLYPH,pos,false,Color.WHITE if i<mark-4 else Color(1,1,1,.23))
		if phase!="torch":ui.shortcuts()
		if g.save_clock>0.:ui.right("ĐÃ LƯU",1538,76,14,Color(ui.TEAL,minf(1.,g.save_clock*1.4)),ui.wide)
	if phase in ["seated","bells","chant","light","mind","choice","keep","tear"]:
		var amount:=smoothstep(0.,.63,t) if phase=="seated" else 1.
		var singed:=phase in ["choice","keep","tear"] or section==12
		var drop:=smoothstep(.0,.29,t) if phase=="tear" else 0.
		var p:=Rect2(750+drop*97,-300+436*drop+amount*392-238,100,300)
		ui.draw_texture_rect(SetPiece.GLYPH,p,false,Color(.68,.36,.27,1.-drop) if singed else Color.WHITE)
		if singed:
			var base:=p.end
			var heat:=1.-drop
			for i in 25:
				var w:float=heat*(1.+10.*pow(1.-i/25.,2.)+3.1*absf(sin(i*3.9)))
				var q:=Vector2(base.x-2.5*i,base.y-w)
				ui.rect(q.x-2.5,q.y,2.8,w,Color("261311"))
				ui.rect(q.x-2.5,q.y-1.2,2.8,1.3,Color("e96025"))
			if not g.settings.reduced:
				for i in 7:
					var f:=fmod(.65*t+i*.376,1.)
					ui.draw_circle(base+Vector2(-6.-i*4.+sin(f*8.)*6.,-9.-83.*f),1.85*(1.-f),Color("ff9a43"))
	if phase=="choice":
		ui.panel(Rect2(432,642,736,156),Color("080e10eb"),9,Color(ui.FOG,.22),1)
		ui.center("Tay cô ấy vẫn còn nắm ngón út của mình.",800,691,25,ui.WHITE,ui.BOOK)
		for i in 2:
			var x:=492+330*i
			var btn:=Rect2(x-18,718,276,62)
			choice_rects.append(btn)
			var active:bool=choice==i
			var color:Color=ui.GOLD if active else ui.FOG
			if active:ui.panel(btn,Color("152224"),7,Color(ui.GOLD,.45),1)
			ui.keycap(str(i+1),x,759,43,color)
			ui.txt(VOW[i],x+62,758,26,ui.WHITE if active else ui.FOG,ui.BOLD)
		ui.center("1 / 2  ·  ← →  ·  Chuột     Chọn           E / Enter     Xác nhận",800,842,17,ui.FOG,ui.FONT)
	if caption.is_empty():return
	# For the voiced final line [17], respect the player's subtitle toggle just like Chapter 1!
	if section==17 and not g.settings.subtitles:return
	var ghost:=speaker in ["Giọng con gái","Cô gái","Cả lớp"]
	var color:Color=ui.TEAL if ghost else (ui.GOLD if speaker=="Thầy pháp" else ui.FOG)
	if speaker=="Giọng phụ nữ":color=Color("f4bbb0")
	var face_font:Font=ui.Type.HAND if ghost else ui.FONT
	var px:=32 if ghost else 24
	var limit:=1040
	var block:=face_font.get_multiline_string_size(caption,HORIZONTAL_ALIGNMENT_CENTER,limit,px)
	var show_tag:bool=speaker!="Tài"
	var top_pad:=38 if show_tag else 16
	var w:=clampf(block.x+84,420.,limit+88.)
	var box:=Rect2(800-w*.5,786-block.y-top_pad,w,block.y+top_pad+24)
	# Match Chapter 1's rounded dark translucent subtitle pill (radius = 9).
	ui.panel(box,Color("080e10e6"),9)
	if show_tag:
		var label_txt:="TÀI  ·  NGHĨ" if speaker=="Tài (nghĩ)" else speaker.to_upper()
		ui.center(label_txt,800,box.position.y+25,14,color,ui.wide)
	ui.draw_multiline_string(face_font,Vector2(800-limit*.5,box.position.y+top_pad+face_font.get_ascent(px)),
		caption,HORIZONTAL_ALIGNMENT_CENTER,limit,px,-1,Color("e1e8dd") if ghost else ui.WHITE)
	if section not in [1,13,14,17] and controls<=0.:
		ui.center("E   Tiếp tục",800,842,16,Color(ui.FOG,.78),ui.FONT)
