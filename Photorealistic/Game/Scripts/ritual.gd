extends Node3D

const SetPiece = preload("res://Scripts/ritual_set.gd")
const Carbon = preload("res://Scripts/carbon.gd")
var carbon: Carbon
const SCRIPT_TEXT = "res://Story/chapter2.txt"
const WINDOW = Vector3(50.343,12.79,-17.88)
const VOW = ["Gỡ bùa", "Giữ nguyên"]
const END_KEEP_ACTIONS = ["Thử lại lựa chọn vòng bùa", "Về màn hình chính"]
const WALK = ["torch","approach","inspect","escort","papers","posts","rescue","pull","ankle","dropped","bell","return","seat","dawn","bench","search","empty","heels"]
const ENTRY = [Vector3(66.4,.03,-1.4),Vector3(65.75,.03,-12.),Vector3(65.75,.03,-22.85),
	Vector3(61.7,.03,-26.6), SetPiece.GLASS, SetPiece.MEET]
const COURT = Vector3(45.7,.064,-43.34)
const EXIT = Vector3(65.75,.04,-23.)
const GLASS = SetPiece.GLASS
const ALTAR = SetPiece.ALTAR
const CENTER = SetPiece.CENTER
const BENCH = SetPiece.BENCH
const TRAP = SetPiece.TRAP
const SAFE = SetPiece.SAFE
const DROP = SetPiece.DROP
const TORCH = SetPiece.TORCH
const LAND = SetPiece.LAND
const LEFT = CENTER+Vector3(-1.42,.05,-.83)
const RIGHT = CENTER+Vector3(1.43,.055,-.76)
const DISTANCE := 2.18
var priest
var route_index:=1
var glass_lit:=false
var glass_wait:=0.
var stepped:=false
var cone_time:=0.
var queue:Array[Vector2i]=[]
var trace_time:=0.
var fall_age:=0.
var arrived:=false
var reading_left:=false
var reading_right:=false
var touched:=false
var left_time:=0.
var right_time:=0.
var slide:=0.
var placing:=0.
var lag_time:=0.
var marked_post:=-1
var echo_index:=0
var held_time:=0.
var moving_out:=false
var pull_origin:=Vector3.ZERO
var fallen_at:=TRAP
var last_master:=Vector3.ZERO
var max_shift:=0.
var wrong_mark:=false
var wrong_count:=0
var get_up:=0.
var ring_delay:=0.
var ghost_hand:Node3D
var wrist:Node3D
var slip_time:=0.
var original_fog:Color
var last_chime:=-1
var early:=false
var snapped:=false
var loose_time:=0.
var grip_time:=0.
var hold_release:=false
var gaze_back:=false
var light_raised:=false
var sleeve_time:=0.
var g
var h
var stage_set:=SetPiece.new()
var script_lines:Dictionary={}
var phase:="ledge"
var t:=0.
var mark:=0
var section:=0
var index:=-1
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
var follower: Array[Vector3]=[]
var held:Node3D
var fingers:Node3D
var cuts:=[]
var controls:=0.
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

	priest=stage_set.master
	original_fog=g.world.weather.env.fog_light_color
	ghost_hand=stage_set.hand(g,self,Vector3.ZERO,1.45)
	ghost_hand.hide()
	wrist=stage_set.hand(g,self,Vector3.ZERO,.89)
	wrist.hide()
	stage_set.marks(clampi(mark-4,0,4),false)
	if mark:g.dialogue.cancel(g)
	# The actor is in the world before the glass breaks. Only loading a
	# checkpoint can reposition him without walking there.
	match mark:
		0,1,2:
			priest.spawn(ENTRY[0],ENTRY[1])
			if mark==0:set_phase("ledge")
			else:
				route_index=2
				priest.spawn(ENTRY[1],ENTRY[2])
				place(LAND,.17,-.32)
				set_phase("torch" if mark==1 else "approach")
		3:
			priest.spawn(SetPiece.MEET,COURT)
			place(SetPiece.MEET+Vector3.BACK*2.,.21,-.1)
			set_phase("escort")
		4,5,6,7:
			var i:=mark-4
			place(SetPiece.GATE if i==0 else station(i-1),0.,0.)
			priest.spawn(station(i)+Vector3(0,0,.78),SetPiece.POSTS[i])
			priest.limp=i==3
			stage_set.bells.visible=i==3
			priest.bell.visible=i!=3
			set_phase("posts")
			face(goal())
		8:
			place(station(3),0.,0.)
			priest.spawn(SAFE,ALTAR)
			priest.limp=true
			priest.bell.hide()
			stage_set.bells.show()
			set_phase("bell")
			face(goal())
		9,10:
			priest.spawn(ALTAR,CENTER)
			priest.limp=true
			sit()
			if mark==10:enter_choice()
		11:
			priest.spawn(EXIT,ENTRY[1])
			bench()
		_:
			priest.spawn(EXIT,ENTRY[1])
			stage_set.reveal()
			begin_carbon(checkpoint)
	last_master=priest.position
	priest.pose(0.)

func begin_carbon(checkpoint:int) -> void:
	quiet()
	clear_line()
	fingers.hide()
	stage_set.fallen.hide()
	stage_set.girl.hide()
	stage_set.scare.hide()
	stage_set.warm.show()
	carbon=Carbon.new()
	add_child(carbon)
	var lines:=parse_text(FileAccess.get_file_as_string("res://Story/chapter3.txt"))
	for id in lines:script_lines[id+17]=lines[id]
	set_phase("carbon")
	carbon.setup(self,checkpoint)
	h.flashlight=false
	h.visual(0.,g.stress,true)
	if checkpoint==0:save(12)

func set_phase(next:String) -> void:
	phase=next
	t=0.
	cuts.clear()
	controls=.17
	start=h.position
	from_yaw=h.rotation.y
	from_pitch=h.pitch
	best_goal_dist=INF
	stalled_time=0.
	g.objective_time=6.2
	g.hint_time=0.
	choice_rects.clear()
	if not movable():
		h.velocity=Vector3.ZERO
		h.running=false
		h.moving=false
		h.weight=0.
	if phase in ["ledge","fall","wake","torch","bench","search","empty","heels","end_keep"]:hide_gear()
	sync_mouse_mode()

