extends Node3D
const Legacy=preload("res://Scripts/profile.gd")
const Hero=preload("res://Scripts/walker.gd")
const Sound=preload("res://Scripts/soundscape.gd")
const Record=preload("res://Season2/record.gd")
const Site=preload("res://Season2/site.gd")
const Rules=preload("res://Season2/case.gd")
const Hud=preload("res://Season2/hud.gd")
const MEMORY={"neutral":"Ca trực độc lập","absent":"Vắng mặt","called":"Có mặt","returned":"Tan học"}
const AREAS={"court":"Sân trong","desk":"Quầy dịch vụ","read":"Phòng đọc mở","one":"Phòng nhóm 01","two":"Phòng nhóm 02"}
var legacy=Legacy.new()
var record=Record.new()
var host
var touch
var hero
var mix=Sound.new()
var site
var rules
var d
var ui=Hud.new()
var mode="intro"
var qa=""
var out=""
var mobile=false
var look_id=-1
var stick_id=-1
var stick=Vector2.ZERO
var vector=Vector2.ZERO
var sim=false
var sprint=false
var focus_id=""
var message=""
var seconds=0.
var subtitle=""
var source=Vector3.ZERO
var sub_left=0.
var speech
var barrier=0.
var paper_title=""
var content=""
var sheet=""
var region="court"
var breadcrumb=Vector3.ZERO
var guide_clock=0.
var trail=PackedVector2Array()
var elapsed=0.
var samples=[]
var write_head=0
var sample_time=0.
var pursuit=-1.
var window=Vector3(0,5.3,13.58)
var in_court=false
var ending=-1
var left=0.
var qlog=[]
var voice_gain=0.
var save_timer=0.

func _ready():
	get_tree().auto_accept_quit=false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--qa="):qa=a.trim_prefix("--qa=")
		elif a.begins_with("--out="):out=a.trim_prefix("--out=")
	if qa!="":
		record.path="user://qa-borrow.cfg"
		legacy.location="user://qa-night.cfg"
	legacy.read_file()
	record.gentle=legacy.settings.reduced
	record.read()
	mobile=OS.has_feature("mobile") or qa=="s2touch"
	if not host:
		hero=Hero.new()
		add_child(hero)
		hero.setup()
	hero.sense=legacy.settings.sense
	hero.torch.shadow_enabled=not mobile and legacy.settings.detail>0
	hero.hand.visible=false
	hero.step.connect(step)
	add_child(mix)
	mix.sources=Node3D.new()
	mix.add_child(mix.sources)
	for k in ["flash","click","wrong","page","knock","caster","three","key","breaker","sliding_door","loop_rain","loop_buzz","beat","breath","static","step0","step1","step2","step3","step4","step5","wet0","wet1"]:
		mix.streams[k]=load("res://Audio/"+k+".ogg")
	for k in ["phone","copy","new","light","radio","window"]:
		mix.streams[k]=load("res://Season2/PA/"+k+".ogg")
	mix.silent=DisplayServer.get_name()=="headless"
	mix.volume(legacy.settings.volume,record.gentle)
	mix.rain=mix.layer("loop_rain",-31)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.layer=5
	layer.add_child(ui)
	ui.g=self
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if host:
		legacy.settings=host.settings
		return
	panel("intro")
	if qa!="":
		await get_tree().process_frame
		var t=load("res://Season2/checks.gd").new()
		add_child(t)
		t.run(self)

func panel(s):
	mode=s
	ui.index=0
	ui.hits.clear()
	barrier=.15
	stick=Vector2.ZERO
	look_id=-1
	stick_id=-1
	if qa=="":
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if s=="play" and not mobile else Input.MOUSE_MODE_VISIBLE
	for sound in mix.find_children("*","",true,false):
		if sound is AudioStreamPlayer or sound is AudioStreamPlayer3D:sound.stream_paused=s!="play" and sound!=mix.rain
	ui.queue_redraw()