func can_aim() -> bool:
	if carbon:return carbon.can_aim()
	return movable() or phase in ["wake","mind","reply","bells","chant","light","keep","tear","listen"]

func aim_look(delta:Vector2) -> void:
	if carbon and carbon.rub_motion(delta):return
	if can_aim():h.aim(delta)

func carrying_torch() -> bool:
	return mark>=2 and phase not in ["bench","search","empty","heels"]

func active_seals_left() -> int:
	return 8-mark if mark in [4,5,6,7] else 0

func close_to(pos:Vector3,threshold:=DISTANCE) -> bool:
	return flat(h.position-pos)<threshold

func flat(v:Vector3) -> float:
	return Vector2(v.x,v.z).length()

func alignment(p:Vector3) -> float:
	return (-h.camera.global_basis.z).dot((p-h.camera.global_position).normalized())

func beam(p:Vector3,cone:=.905) -> bool:
	return h.flashlight and alignment(p)>cone

func goal() -> Vector3:
	if carbon:return carbon.goal()
	match phase:
		"torch":return TORCH
		"approach":
			if route_index<3:return LAND+Vector3(.25,.14,-4.3)
			if route_index<=4 and not stepped and not glass_lit:return GLASS
			return priest.position+Vector3.UP*1.18
		"inspect":return stage_set.meeting.position
		"escort":return SetPiece.GATE+Vector3.UP*.82
		"papers":return priest.position+Vector3.UP
		"posts":return SetPiece.POSTS[mark-4]
		"rescue":return stage_set.forearm.global_position
		"pull":return SAFE+Vector3(-1.5,.25,0.)
		"ankle","dropped":return stage_set.spare.position
		"bell":return stage_set.bells.position
		"return","seat":return CENTER+Vector3.UP*.31
		"mind":return RIGHT if reading_left else LEFT
		"dawn":return CENTER+Vector3(3.2,.26,4.5)
		"bench":return stage_set.fallen.global_position
		"search","empty":return BENCH+Vector3(-.26,.46,.44)
	return h.position

func goal_text() -> String:
	if carbon:return carbon.objective()
	match phase:
		"torch":return "Nhặt lại đèn pin"
		"approach":return "Tìm người bị thương"
		"inspect":return "Soi chỗ nước vừa bắn lên"
		"escort":return "Dẫn thầy tới sân mái vòm"
		"papers":return "Nhận bốn lá bùa"
		"posts":return "Dán bùa lên cột   %d / 4"%(mark-4)
		"rescue":return "Nắm tay thầy"
		"pull":return "Kéo thầy qua vệt son"
		"ankle":return "Gỡ bàn tay khỏi chân"
		"dropped":return "Nhặt lại bùa dưới nước"
		"bell":return "Nhặt chuông ở cột thứ ba"
		"return":return "Chạy vào vòng son"
		"seat":return "Trao chuông cho thầy"
		"mind":return "Tìm hai dấu vết   %d / 2"%(int(reading_left)+int(reading_right))
		"choice":return "Gỡ bùa hay giữ nguyên?"
		"dawn":return "Bước ra khỏi vòng son"
		"end_keep":return "Vòng son khép lại"
		"bench":return "Nhặt đèn dầu bên ghế"
		"search":return "Nhìn lại phía sau" if not gaze_back else "Quay lại ghế đá"
		"empty":return "Đừng để nó thấy"
	return "Kẻ theo sau"

func tip() -> String:
	if carbon:return carbon.tip()
	match phase:
		"torch":return "Đèn nằm trong vệt sáng dưới chân cửa sổ."
		"approach":return "Nghe bên hông A5. Rọi đèn vào kính vỡ để báo người đang chạy tới."
		"inspect":return "Bật đèn bằng F rồi nhìn xuống giữa hai người."
		"escort","papers":return "Đợi thầy dưới mái. Rọi đường nếu ông bị tụt lại."
		"posts":
			if mark==5:return "Dịch sang một bên hoặc tắt đèn bằng F. Dấu son thật đứng yên."
			return "Nhìn mặt trong cột. Thầy sẽ in dấu tay lên đó."
		"rescue","pull":return "Nhấn E để nắm tay. Lùi qua vệt son về phía giữa sân. Nhấn E lần nữa để thả."
		"ankle","dropped":return "Nhìn xuống chân và nhấn E. Trong nước còn một bàn tay."
		"bell":return "Chiếc chuông đồng lăn trên nền gạch nơi thầy bị ngã."
		"return","seat":return "Tới tâm vòng. Nhìn thầy, nhấn E để đưa chuông."
		"mind":return "Rọi đèn sát nền hai bên. Sáp nến chảy về phía dấu gót."
		"choice":return "1 để gỡ, 2 để giữ. Nhấn Tab để xem sổ tay."
		"bench","search":return "Nhìn quanh ghế đá và lần theo dấu dép ướt."
		"empty":return "F tắt đèn dầu. Giữ Ctrl hoặc C để ngồi xuống."
		"dawn":return "Đi theo dấu chân trần ra khỏi vòng."
	return "Esc để tạm dừng."

func prompt() -> String:
	if carbon:return carbon.prompt()
	if not movable():return ""
	var p:=goal()
	if phase=="pull":return "Thả tay   ·   Lùi qua vệt son"
	if not close_to(p):return ""
	if phase not in ["seat","papers","ankle"] and alignment(p)<.42:return ""
	match phase:
		"torch":return "Nhặt đèn pin"
		"papers":return "Nhận bốn lá bùa" if arrived else ""
		"posts":
			if marked_post!=mark-4 or slip_time>0.:return ""
			return "Dán lá bùa thứ %d"%(mark-3)
		"rescue":return "Nắm tay thầy"
		"ankle":return "Gỡ tay" if t>.48 and h.pitch<-.22 else ""
		"dropped":return "Nhặt bùa" if t>.76 else ""
		"bell":return "Nhặt chuông"
		"seat":return "Đưa chuông và ngồi xuống" if flat(priest.position-ALTAR)<.65 else ""
		"bench":return "Nhặt đèn dầu" if t>1.35 else ""
	return ""

func say(id:int,n:=0) -> void:
	# Captions run over play. No action depends on dismissing a textbox.
	if remaining>0.:
		queue.append(Vector2i(id,n))
		return
	section=id
	index=n
	var line=script_lines[id][n]
	speaker=line[0]
	caption=line[1]
	var duration:=clampf(1.16+caption.length()*.051,1.77,5.)
	if id==13:g.audio.located("vo_far",CENTER+Vector3(0,1.5,-3.2),-2.5,.94,24.)
	if id==17:
		g.audio.located("vo_teacher",h.position+Vector3(0,1.6,12),-1.2,1.,38.)
		duration=maxf(duration,g.audio.streams.vo_teacher.get_length()+.45)
	if id>17 and carbon:duration=carbon.line_duration(id-17,n,duration)
	remaining=duration

func clear_line() -> void:
	queue.clear()
	section=0
	caption=""
	remaining=0.

func subtitles(dt:float) -> void:
	if remaining<=0.:return
	remaining-=dt
	if remaining>0.:return
	section=0
	caption=""
	if not queue.is_empty():
		var pending:Vector2i=queue.pop_front()
		say(pending.x,pending.y)

func take_mark() -> void:
	var i:=mark-4
	if i==1 and wrong_mark:
		wrong_count+=1
		slip_time=1.08
		g.audio.play("page",-6.,.6)
		g.hint_time=4.
		return
	if i==3 and not snapped:
		set_phase("ankle")
		stage_set.reflection.show()
		stage_set.spare.show()
		stage_set.marks(3,false)
		ghost_hand.show()
		say(8)
		return
	g.audio.play("page",-8.,1.1)
	save(mark+1)
	marked_post=-1
	placing=0.
	stage_set.marks(i+1,false)
	if i==0:stage_set.water.show()
	if i==1:
		stage_set.wrong.hide()
		stage_set.water.hide()
		g.audio.play("breaker",-8.,.79)
		g.world.blackout=.84
	if i==2:
		stage_set.bend_line.hide()
		priest.fallen=false
		priest.limp=true
		priest.grab=false
		stage_set.forearm.hide()
		say(7)
	if i==3:
		stage_set.ignite(0.,0.,0.,0)
		set_phase("bell")
	else:set_phase("posts")

func use() -> void:
	if controls>0.:return
	if phase=="choice":choose(choice);return
	if phase=="end_keep":activate_ending();return
	if carbon:
		carbon.use()
		return
	if phase=="wake":get_up=maxf(1.,get_up);return
	if phase=="search":
		if close_to(BENCH,1.36) and t>1.2:hide_girl()
		return
	if prompt().is_empty():
		g.hint_time=5.
		return
	match phase:
		"torch":
			stage_set.torch.hide()
			h.flashlight=true
			g.audio.play("click",-9.)
			set_phase("approach")
			save(2)
		"papers":
			g.audio.play("page",-10.)
			stage_set.spare.hide()
			priest.bell.show()
			set_phase("posts")
			say(6)
			save(4)
		"posts":take_mark()
		"rescue":
			set_phase("pull")
			pull_origin=h.position
			grip_time=0.
			hold_release=false
			priest.grab=true
			g.audio.play("breath",-11.)
		"pull":
			priest.grab=false
			set_phase("rescue")
		"ankle":free_leg(false)
		"dropped":
			stage_set.spare.hide()
			stage_set.reflection.hide()
			stage_set.marks(3,true)
			ghost_hand.hide()
			set_phase("posts")
		"bell":
			g.audio.play("bell",-9.,1.14,true)
			stage_set.bells.hide()
			set_phase("return")
			stage_set.pursuit.show()
			for p in stage_set.pursuit.get_children():p.hide()
		"seat":sit();save(9)
		"bench":raise_lamp()

func once(id:int,at:float) -> bool:
	if t<at or id in cuts:return false
	cuts.append(id)
	return true

func sync_mouse_mode() -> void:
	if g.qa_mode!="" or g.mode!="play":return
	var menu_like:=phase in ["choice","end_keep"]
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if menu_like else Input.MOUSE_MODE_CAPTURED

func release() -> void:
	freeze_rain(false)
	g.world.weather.env.fog_light_color=original_fog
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
	if carbon:return carbon.movable()
	return phase in WALK

func key(k:int) -> bool:
	if carbon and carbon.key(k):return true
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
	if k==KEY_F and phase in ["search","empty","heels"]:
		quiet()
		return true
	if k==KEY_R or (k==KEY_F and (not can_aim() or phase in ["torch","search","empty","heels"])):return true
	return false

func face(p:Vector3,amount:=1.) -> void:
	var v:Vector3=p-h.camera.global_position
	if v.length_squared()<.0001:return
	var target_yaw:=atan2(-v.x,-v.z)
	var target_pitch:=clampf(asin(v.normalized().y),-1.36,1.36)
	h.rotation.y=lerp_angle(h.rotation.y,target_yaw,amount)
	h.pitch=lerpf(h.pitch,target_pitch,amount)
	h.view.rotation.x=h.pitch

func shot(p:Vector3,yaw:float,pitch:float,height:=1.635) -> void:
	h.position=p
	h.rotation.y=yaw
	h.pitch=pitch
	h.view.position.y=height
	h.view.rotation.x=pitch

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
				say(1)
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
				place(LAND,.15,-.09)
				set_phase("wake")