func play(memory=""):
	if site:
		remove_child(site)
		site.queue_free()
	for sound in mix.sources.get_children():
		sound.stop()
		sound.queue_free()
	for sound in mix.get_children():
		if sound is AudioStreamPlayer and sound!=mix.rain:
			sound.stop()
			sound.queue_free()
	speech=null
	seconds=0.
	sub_left=0.
	subtitle=""
	message=""
	ending=-1
	pursuit=-1.
	trail.clear()
	samples.clear()
	write_head=0
	elapsed=0.
	guide_clock=0.
	if memory!="":record.fresh(memory)
	else:record.read()
	d=record.run
	site=Site.new()
	add_child(site)
	site.build(d,record.gentle)
	if host:
		site.locker_inside()
		site.weather.set_quality(host.settings.detail,host.settings.brightness)
	hero.reduced=record.gentle
	hero.reset_at(site.safe_point(d.checkpoint),deg_to_rad(site.data.anchors[d.checkpoint][2]))
	hero.camera.current=true
	hero.flashlight=true
	region=site.region(hero.position)
	focus_id=""
	rules=Rules.new()
	rules.start(self)
	panel("play")
	mix.located("loop_buzz",Vector3(0,3,-6),-35,1.,12.)
	if d.returned:
		hero.reset_at(Vector3(0,.03,4.6 if d.outro else 1.2),PI)
		if d.outro:
			ending=d.outro
			left=.62
			mix.rain.volume_db=-54.
		say("Ra sân. Đừng rời mắt khỏi cửa sổ.",3.)
	elif d.decision!="":warn()
	elif memory!="":
		match memory:
			"absent":
				voice("phone","Điện thoại  /  02:17.m4a","Phòng một. Sau tiếng ghế kéo còn một người.")
				say("File tự mở trên điện thoại. Mình chưa từng thu đoạn này.",5.)
			"called":
				site.double_body.position=Vector3(.7,.02,1.21)
				site.double_body.rotation.y=PI
				site.double_body.visible=true
				site.decals.stolen=site.label("THẺ TRỰC   /   01",Vector3(.95,1.34,1.43),.086,Color("ffe795"))
				mix.located("key",Vector3(.7,1.2,1.21))
				say("Ai vừa dùng thẻ trực của mình? Góc phải cũng bị gãy.",5.)
			"returned":say("02:18   ·   Linh đã được trả tên. Nhãn phòng thu còn nguyên nét chữ.",6.)
			_:say("Ca bàn giao  ·  Trả chìa phòng nhóm trước khi rời trường.",4.8)
	else:say("Đã trở lại  ·  "+rules.goal(),3.)
	if record.recovered:say("Đã đọc bản dự phòng của ca trực.")

func say(t,duration=3.):
	message=t
	seconds=duration

func prompt():
	if focus_id=="":return ""
	if focus_id=="book" and d.doors.has("cut"):return "Ký thay trong sổ"
	if focus_id=="printer" and d.doors.has("cut"):return "Đưa phiếu đối chứng"
	if focus_id=="chair2" and rules.focus()=="pull":return "Kéo ghế ra khỏi đèn"
	return site.data.use[focus_id][0]

func step(strength):
	if ending>=0:return
	var k=("wet" if hero.position.z>0 else "step")+str(randi()%2)
	mix.play(k,-21.+strength*3.,randf_range(.93,1.07))

func fx(sound,k,pitch=1.0):
	mix.located(sound,site.p(k),-10.,pitch,16.)

func voice(k,src,line,at=Vector3.ZERO):
	if is_instance_valid(speech):speech.stop();speech.queue_free()
	source=at
	voice_gain=-4. if at==Vector3.ZERO else 1.
	if source==Vector3.ZERO:
		speech=AudioStreamPlayer.new()
		mix.add_child(speech)
		speech.stream=mix.streams[k]
		speech.finished.connect(speech.queue_free)
		if not mix.silent:speech.play()
	else:
		speech=mix.located(k,at,voice_gain,1.,28.)
		speech.unit_size=7.
		speech.panning_strength=1.5
	update_volume()
	subtitle=src+"   ·   "+line
	sub_left=mix.streams[k].get_length()
	mix.rain.volume_db=-51
	qlog.append([k,d.time,sub_left,src])
	print("VOICE ",k," at ",d.time," len ",sub_left," from ",source)

func update_volume():
	if not is_instance_valid(speech):return
	var rear=0.
	if speech is AudioStreamPlayer3D:
		# Simple head shadow for stereo speakers. No change to dry files.
		var rel=hero.to_local(source)
		rear=maxf(0.,Vector2(rel.x,rel.z).normalized().y)
		speech.attenuation_filter_cutoff_hz=lerpf(9300.,3550.,rear)
	speech.volume_db=voice_gain+linear_to_db(maxf(.00001,record.volume*.01))-rear*3.5