# He is already at the shutter when the hammer hits. This clock runs
# independently of the player's view, flashlight pickup and captions.
func arrival(dt:float) -> void:
	var pos:Vector3=priest.position
	if phase=="ledge" and t<.66:
		priest.marking=true
		priest.move(dt,pos,0.,WINDOW)
		if once(90,.29):g.audio.located("sliding_door",ENTRY[0],-2.,.83,44.)
		return
	priest.marking=false
	if phase=="approach" and route_index<=4 and not stepped and beam(GLASS,.979) and close_to(GLASS,13.):
		glass_lit=true
	if route_index<5:
		var target:Vector3=ENTRY[route_index]
		if route_index==4 and glass_lit:target+=Vector3(0,0,-1.45)
		var gap:=flat(pos-target)
		if route_index==4 and gap<.19 and not glass_lit:
			if not stepped:
				stepped=true
				g.audio.located("glass_break",GLASS,-14.,.73,20.)
				priest.tending=true
			glass_wait+=dt
			if glass_wait<1.48:
				priest.move(dt,pos,0.,GLASS+Vector3.LEFT)
				return
			priest.tending=false
		if gap<(.32 if route_index!=4 else .18):route_index+=1
		if route_index<5:
			var rate:=3.84 if route_index<=3 else (1.85 if glass_lit and gap<2. else 3.45)
			priest.move(dt,target,rate,WINDOW if route_index<=3 else h.position+Vector3.UP)
			return
	var meet:Vector3=SetPiece.MEET
	var person:Vector3=h.position
	var target:=meet
	if phase=="approach" and person.z< -19.4 and person.z> -38.7 and person.x>31. and person.x<64.:
		var delta:Vector3=(pos-person)*Vector3(1,0,1)
		target=person+delta.normalized()*2.04
		target.y=meet.y
		if delta.length()<2.4:
			stage_set.meeting.position=pos.lerp(person,.52)
			stage_set.meeting.position.y=.064
			stage_set.meeting.rotation.y=atan2(person.x-pos.x,person.z-pos.z)
			stage_set.meeting.get_child(1).hide()
			stage_set.meeting.show()
			set_phase("inspect")
			say(4)
			say(4,1)
			say(4,2)
			return
	priest.move(dt,target,2.88,person+Vector3.UP*1.5)

func waking(dt:float) -> void:
	g.fade=1.-smoothstep(.18,1.07,t)
	stage_set.falling.show()
	if once(0,.22):g.audio.located("sliding_door",ENTRY[2],-10.,.73,35.)
	if once(1,1.36):say(2)
	if get_up<1. and t>1.1 and (g.qa_vector.length_squared()>.01 or Input.is_anything_pressed()):get_up=1.
	if get_up<1. and t>2.34:get_up=1.
	if get_up>=1.:get_up+=dt
	var rise:=smoothstep(1.,1.94,get_up)
	h.view.position.y=.27+1.375*rise
	h.view.rotation.z=(1.-rise)*(-.22 if not g.settings.reduced else 0.)
	stage_set.legs.visible=t>.48 and rise<.69
	stage_set.legs.position=TORCH+Vector3(.4,-.047,-.78)
	for i in 2:
		var stride:=smoothstep(.76+i*.53,1.83+i*.66,t)
		stage_set.legs.get_child(i).position=Vector3(.41+.15*i-1.63*stride,.112*sin(stride*PI)*(1-i),.12*i-.33*stride)
	if rise>=1.:
		set_phase("torch")
		save(1)

func trail(dt:float) -> void:
	if (beam(LAND+Vector3.FORWARD*.59) or t>.63) and once(30,0.):
		say(3)
		say(3,1)
	var active:bool=phase=="approach" and h.basis.z.z>-.4
	if not active:return
	trace_time+=dt
	var next:=mini(7,int(trace_time/.53)+1)
	if echo_index>=next:return
	var p:Node3D=stage_set.steps[echo_index]
	p.show()
	echo_index+=1
	g.audio.located("wet"+str(echo_index%6),p.position,-8.,1.18)

func rain_of_glass(dt:float) -> void:
	if not stage_set.falling.visible:return
	fall_age+=dt
	for i in 9:
		var chip:Node3D=stage_set.falling.get_child(i)
		var a:=maxf(0.,fall_age-.39*i)
		chip.position=WINDOW+Vector3(sin(3.64*i)*.49,1.27-minf(13.96,4.905*a*a),-.58-.46*minf(a,1.69))
		if a<1.69:chip.rotate_x(dt*(6.+i))
	if fall_age>4.88:stage_set.falling.hide()

func step() -> void:
	if phase in ["approach","escort"] and h.basis.z.z>-.4:echo=.24

func inspect(dt:float) -> void:
	var middle:Vector3=stage_set.meeting.position
	var seeing:=beam(middle,.89) and close_to(middle,3.6)
	if seeing:cone_time+=dt
	priest.tending=cone_time>.08 and cone_time<.8
	var direction:Vector3=stage_set.meeting.basis.z
	if once(1,1.1):g.audio.located("wet0",middle,-6.,.73)
	if cone_time>.45 and once(2,0.):
		stage_set.meeting.get_child(1).show()
		stage_set.meeting.get_child(1).position.z=-.84
		g.audio.located("wet4",middle-direction,-5.,.92)
		priest.swing_rate=1.9
	if cone_time>.48:held_time+=dt
	var dest:=middle-direction*(1.14+smoothstep(.0,.57,held_time)*.74)
	priest.move(dt,dest,1.74,WINDOW if t<.8 else middle)
	if held_time>.86:
		priest.tending=false
		set_phase("escort")
		follower.append(h.position)
		say(5)
		say(5,1)
		save(3)

func escort(dt:float) -> void:
	var gap:=flat(h.position-priest.position)
	if follower.is_empty() or flat(follower.back()-h.position)>.77:follower.append(h.position)
	while follower.size()>1 and (flat(follower.front()-priest.position)<.91 or follower.size()>21):
		follower.pop_front()
	var near_roof:bool=close_to(SetPiece.GATE,3.1) or (h.position.z< -41. and absf(h.position.x-46.)<15.8)
	if near_roof:
		follower.clear()
		priest.tending=false
		set_phase("papers")
		return
	var lag:=gap>6.7 and not beam(priest.position+Vector3.UP,.945)
	lag_time=lag_time+dt if lag else 0.
	priest.tending=lag and lag_time<1.33
	var target:Vector3=follower.front()
	target.y=.064
	if lag_time>2.1:target=SetPiece.GATE
	var speed:=.32 if priest.tending else (3.84 if gap>4. else 2.63)
	priest.move(dt,target,0. if gap<1.95 else speed,h.position+Vector3.UP)

func papers(dt:float) -> void:
	var gap:=flat(priest.position-COURT)
	priest.kneeling=gap<.4
	priest.move(dt,COURT,3.39,h.position+Vector3.UP)
	if gap>.18:return
	placing+=dt
	if placing>.44 and not arrived:
		arrived=true
		stage_set.spare.show()
		for i in 3:g.audio.located("wet"+str(i),COURT+Vector3.LEFT*(1+i*2.),-11.-i,1.+.1*i)
	stage_set.spare.global_transform=Transform3D(priest.global_basis*Basis(Vector3.RIGHT,-1.12),priest.bell.global_position+priest.basis.z*.11)
	priest.bell.hide()

func start_rescue() -> void:
	fallen_at=priest.position
	priest.fallen=true
	priest.marking=false
	priest.bell.hide()
	stage_set.bells.show()
	stage_set.bend_line.show()
	stage_set.forearm.show()
	stage_set.grip.show()
	g.audio.located("bell",TRAP,-5.,.82,32.)
	g.audio.located("slam",TRAP,-9.,.8,28.)
	set_phase("rescue")
	if not g.settings.reduced:h.shake=.095

func march(dt:float) -> void:
	var i:=mark-4
	priest.kneeling=false
	var post:Vector3=SetPiece.POSTS[i]
	var spot:=station(i)
	var side:=1. if i<2 else -1.
	var stamp:=spot-Vector3.RIGHT*side*.54
	if i==1 and stage_set.water.visible:
		stage_set.water.position.z=move_toward(stage_set.water.position.z,post.z,2.61*dt)
	if i==2 and marked_post!=2:
		var near:=flat(priest.position-TRAP)<.11
		priest.move(dt,TRAP,3.76,post)
		if near and close_to(TRAP,7.3):start_rescue()
		return
	if marked_post!=i:
		var gap:=flat(priest.position-stamp)
		priest.marking=gap<.63
		priest.move(dt,stamp,2.97 if not priest.limp else 2.19,post)
		if gap>.15:return
		placing+=dt
		if placing<.54:return
		marked_post=i
		priest.marking=false
		stage_set.marks(i,true)
		g.audio.located("wet3",post,-14.,.85)
		if i==1:
			g.audio.play("breaker",-10.,.87)
			stage_set.darkened=true
	else:
		var rest:=spot+Vector3(0,0,1.67 if i in [1,3] else -1.67)
		if i==2:rest=SAFE
		# Walk ahead as the player works. Wait short of the next print.
		if i==0:rest=station(1)+Vector3.BACK*1.57
		if i==1:rest=TRAP+Vector3.LEFT*3.28
		priest.move(dt,rest,2.84 if i<2 else 1.43,h.position+Vector3.UP)
	if i==1:
		var fake:Node3D=stage_set.wrong
		fake.position.x=post.x+clampf(h.basis.z.x*.16,-.12,.12)
		fake.visible=beam(fake.position,.88)
		wrong_mark=fake.visible and h.position.z>post.z+.202 and alignment(fake.position)>alignment(stage_set.charms[i].position)
		if slip_time>0.:
			var a:=smoothstep(.97,.24,slip_time)
			stage_set.spare.show()
			stage_set.spare.position=fake.position.lerp(h.camera.global_position+h.camera.basis*Vector3(-.183,-.124,-.31),a)
			stage_set.spare.rotation=Vector3(-.42*a,h.rotation.y,1.23*a)
			slip_time-=dt
			if slip_time<=0.:stage_set.spare.hide()

func rescue(dt:float) -> void:
	var grasping:=phase=="pull"
	if grasping:
		grip_time+=dt
		# A tap latches the grip. Releasing a sustained press lets go.
		if not g.auto_walk:
			var down:=Input.is_physical_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
			if down and grip_time>.37:hold_release=true
			if hold_release and not down:
				priest.grab=false
				set_phase("rescue")
				return
		var dist:=maxf(0.,pull_origin.x-h.position.x)
		var amount:=minf(dist,dt*3.86)
		pull_origin.x-=amount
		slide=minf(1.,slide+amount/(fallen_at.x-SAFE.x))
	priest.position=fallen_at.lerp(SAFE,slide)
	priest.move(dt,priest.position,0.,priest.position+Vector3.LEFT)
	stage_set.forearm.global_position=priest.bell.global_position
	stage_set.grip.global_position=priest.to_global(priest.socket("ShoeR")*Vector3(.12,.12,.015))
	if grasping and flat(h.position-priest.position)>3.45:
		priest.grab=false
		set_phase("rescue")
		return
	stage_set.grip.scale=Vector3.ONE*(1.48+.16*sin(t*12.))
	if slide>=1.:
		priest.grab=false
		stage_set.grip.hide()
		stage_set.forearm.hide()
		marked_post=2
		stage_set.marks(2,true)
		set_phase("posts")

func free_leg(late:bool) -> void:
	snapped=true
	early=not late
	h.velocity=h.basis.z*(7. if late else 5.4)
	if not g.settings.reduced:h.shake=.12
	g.audio.play("wet4",-8.,.76)
	set_phase("dropped")

func ankle(dt:float) -> void:
	priest.move(dt,priest.position,0.,h.position)
	if phase=="ankle":
		stage_set.spare.position=DROP+Vector3(.0,.024,.16)
		stage_set.spare.rotation=Vector3(-PI/2,.31,0.)
		stage_set.reflection.visible=h.pitch<-.23
		ghost_hand.position=h.position-h.basis.z*.41+Vector3.UP*.17
		if t>3.7 or not close_to(DROP,2.44):free_leg(true)
	else:
		stage_set.reflection.show()
		if once(1,.28):
			g.audio.located("heel",DROP,-2.,.81)
			stage_set.stain.show()
			stage_set.dent.show()
			say(8,1)
		var pos:Vector3=h.position-h.basis.z*.7
		pos.y=.103
		if t<1.45:stage_set.spare.position=DROP+(pos-DROP).limit_length(.94)*.52*smoothstep(.56,1.41,t)
		ghost_hand.position=DROP+Vector3(-.18,.091,.03)
		ghost_hand.scale=Vector3.ONE*(1.28-.65*smoothstep(.29,.94,t))