func direction(at):
	if at==Vector3.ZERO:return ""
	var local=hero.to_local(at)
	if absf(local.z)>absf(local.x):return "Sau lưng" if local.z>0 else "Phía trước"
	return "Bên trái" if local.x<0 else "Bên phải"

func paper(id,t,body):
	sheet=id
	paper_title=t
	content=body
	panel("paper")

func receipt():
	paper("slip","Phiếu trả phòng   /   02:18","Lưng phiếu vừa in đúng chỗ mình đứng. "+("Chiếc ghế phía sau đã có người." if d.printed==2 else "Sau lưng còn một ghế trống."))

func insight():
	return {"neutral":"Có dấu thứ tư ở giữa, không có bánh xe.","absent":"File 02:17  ·  Sau tiếng lăn còn hơi thở giữa hai ghế.","called":"Góc gãy thẻ khớp lỗ thứ tư. Dấu trên giấy là ảnh gương.","returned":"Nhãn của Linh nguyên vẹn. Áp mặt sau của nhãn vào dấu trống, hiện số 04."}[d.memory]

func reflect(dt,now,pressed):
	# Ring of poses in simulation time. Stop sampling on pause or page reads.
	sample_time-=dt
	if sample_time<=0:
		sample_time=.05
		var data=[now,hero.position,hero.rotation.y]
		if samples.size()<100:samples.append(data)
		else:samples[write_head]=data
		write_head=(write_head+1)%100
	var copy=site.double_body
	var pose=null
	for s in samples:
		if s[0]<=now-rules.echo_delay and (pose==null or s[0]>pose[0]):pose=s
	if pose==null:return
	copy.visible=true
	copy.position=Vector3(3.61+clampf((pose[1].x-7.46)*.12,-.28,.2),.0,-8.12+clampf((pose[1].z+7.8)*.06,-.33,.36))
	copy.rotation.y=PI*.5+clampf(-pose[2],-.31,.31) if not pressed else PI*.5
	var arm=copy.arms[1][0]
	if arm:arm.rotation.x=lerpf(arm.rotation.x,-1.44 if pressed else .03,dt*9.)
	site.decals.hand.text="●" if pressed else "○"
	site.decals.hand.modulate=Color("87ffbb") if pressed else Color("fc8e62")

func warn():
	pursuit=2.45+minf(4.,float(d.deaths)*1.5)
	site.hunter.spawn(Vector3(-4.24,.01,-7.91),true)
	site.hunter.speed_scalar=maxf(.25,.52-d.deaths*.056)
	site.hunter.found.connect(caught)
	site.hunter.footsteps_at.connect(mix.pursuer_step)
	site.hunter.visible=true
	site.hunter.rotation.y=.4
	mix.located("three",site.hunter.position,-6,.83,22.)
	mix.located("breath",site.hunter.position,-9,.74)
	hero.energy=1.

func hunt(dt):
	if pursuit<0:return
	if d.returned and hero.position.z>3.8:
		pursuit=-1
		site.hunter.visible=false
		return
	if pursuit>0:
		pursuit=maxf(0,pursuit-dt)
		return
	site.hunter.tick(dt,hero,7,3)

func caught():
	d.deaths+=1
	d.checkpoint="desk"
	record.write()
	mix.play("wrong",-8.,.6)
	panel("death")

func close_shift(dt):
	# Save the returned key before the outro. Re-entering after a quit
	# resumes at the last unfinished beat, without resetting the choice.
	if ending<0 and hero.position.z>=4. and d.returned:
		ending=0
		left=2.5
		seconds=0
		site.hunter.visible=false
		pursuit=-1.
		mix.rain.volume_db=-54.
		record.write()
	if ending<0:return
	left-=dt
	if left>0:return
	# Keep the next beat, not an old key state, if the application closes.
	# An interrupted line resumes from its start. Finished lines stay finished.
	if ending>0:
		d.outro=ending
		record.write()
	match ending:
		0:
			ending=1
			voice("radio","Bộ đàm","Anh trả phòng rồi…")
			left=sub_left
		1:
			ending=2
			left=.8
			sub_left=0
		2:
			ending=3
			mix.located("caster",window,-10.,d.last_scrape,25.)
			subtitle="Cửa sổ   ·   Tiếng ghế kéo"
			source=window
			left=2.62/d.last_scrape
			sub_left=left
			qlog.append(["chair",d.time,left,"window"])
		3:
			ending=4
			voice("window","Cửa sổ","…thì ai đang ngồi học với em?",window)
			left=sub_left+2.6
		4:
			d.seen=true
			record.last=d.duplicate(true)
			record.write()
			ending=5
			print("EP1_END ",d.decision," ",d.memory," play_seconds=",d.time)
			if host:
				panel("leaving")
				host.leave_library.call_deferred(true)
			else:panel("finish")