func to_center(dt:float) -> void:
	priest.move(dt,ALTAR,2.19,h.position+Vector3.UP)
	if phase=="bell":return
	var dist:=flat(h.position-CENTER)
	stage_set.ignite(clampf(1.-dist/21.,.2,1.),0.,0.,int(clampf(17.-dist,1.,16.)))
	if phase=="return":
		for i in 3:
			if dist<10.8-i*4.2 and once(10+i,0.):ring_delay=.39
		ring_delay-=dt
		if ring_delay<=0.:
			var p:Vector3=h.position+h.basis.z*2.
			if last_chime<16:
				last_chime+=1
				var point:Node3D=stage_set.pursuit.get_child(last_chime)
				point.show()
				p=point.position
			echo_index+=1
			g.audio.located("heel" if echo_index%2 else "wet0",p,-6.,.96)
			ring_delay=.29
		if dist<1.48:set_phase("seat")
	elif dist>2.12:set_phase("return")

func sit() -> void:
	set_phase("seated")
	priest.bell.show()
	priest.marking=true
	stage_set.pursuit.hide()
	stage_set.ignite(.83,0.,0.,16)
	g.audio.play("page",-7.,.76)
	say(9)

func enter_choice() -> void:
	clear_line()
	place(CENTER,0.,.073)
	h.view.position.y=.97
	h.flashlight=true
	freeze_rain(true)
	priest.marking=false
	priest.bell.show()
	stage_set.ignite(.82,1.,4.41,15)
	stage_set.prints.show()
	stage_set.page.hide()
	stage_set.grasp.show()
	set_phase("choice")

func retry_choice() -> void:
	g.fade=0.
	g.stress=.36
	g.world.weather.env.fog_light_color=original_fog
	stage_set.dawn.light_energy=0.
	stage_set.heel_path.hide()
	priest.tending=false
	choice=0
	held.hide()
	enter_choice()

func choose(which:int) -> void:
	if phase!="choice" or controls>0.:return
	freeze_rain(false)
	wrist.hide()
	if which==0:
		set_phase("tear")
		g.audio.play("page",-4.,.64)
		g.audio.play("bell",-8.,1.43,true)
		g.stress=.93
		if not g.settings.reduced:g.shock=.6
		say(14)
	else:
		set_phase("keep")
		g.audio.play("bell",-8.,.88,true)
		say(13)

func rite(dt:float) -> void:
	var focus:Vector3=SetPiece.POSTS[2] if phase=="light" and t<3.1 else h.position+Vector3.UP
	priest.move(dt,ALTAR,1.43,focus)
	h.view.position.y=.97
	wrist.visible=phase in ["mind","reply","choice"]
	if wrist.visible:
		var curl:=sin(PI*sleeve_time/.66)
		wrist.global_transform=h.camera.global_transform*Transform3D(Basis(Vector3.BACK,-.48+curl*.19).scaled(Vector3.ONE*.68),Vector3(-.187,-.203+.019*curl,-.34))
	match phase:
		"seated":
			var a:=smoothstep(0.,.68,t)
			shot(start.lerp(CENTER,a),lerp_angle(from_yaw,0.,a),lerpf(from_pitch,-.13,a),1.64-.67*a)
			if once(1,.67):g.audio.play("page",-9.,.96)
			if once(2,1.21):g.audio.play("page",-11.,.74)
			if t>2.14:
				priest.marking=false
				set_phase("bells")
		"bells":
			for i in 3:
				if once(i,.22+i*.71):
					priest.marking=true
					priest.swing_rate=2.65
					g.audio.play("bell",-10.,1.16-i*.11,true)
				if once(10+i,.52+i*.71):priest.marking=false
			if t>=1.99:
				freeze_rain(true)
				set_phase("light")
				say(10)
		"light":
			if once(0,.01):g.audio.play("overload",-13.,.63,true)
			if once(1,3.):g.audio.play("underfloor",-13.,.74,true)
			if once(2,4.):g.audio.play("knock",-12.,.7)
			stage_set.ignite(minf(1.,t*.82),clampf(t-4.,0.,1.),5.16 if t>=3. else 0.,16)
			if t>=5.:
				g.audio.play("beat",-9.,.8)
				stage_set.prints.show()
				h.flashlight=true
				set_phase("mind")
				say(11)
		"mind":
			if once(0,.23):g.audio.located("wet0",LEFT,-6.)
			if once(1,1.21):g.audio.located("heel",RIGHT,-3.)
			stage_set.flames[12].rotation.z=.85*smoothstep(.23,.57,t)
			stage_set.flames[3].rotation.z=-.96*smoothstep(1.21,1.72,t)
			if beam(LEFT,.922):
				left_time+=dt
				reading_left=left_time>.23
			if beam(RIGHT,.922):
				right_time+=dt
				reading_right=right_time>.23
			if (reading_right or t>6.) and once(2,0.):
				g.audio.located("page",RIGHT,-6.,.72)
				g.audio.play("step3",-7.,.72)
				touched=true
			if touched:
				loose_time+=dt
				var flip:=smoothstep(0.,.51,loose_time)
				stage_set.page.position=RIGHT-CENTER+Vector3(.53*flip,.012+.26*sin(flip*PI),.0)
				stage_set.page.rotation.z=-.61+flip*PI
				stage_set.page.rotation.y=PI*flip
			var progress:=smoothstep(.19,.67,loose_time)
			for i in 4:
				stage_set.heel_marks[i].visible=t>1.12+.24*(3-i)
			stage_set.left_clue.position.x=-1.42-.66*(1.-smoothstep(.15,1.92,t))
			stage_set.ignite(.71,1.,5.16-.75*progress,15 if touched else 16)
			stage_set.grasp.position.x=-1.18+clampf(h.basis.z.x,-.46,.46)*.49 if h.flashlight else -1.18
			stage_set.clue_light.position.x=1.46 if reading_left or (not reading_right and fmod(t,4.)>2.) else -1.46
			if reading_left and reading_right and progress>=1. and section==0:
				set_phase("reply")
				for i in 6:say(12,i)
		"reply":
			if index==1 and once(1,0.):
				g.audio.play("beat",-8.,.72)
				sleeve_time=.66
			sleeve_time=maxf(0.,sleeve_time-dt)
			stage_set.grasp.scale=Vector3.ONE*(1.32+.39*sin(PI*sleeve_time/.66))
			if remaining<=0.:
				enter_choice()
				save(10)
		"choice":
			if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
				face(LEFT if get_viewport().get_mouse_position().x<g.get_viewport().get_visible_rect().size.x*.5 else RIGHT,.14)
			elif not g.auto_walk:face(ALTAR+Vector3.UP*1.17,.075)