func action(k):
	match k:
		"main":
			if d!=null:record.write()
			mix.stop_all()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			if host:host.leave_library.call_deferred(false)
			else:get_tree().change_scene_to_file("res://Main.tscn")
		"resume":play()
		"restart":panel("intro")
		"close":panel("play")
		"retry":play()
		"sign":rules.decide("signed")
		"witness":
			if rules.slips[rules.tumbler]!=int(d.number) or not d.empty:
				rules.fail("Số không khớp. Xem lại mặt dưới ghế.")
			else:
				d.audit=true
				rules.decide("witness")
		"next":rules.tumbler=(rules.tumbler+1)%3
		"hint":
			rules.forced=mini(2,rules.forced+1)
			panel("play")
		"assist":
			rules.assist=true
			if rules.held>0:rules.latch=true
			panel("play")
			say("Chốt giữ nguyên sau lần phát lại tiếp theo.")
		"reset":
			if d.decision!="":play()
			else:
				hero.reset_at(site.safe_point(d.checkpoint),deg_to_rad(site.data.anchors[d.checkpoint][2]))
				panel("play")
		"less","more":
			record.volume=clampi(record.volume+(-10 if k=="less" else 10),0,100)
			update_volume()
			record.write()
		"gentle":
			record.gentle=not record.gentle
			hero.reduced=record.gentle
			record.write()
		"pause","map":panel(k)
		"flash":
			if hero.fire():
				mix.play("flash",-8.)
				if site.hunter.stun(hero.camera.global_position,-hero.camera.global_basis.z):say("Nó khựng lại. Chạy đi!",1.9)
		"low":
			if touch:touch.crouch=not touch.crouch
		"lamp":hero.flashlight=not hero.flashlight
		"use":rules.use(focus_id)
		"undo":rules.undo()
		"journal":panel("journal")
		"transcript":
			var text=""
			if d.memory=="absent":text+="Điện thoại    /    Phòng một. Sau tiếng ghế kéo còn một người.\n\n"
			if d.lights[2] or d.dark:text+="Dãy C    /    Cho em sáng thêm chút nữa.\n\n"
			if d.proof.has("carbon"):text+="Loa cuối phòng    /    Tú ơi, về đi. Để mình ký cho.\n\n"
			if d.decision=="signed":text+="Loa quầy    /    Vâng, em đây. Em nhận thay.\n\n"
			if d.outro>=1:text+="Bộ đàm    /    Anh trả phòng rồi…"
			if text.is_empty():text="Chưa có lời nào trên băng."
			paper("transcript","Những câu đã nghe",text)
		_:
			if k in MEMORY:play(k)

func _notification(what):
	if not is_inside_tree():return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if d!=null:record.write()
		mix.stop_all()
		get_tree().quit()
	if what in [NOTIFICATION_WM_GO_BACK_REQUEST,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT] and qa=="":
		if mode=="play":
			panel("pause")
			record.write()

func _input(e):
	if mode=="leaving":return
	if in_court and mode=="play" and e is InputEventKey and e.keycode!=KEY_ESCAPE:return
	if in_court and mode=="play" and e is InputEventMouseButton:return
	if not is_instance_valid(ui) or not ui.is_inside_tree():return
	if e is InputEventMouseMotion:
		if mode=="play" and not mobile:hero.aim(e.relative)
		elif not mobile:ui.hit(e.position,false)
	if e is InputEventScreenDrag and mode=="play":
		if e.index==stick_id:stick=((ui.local(e.position)-ui.STICK)/107.).limit_length()
		elif e.index==look_id:hero.aim(e.relative/ui.ratio*1.32)
	if e is InputEventScreenTouch:
		mobile=true
		if not e.pressed:
			if e.index==stick_id:
				stick_id=-1
				stick=Vector2.ZERO
			if e.index==look_id:look_id=-1
		elif barrier<=0:
			if ui.hit(e.position,true):return
			if mode!="play":return
			var p=ui.local(e.position)
			if p.distance_to(ui.STICK)<189:
				stick_id=e.index
				stick=((p-ui.STICK)/107.).limit_length()
			else:look_id=e.index
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and not mobile and barrier<=0:
		if mode=="play":action("use")
		else:ui.hit(e.position,true)
	if not e is InputEventKey or not e.pressed or e.echo or barrier>0:return
	var k=e.keycode
	if k==KEY_R and mode=="play":action("flash")

	if k==KEY_ESCAPE:
		if mode in ["finish","intro"]:action("main")
		elif mode=="death":action("retry")
		else:panel("pause" if mode=="play" else "play")
	elif mode=="play":
		match k:
			KEY_E,KEY_ENTER,KEY_SPACE:action("use")
			KEY_Q:action("undo")
			KEY_F:action("lamp")
			KEY_M:panel("map")
			KEY_H:action("hint")
			KEY_TAB:action("journal")
	elif k in [KEY_TAB,KEY_M,KEY_E] and mode in ["paper","journal","map"]:panel("play")
	elif ui.hits.size()>0:
		match k:
			KEY_W,KEY_UP,KEY_LEFT:ui.index=posmod(ui.index-1,ui.hits.size())
			KEY_S,KEY_DOWN,KEY_RIGHT:ui.index=posmod(ui.index+1,ui.hits.size())
			KEY_ENTER,KEY_SPACE,KEY_E:action(ui.hits[ui.index][0])