func morning(dt:float) -> void:
	priest.tending=true
	priest.move(dt,ALTAR,1.,CENTER)
	if phase=="keep":
		h.view.position.y=.97
		stage_set.ignite(1.-smoothstep(.1,2.65,t),1.,4.41+t*1.66 if t<2.2 else 0.,0)
		if once(0,.52):
			stage_set.prints.hide()
			stage_set.heel_path.show()
			for step_node in stage_set.heel_path.get_children():step_node.hide()
		for i in 15:
			if once(1+i,.57+.14*i):
				var foot:Node3D=stage_set.heel_path.get_child(i)
				foot.show()
				if i%2:g.audio.located("wet2",foot.position,-8.,1.1,19.)
		if t>2.78:
			stage_set.ignite(0.,0.,0.,0)
			set_phase("dawn")
	else:
		var amount:=smoothstep(.0,2.4,t)
		stage_set.dawn.light_energy=amount*.63
		g.world.weather.env.fog_light_color=original_fog.lerp(Color("a6a096"),.53*amount)
		held.show()
		held.global_transform=h.camera.global_transform*Transform3D(Basis(Vector3.BACK,-.23),Vector3(-.22,-.236,-.39))
		if flat(h.position-CENTER)>3.17:moving_out=true
		if moving_out and t>1.85:
			g.fade=minf(1.,g.fade+dt*1.61)
			if g.fade>=1.:
				end_choice=0
				held.hide()
				set_phase("end_keep")

func escape(dt:float) -> void:
	stage_set.prints.hide()
	stage_set.ignite(1.,1.,maxf(.41,4.41-3.93*t) if t<1.24 else 0.,0)
	h.view.position.y=.97-.42*smoothstep(.26,.68,t)
	if once(1,.15):
		priest.lamp.hide()
		stage_set.fallen.reparent(self,true)
		stage_set.fallen.position=priest.position+Vector3(-.3,1.05,.28)
		g.audio.play("overload",-9.,.7)
	if t>.15:
		stage_set.fallen.position.y=maxf(.184,1.11-4.905*(t-.15)*(t-.15))
		stage_set.fallen.rotation.z=smoothstep(.15,.61,t)*PI*.5
	if once(2,.63):g.audio.located("caster",ALTAR,-5.,.78)
	priest.move(dt,BENCH,3.79,CENTER+Vector3.UP if t<1.65 else EXIT)
	g.fade=smoothstep(1.49,2.31,t)
	if t>=2.41:
		stage_set.fallen.reparent(stage_set.last,false)
		stage_set.fallen.position=Vector3(.572,.105,.73)
		bench()
		save(11)

func bench() -> void:
	freeze_rain(false)
	stage_set.reveal()
	place(BENCH+Vector3(.18,0,1.88),.31,-.15)
	set_phase("bench")
	h.view.position.y=.38
	g.fade=1.
	g.stress=.21
	clear_line()
	say(15)

func raise_lamp() -> void:
	set_phase("search")
	stage_set.fallen.get_child(1).omni_range=5.2
	stage_set.fallen.get_child(1).light_energy=2.27
	stage_set.fallen.rotation=Vector3.ZERO
	stage_set.scare.show()
	light_raised=true
	g.audio.play("key",-13.,.7)

func hide_girl() -> void:
	set_phase("empty")
	stage_set.girl.hide()
	stage_set.scare.hide()
	stage_set.warm.show()
	fingers.show()
	g.audio.located("wet1",BENCH,-9.,.63)
	say(16)

func quiet() -> void:
	if not light_raised:return
	light_raised=false
	stage_set.fallen.get_child(1).light_energy=0.
	stage_set.fallen.hide()
	g.audio.play("click",-12.,.84)

func after_rain(dt:float) -> void:
	var looking:=alignment(BENCH+Vector3.UP*.86)
	if phase=="bench":
		g.fade=1.-smoothstep(.17,1.32,t)
		if t<1.36:h.view.position.y=.54+1.1*smoothstep(.76,1.36,t)
		return
	if light_raised:
		var angle:=.04*sin(h.stride)+.21*(1.-smoothstep(.0,.65,t)) if phase=="search" else .0
		stage_set.fallen.global_transform=h.camera.global_transform*Transform3D(Basis(Vector3.BACK,angle).scaled(Vector3.ONE*.56),Vector3(.32,.045,-.57))
	match phase:
		"search":
			# A reflection only in the lamp. No creature behind the camera.
			var lamp_center:Vector3=stage_set.fallen.to_global(Vector3(0.,-.335,0.))
			var reflection:Vector3=lamp_center.lerp(h.camera.global_position,.106)
			stage_set.scare.global_transform=Transform3D(h.camera.global_basis.scaled(Vector3.ONE*.052),reflection-h.camera.global_basis.y*.045)
			stage_set.scare.visible=looking>.33 and not gaze_back and light_raised and t>.34
			if looking<-.14:gaze_back=true
			if (gaze_back and looking>.63) or (t>1.19 and close_to(BENCH,1.18)) or not light_raised:
				hide_girl()
		"empty":
			var respond:bool=not h.standing or not light_raised or (looking>.7 and h.pitch<-.61 and t>1.22)
			if t>5.5:quiet()
			if (respond and t>.29) or t>5.5:
				fingers.scale=Vector3.ONE*(1.68 if not light_raised else .67)
				set_phase("heels")
		"heels":
			fingers.position.z=lerpf(.315,.52 if not light_raised else -.18,smoothstep(.04,.79,t))
			for i in 3:
				if once(i,.52+i*.94):
					hoof+=1
					g.audio.located("heel",h.position+Vector3(1.,0,9.-3.*i),-6.+i,.94)
			if once(4,3.62):say(17)
			if t>3.62 and remaining<=0.:
				begin_carbon(0)