func route():
	var target=rules.target()
	var dest=site.p(target) if target!="" else Vector3(0,1,8)
	if rules.focus()=="back":dest=rules.origin+Vector3(0,0,1.65)
	if d.returned:dest=Vector3(0,1,8)
	if rules.focus()=="return" and site.region(hero.position)=="two":
		dest=Vector3(3.7,1.,-4.8)
	trail=site.graph.path(hero.position,dest)
	breadcrumb=dest
	if trail.size()>15:
		breadcrumb=Vector3(trail[11].x,1.24,trail[11].y)

func _physics_process(dt):
	if mode!="play":return
	if in_court:
		d.time+=dt
		host.world.tick(dt,hero.camera.global_position)
		sub_left=maxf(0,sub_left-dt)
		if sub_left>0:update_volume()
		close_shift(dt)
		return
	if not site:return
	if host and not d.returned and hero.position.z>.55:
		panel("leaving")
		host.leave_library.call_deferred(false,true)
		return
	if host and d.returned and (hero.position.z>.55 or ending>=0):
		if ending<0:
			ending=0
			left=2.5
		pursuit=-1.
		seconds=0.
		mix.rain.volume_db=-54.
		record.write()
		panel("leaving")
		host.return_to_court.call_deferred()
		return
	elapsed+=dt
	if site.nav_dirty:site.set_grid()
	if ending<0:
		hero.tick(dt,.19 if pursuit>=0 and not record.gentle else 0.,true,mobile or sim,vector if sim else stick,sprint if sim else stick.length()>.96,touch.crouch if touch else false)
	else:
		hero.velocity=Vector3.ZERO
		hero.visual(dt,0.,false)
	if touch:
		touch.direction=stick
		touch.sprint=stick.length()>.96
	if hero.position.y< -1:hero.reset_at(site.safe_point(d.checkpoint),0)
	region=site.region(hero.position)
	if region!=d.checkpoint and not d.returned and d.decision=="":
		d.checkpoint=region
		record.write()
	if elapsed>3.8 and site.decals.has("stolen"):
		site.decals.stolen.visible=false
		if not d.doors.has("two"):site.double_body.visible=false
	seconds=maxf(0,seconds-dt)
	sub_left=maxf(0,sub_left-dt)
	if sub_left>0:update_volume()
	if sub_left<=0 and ending<0:mix.rain.volume_db=move_toward(mix.rain.volume_db,-31,dt*18.)
	rules.tick(dt)
	hunt(dt)
	if mode!="play":return
	close_shift(dt)
	guide_clock-=dt
	if guide_clock<=0:
		route()
		guide_clock=.31
	focus_id=site.nearest(hero,rules.target(),d) if ending<0 else ""
	site.marker.visible=focus_id!=""
	if focus_id!="":site.marker.position=site.p(focus_id)+Vector3.UP*.17
	save_timer-=dt
	if save_timer<=0:
		record.write()
		save_timer=9.

func _process(dt):
	if host:
		host.fade=0.
		host.stress=site.hunter.stress if site else 0.
		host.interface.update_fx(dt)
		if host.interface.film:host.interface.film.set_shader_parameter("menu",1. if mode in ["pause","death"] else 0.)
	barrier=maxf(0.,barrier-dt)
	ui.queue_redraw()