func tick(dt:float) -> void:
	t+=dt
	controls=maxf(0.,controls-dt)
	g.save_clock=maxf(0.,g.save_clock-dt)
	g.hint_time=maxf(0.,g.hint_time-dt)
	g.objective_time=maxf(0.,g.objective_time-dt)
	g.blink=move_toward(g.blink,0.,dt*2.25)
	if phase not in ["dawn","tear","heels","end_keep","fall","wake","bench"]:
		g.fade=move_toward(g.fade,0.,dt*1.54)
	if phase=="ledge":g.dialogue.tick(g,dt)
	g.audio.is_outside=h.position.z> -39.
	if echo>0.:
		echo-=dt
		if echo<=0.:g.audio.located("wet3",h.position+h.basis.z*1.54,-9.,1.22)
	subtitles(dt)
	rain_of_glass(dt)
	if movable():
		var pace:=.53 if phase=="pull" else (.26 if phase=="ankle" else 1.)
		h.tick(dt,g.stress,true,g.auto_walk,g.qa_vector,g.qa_fast,g.qa_low,pace)
		if not carrying_torch():hide_gear()
	else:h.visual(dt,g.stress,carrying_torch() and can_aim())
	if movable() or phase=="mind":
		var d_goal:float=h.position.distance_to(goal())
		if d_goal<best_goal_dist-.8:
			best_goal_dist=d_goal
			stalled_time=0.
		else:stalled_time+=dt
	if phase in ["ledge","fall","wake","torch","approach"]:arrival(dt)
	match phase:
		"ledge","fall":fall(dt)
		"wake":waking(dt)
		"torch":pass
		"approach":trail(dt)
		"inspect":inspect(dt)
		"escort":escort(dt)
		"papers":papers(dt)
		"posts":march(dt)
		"rescue","pull":rescue(dt)
		"ankle","dropped":ankle(dt)
		"bell","return","seat":to_center(dt)
		"seated","bells","light","mind","reply","choice":rite(dt)
		"keep","dawn":morning(dt)
		"tear":escape(dt)
		"bench","search","empty","heels":after_rain(dt)
		"carbon":carbon.tick(dt)
	max_shift=maxf(max_shift,flat(priest.position-last_master))
	last_master=priest.position
	if phase in ["ankle","dropped","mind","reply","choice"]:
		# Ease the near-field beam so wet paper and fingertips don't clip to white.
		h.torch.light_energy*=.44
		h.spill.light_energy*=.61
	g.world.tick(dt,h.camera.global_position)
	stage_set.ambience(dt)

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
			"Tiếng chân trần lùi dần vào màn mưa ngoài rìa sân. Trời hửng sáng. Tài đã bước khỏi vòng son. Ngón út bên trái vẫn còn cong lại.",
			END_KEEP_ACTIONS)
		return
	if carbon:carbon.draw(ui)
	if movable() or phase=="mind":
		var hint:bool=g.hint_time>0.
		var auto_remind:bool=g.settings.assist and stalled_time>24. and fmod(stalled_time-24.,38.)<6.5
		var show_banner:bool=hint or auto_remind or g.objective_time>0.
		if carbon and not hint and ((carbon.state=="cross" and carbon.watcher>0.) or carbon.state=="ajar"):
			show_banner=false
		if show_banner:
			ui.rect(56,57,3,56,ui.GOLD)
			ui.txt(g.location_title(),79,72,14,ui.FOG,ui.wide)
			ui.objective(ui,goal_text())
			if hint or auto_remind:
				ui.paragraph(tip(),78,154,596,26,ui.GOLD,ui.Type.HAND,1.2)
		var prompt_text:=prompt()
		ui.reticle("court" if prompt_text!="" else "",prompt_text)
		var show_pin:bool=(g.settings.assist and (g.objective_time>0. or phase in ["approach","escort"] or stalled_time>14.)) or hint
		if show_pin and (not carbon or carbon.show_pin()) and prompt_text.is_empty() and phase not in ["search","empty","heels"] and not (phase=="approach" and route_index<3):
			ui.waypoint(g.project_marker(goal(),true),ui.GOLD,false)
		if phase in ["posts","rescue","pull","ankle","dropped"]:
			var gy:=206 if (show_banner and (hint or auto_remind)) else (136 if show_banner else 58)
			for i in 4:
				var pos:=Rect2(81+i*35,gy,20,60)
				ui.draw_texture_rect(SetPiece.GLYPH,pos,false,Color.WHITE if i<mark-4 else Color(1,1,1,.23))
		if carrying_torch():ui.shortcuts()
		elif phase=="empty" and light_raised:ui.center("F   Tắt đèn dầu       Ctrl   Ngồi xuống",800,840,19,ui.FOG,ui.FONT)
		if g.save_clock>0.:ui.right("ĐÃ LƯU",1538,76,14,Color(ui.TEAL,minf(1.,g.save_clock*1.4)),ui.wide)
	if phase in ["seated","bells","chant","light","mind","reply","choice","keep","tear"]:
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
	if phase=="choice" and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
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
		ui.center("Giữ chuột phải ở mỗi bên để soi lại      1 / 2  ·  ← →     Chọn      E / Enter     Xác nhận",800,842,17,ui.FOG,ui.FONT)
	if caption.is_empty():return
	# For the voiced final line [17], respect the player's subtitle toggle just like Chapter 1!
	if not g.settings.subtitles and (section==17 or (carbon and carbon.is_voiced(section-17,index))):return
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
