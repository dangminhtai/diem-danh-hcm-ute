extends Node

# Local QA always uses its own user://qa-tai-d104.cfg. No scripted
# repositioning during the route test, including between rooms and floors.
var g
var h
var failed:=false
var folder: String
var steps:=0
var distance:=0.
var test_name: String
var last_step:=""

func run(game,qa_mode: String,output: String) -> void:
	g=game
	h=g.player
	folder=output
	test_name=qa_mode
	g.auto_walk=true
	g.simulation_active=true
	await frames(10)
	if not require(g.mode=="title" and g.profile.location=="user://qa-tai-d104.cfg","boot/profile"):return
	if test_name=="tai-sound":
		await test_sound()
		return
	if test_name.begins_with("tai-frames"):
		await screenshots()
		return
	await route()

func require(value: bool, label: String) -> bool:
	if value and not failed:
		steps+=1
		return true
	if not failed:
		failed=true
		print("D104 FAILED ",label," stage ",g.stage," ",g.mode," position=",h.position," next=",g.next_mark," stair=",g.guide.next_step," street=",g.guide.street_stop," target=",g.find_target())
		for i in h.get_slide_collision_count():
			var c=h.get_slide_collision(i)
			print("contact ",c.get_position()," normal ",c.get_normal()," shape ",c.get_collider_shape_index())
		g.shutdown(1)
	return false

func frames(n: int):
	for i in n:await get_tree().physics_frame

func press(key: int):
	if failed:return
	await frames(6)
	var ev:=InputEventKey.new()
	ev.physical_keycode=key
	ev.pressed=true
	g._input(ev)
	await frames(1)

func look(p: Vector3):
	var d: Vector3=p-h.camera.global_position
	h.rotation.y=atan2(-d.x,-d.z)
	h.pitch=clampf(asin(d.normalized().y),-1.38,1.37)
	h.view.rotation.x=h.pitch

func step_toward(dest: Vector3, fast: bool=false):
	var a: Vector3=h.position
	var v:=Vector3(dest.x-a.x,0,dest.z-a.z)
	look(dest)
	var motion: Vector3=h.basis.inverse()*v.normalized()
	g.qa_fast=fast
	g.qa_vector=Vector2(motion.x,motion.z)
	await get_tree().physics_frame
	distance+=a.distance_to(h.position)

func halt():
	g.qa_vector=Vector2.ZERO
	g.qa_fast=false

func walk(x: float,z: float,fast:=false,tolerance:=.23):
	if failed:return
	var start: Vector3=h.position
	for i in 4200:
		if Vector2(h.position.x-x,h.position.z-z).length()<=tolerance:
			halt()
			return
		if g.mode!="play":break
		if i%80==79:
			if start.distance_to(h.position)<.11:break
			start=h.position
		await step_toward(Vector3(x,h.position.y+1.22,z),fast)
	halt()
	require(false,"walk to "+str(Vector2(x,z)))

func follow(until: int,key: String="",fast:=false):
	if failed:return
	var start: Vector3=h.position
	var stop:=-1
	var corner:=-1
	for i in 12600:
		if g.stage==until and key=="":halt(); return
		if key!="":
			var p: Vector3=g.world.interact[key].p
			if h.camera.global_position.distance_to(p)<g.world.interact[key].radius-.092:
				look(p)
				if g.find_target()==key:halt(); return
		if g.mode!="play":break
		if i%120==119:
			if start.distance_to(h.position)<.41:break
			start=h.position
		if stop!=g.guide.street_stop or corner!=g.guide.next_step:
			stop=g.guide.street_stop
			corner=g.guide.next_step
			print("  turn ",g.stage,"/",stop,"/",corner," ",h.position)
		if g.marker_timer<=0.:g.next_mark=g.guide.aim(g)
		await step_toward(g.next_mark,fast)
	halt()
	require(false,"follow "+str(until)+" "+key)

func act(key: String,stage: int,mode: String="play"):
	if failed:return
	halt()
	var pos: Vector3=g.world.interact[key].p
	look(pos)
	if not require(g.find_target()==key,"focus "+key):return
	await press(KEY_E)
	require(g.stage==stage and g.mode==mode,"action "+key)
	print("interaction ",key," → ",g.stage," ",g.mode," ",h.position)
	if mode=="note":
		if key=="phone":
			await press(KEY_ESCAPE)
			if not require(g.mode=="note" and not g.phone_seen,"cannot dismiss missed calls instantly"):return
			await frames(56)
		await press(KEY_E)

func check_disk() -> bool:
	var other=g.Profile.new()
	other.load_data(true)
	other.read_file()
	return require(other.saved and other.checkpoint==g.profile.checkpoint and other.checkpoint.items==g.items and other.checkpoint.stage==g.stage,"saved checkpoint "+str(g.stage))

func route():
	if not require(g.settings.subtitles and g.settings.voice==90,"default subtitles and voice"):return
	for id in g.Case.LINES:
		var vo=g.audio.streams.get("vo_"+id)
		if not require(vo is AudioStreamOggVorbis and vo.get_length()>.25 and not vo.loop,"voice "+id):return
	g.command("new")
	if not require(g.mode=="wake" and g.alarm_on,"wake"):return
	await frames(175)
	if not require(g.mode=="play" and g.alarm_on,"down from bed"):return
	await act("alarm",0)
	if not require(not g.alarm_on,"alarm off"):return
	if not require(not g.usable("bag") and not g.usable("coat") and not g.usable("exit"),"no skip before 14 calls"):return
	if not require(g.world.clear_between(h.camera.global_position,g.world.get_node("Keepsake").global_position),"photo visible from start"):return
	if not require(g.world.has_node("Keepsake") and not g.world.interact.has("Keepsake"),"silent photo"):return
	await act("phone",0,"note")
	if not require(g.phone_seen,"phone seen"):return
	look(g.world.souvenir.global_position)
	if not require(g.find_target()=="","no overlapping desk prompt on keepsake"):return
	await frames(22)
	await act("bag",0)
	if not check_disk():return
	await follow(-1,"coat")
	await act("coat",1)
	await act("exit",2)
	await frames(45)
	if not check_disk():return
	# Walk until the library line has played. Reload the previous safe pavement waypoint.
	for i in 4400:
		if g.memory.seen.has("library"):break
		await step_toward(g.next_mark)
	halt()
	await frames(65)
	if not require(g.memory.seen.has("courtyard") and g.narration==g.Case.LINES.library,"library voice"):return
	if not check_disk():return
	var before: Dictionary=g.memory.seen.duplicate()
	g.command("checkpoint")
	await frames(15)
	if not require(g.memory.seen==before and not g.enemy.visible and g.pocket_time<=0. and not g.story_once("library"),"mid-route cue memory"):return
	var old=g.profile.checkpoint.duplicate(true)
	old.erase("memory")
	var migrated=g.StoryMemory.new()
	migrated.restore(old,Vector3(29,0,-172))
	if not require(g.profile.valid(old) and migrated.seen.has("courtyard") and migrated.seen.has("library") and not migrated.seen.has("light"),"legacy save"):return
	await follow(3)
	if not require(g.stage==3,"arrive at A"):return
	if not require(g.memory.seen.has("courtyard") and g.memory.seen.has("library"),"B sight and pocket check"):return
	if not require(g.director.court_time<0. and not g.enemy.visible,"courtyard clears"):return
	if not check_disk():return
	await follow(4)
	if not require(g.stage==4,"reach class"):return
	if not require(g.memory.seen.has("teacher") and g.memory.seen.has("lecture") and g.memory.seen.has("pen_heard"),"heard the classroom while climbing"):return
	await follow(-1,"register")
	await act("register",5,"note")
	await frames(148)
	if not require(g.memory.answers==1 and g.narration=="Dạ.","back row answers"):return
	if not check_disk():return
	g.command("checkpoint")
	await frames(30)
	await act("register",5,"note")
	await frames(158)
	if not require(g.memory.answers==2 and g.narration=="Dạ.","near answer"):return
	await act("register",5,"note")
	await frames(90)
	if not require(g.memory.answers==2 and g.reply_wait<=0. and g.narration_time<=0.,"empty third reading"):return
	await frames(89)
	if not require(g.world.seat.position.distance_to(g.world.seat_base.origin)>.3 and g.memory.seen.has("scrape"),"the third reading moves the chair without a voice"):return
	await follow(-1,"pen")
	await act("pen",6,"note")
	if not require(g.spoken_id=="plea" and g.narration_time>3. and g.mode=="play","message audible through early close"):return
	if not check_disk():return
	await follow(-1,"switch")
	await act("switch",6,"switch")
	await press(KEY_1)
	await press(KEY_3)
	await press(KEY_ENTER)
	if not require(g.stage==6 and g.mode=="switch" and not g.world.powered,"diagram required"):return
	await press(KEY_ESCAPE)
	await follow(-1,"diagram")
	await act("diagram",6,"note")
	if not require(g.memory.diagram_read and g.target_key()=="switch","diagram found"):return
	if not check_disk():return
	await follow(-1,"switch")
	await act("switch",6,"switch")
	await press(KEY_2)
	await press(KEY_ENTER)
	if not require(g.mode=="death","shock"):return
	g.command("checkpoint")
	if not require(g.mode=="play" and g.items.has("pen") and g.stage==6 and g.memory.diagram_read and g.memory.answers==2,"shock/retry"):return
	await follow(-1,"switch")
	await act("switch",6,"switch")
	await press(KEY_1)
	await press(KEY_3)
	await press(KEY_ENTER)
	if not require(g.mode=="play" and g.stage==7 and g.world.powered and g.world.wall_clock.visible and g.world.second_hand.visible and g.world.wall_clock is MeshInstance3D,"power"):return
	await follow(-1,"clock")
	await act("clock",8)
	if not require(g.menu_eye.current and g.director.inspect_time>0. and g.spoken_id=="clock","clock close-up"):return
	await frames(346)
	if not require(h.camera.current and g.director.inspect_time<=0.,"clock returns camera"):return
	if not require(g.narration.contains("bảo vệ"),"clock dialogue"):return
	await follow(-1,"broken")
	await act("broken",9,"note")
	if not check_disk():return
	await follow(-1,"guard")
	await act("guard",10)
	await follow(-1,"blocked")
	await act("blocked",11)
	await follow(-1,"lift")
	await act("lift",11,"lift")
	await frames(482)
	if not require(g.stage==12 and g.loops==1 and h.is_on_floor() and h.position.y>12.6,"lift→4"):return
	await act("repeat",12,"lift")
	await frames(482)
	if not require(g.stage==12 and g.loops==2 and h.is_on_floor() and h.position.y>12.6,"repeat→4"):return
	for trip in [3,4,5]:
		await act("repeat",12,"lift")
		await frames(77)
		if not require(g.director.variant==trip-1 and g.enemy.visible==(trip==4),"lift apparition "+str(trip)):return
		await frames(52)
		if not require(g.world.fingers.visible==(trip==5),"lift hand "+str(trip)):return
		await frames(353)
		if not require(g.loops==trip and g.mode=="play" and g.stage==12 and not g.world.fingers.visible and not g.enemy.visible,"safe lift exit "+str(trip)):return
	await follow(-1,"stop")
	await act("stop",12)
	await frames(90)
	if not require(g.narration==g.Case.LINES.rest and not g.enemy.visible,"rest dialogue before ghost"):return
	await frames(199)
	if not require(g.spoken_id=="reply","whisper at the empty bench"):return
	await frames(ceil(g.REST_DURATION*60.)-279)
	if not require(g.stage==13 and g.enemy.visible and g.enemy.hunting,"chase"):return
	if not check_disk():return
	await frames(371)
	if not require(g.mode=="death","caught"):return
	g.command("checkpoint")
	if not require(g.mode=="play" and g.stage==13 and g.enemy.visible,"chase retry"):return
	await follow(-1,"hammer",true)
	await act("hammer",14)
	if not check_disk():return
	await follow(-1,"window",true)
	await act("window",14)
	await frames(90)
	if not require(g.stage==15 and g.items.size()==5 and g.world.broken_glass and not g.enemy.awake and g.mode=="play","glass/window"):return
	if not check_disk():return
	await press(KEY_TAB)
	if not require(g.mode=="journal","journal"):return
	g.command("broken")
	if not require(g.mode=="note" and g.note_key=="broken","recheck broken"):return
	await press(KEY_E)
	await press(KEY_M)
	if not require(g.mode=="atlas","map"):return
	await press(KEY_M)
	await press(KEY_TAB)
	await press(KEY_ESCAPE)
	if not require(g.mode=="pause","pause"):return
	g.command("settings")
	g.change_option("reduced",1)
	g.command("sound")
	g.change_option("subtitles",1)
	g.change_option("voice",-2)
	g.back_out()
	if not require(g.mode=="settings" and g.interface.selection==3,"audio return"):return
	var prefs=g.Profile.new()
	prefs.load_data(true)
	prefs.read_file()
	if not require(not prefs.settings.subtitles and prefs.settings.voice==80 and prefs.settings.volume==68 and prefs.saved,"audio preferences on disk"):return
	g.back_out()
	if not require(g.settings.reduced and g.mode=="pause","options"):return
	g.command("title")
	g.command("continue")
	await frames(25)
	if not require(g.mode=="play" and g.stage==15 and g.world.broken_glass and g.loops==5 and g.items.size()==5 and g.toast_time<=0.,"resume at window without draft overlay"):return
	g.command("journal")
	g.command("plea")
	if not require(g.spoken_id=="plea" and g.audio.speaker.stream==g.audio.streams.vo_plea and not g.settings.subtitles,"journal replays the plea with captions off"):return
	await press(KEY_E)
	g.command("register")
	await press(KEY_E)
	if not require(g.mode=="journal" and g.reply_wait<=0.,"no answers outside the classroom"):return
	print("D104 PASS ",steps," checks / walked ",snappedf(distance,.1)," m / ",g.items.keys())
	g.shutdown()

func photo(label: String):
	for i in 7:await RenderingServer.frame_post_draw
	var img:=get_viewport().get_texture().get_image()
	if not require(img.save_png(folder.path_join(label+".png"))==OK,"write "+label):return
	print("FRAME ",label," ",img.get_size())

func view(label: String,stage: int,at: Vector3,toward: Vector3,torch:=true):
	g.set_mode("play")
	g.stage=stage
	g.items={}
	if stage>0:g.items={"torch":true,"coat":true}
	if stage>=6:g.items.pen=true
	if stage>=9:g.items.broken=true
	if stage>=14:g.items.hammer=true
	g.world.set_progress(stage,g.items)
	g.world.door_amount=1. if stage>=2 else 0.
	g.world.dark=1. if stage!=2 else 0.
	h.reset_at(at,0.)
	h.flashlight=torch
	h.visual(0.,0.,stage!=0)
	look(toward)
	g.nearest=g.find_target()
	g.guide.reset(at)
	g.next_mark=g.guide.aim(g)
	g.save_clock=0.
	g.narration_time=0.
	g.fade=0.
	g.world.blackout=0.
	g.world.tick(.028,h.camera.global_position)
	g.hammer(0.)
	await photo(label)

func screenshots():
	if not require(DisplayServer.get_name()!="headless","display"):return
	g.simulation_active=false
	await photo("00-title")
	g.command("new")
	await photo("01-wakeup")
	await view("02-dorm",0,g.START,Vector3(18.666,.928,-307.551),false)
	await view("02-keepsake",0,g.START,g.world.get_node("Keepsake").global_position,false)
	g.read("wakeup")
	g.input_delay=.9
	await frames(63)
	await photo("02-phone")
	if not require(g.world.handset.active and not g.world.handset.desk.visible,"Blender handset lifted from desk"):return
	g.back_out()
	await frames(3)
	if not require(not g.world.handset.active and g.world.handset.desk.visible,"handset back on desk"):return
	await view("03-coat",0,Vector3(20.16,.03,-307.44),Vector3(21.2,1.46,-303.14),false)
	await view("04-KTX",2,Vector3(13.67,0,-281.445),Vector3(19.19,4.23,-301.4))
	await view("05-B",2,Vector3(13.11,0,-266.167),Vector3(10.7,2.66,-243.8))
	await view("06-Bcourt",2,Vector3(13.12,0,-246.9),Vector3(4.61,2.231,-237.21))
	await view("07-library",2,Vector3(29.744,0,-169.7),Vector3(8.321,4.66,-146.81))
	g.command("campus")
	await photo("08-map")
	await view("09-A5-back",2,Vector3(26.393,0,-32.7),Vector3(47.01,5.997,-16.0))
	await view("10-A5",2,Vector3(70.229,.01,-1.56),Vector3(35.,4.01,-1.79))
	await view("11-atrium",3,Vector3(58.16,.02,-2.721),Vector3(25.54,2.42,-2.264))
	await view("12-stair",3,Vector3(56.02,.01,-5.92),Vector3(56.46,2.196,-12.366))
	await view("12-landing",3,Vector3(56.11,10.65,-14.56),Vector3(57.02,12.28,-18.73))
	await view("13-upstairs",3,Vector3(58.03,12.78,-6.53),Vector3(29.72,13.991,-6.61))
	await view("14-class",4,Vector3(35.58,12.78,-10.04),Vector3(25.414,14.18,-14.19))
	await view("15-board",4,Vector3(28.81,12.78,-12.012),Vector3(23.615,14.392,-13.901))
	g.read("register")
	await photo("16-register")
	await view("17-pen",5,Vector3(30.761,12.78,-12.23),Vector3(31.123,13.584,-13.591))
	g.read("plea")
	await photo("18-plea")
	await frames(117)
	await photo("18-plea-full")
	g.change_option("subtitles",1)
	await photo("18-silent")
	g.change_option("subtitles",1)
	await view("19-power",6,Vector3(23.253,12.78,-6.45),Vector3(21.106,14.192,-7.469))
	g.set_mode("switch")
	await photo("20-circuit")
	g.read("diagram")
	await photo("20-plan")
	g.memory.diagram_read=true
	g.set_mode("switch")
	await photo("20-panel")
	await view("21-clock",7,Vector3(26.311,12.78,-11.921),Vector3(23.79,15.184,-13.43))
	await view("21-face",7,Vector3(25.34,12.78,-13.43),g.world.wall_clock.global_position,false)
	g.stage=8
	g.director.inspect_time=2.65
	g.director.inspect_clock(g,.86)
	h.visual(0.,0.,false)
	g.say("clock")
	await photo("21-inspect")
	g.director.inspect_clock(g,3.)
	await view("21-door",7,Vector3(25.48,12.78,-6.58),Vector3(28.53,14.04,-11.73),false)
	g.world.examinees.show()
	await photo("21-occupied")
	g.world.examinees.hide()
	await view("22-phone",8,Vector3(57.985,2.21,-13.67),Vector3(56.94,2.17,-15.08))
	g.read("broken")
	await photo("23-glass")
	await view("24-guard",9,Vector3(24.12,.01,-2.21),Vector3(23.38,1.216,-4.17))
	await view("25-shut",10,Vector3(54.89,.01,-1.31),Vector3(61.31,1.646,-1.21))
	await view("26-lift",11,Vector3(23.313,.01,-2.26),Vector3(20.41,1.46,-1.39))
	await view("27-rest",12,Vector3(21.431,12.78,-6.06),Vector3(24.27,13.917,-6.144))
	g.command("campus")
	await photo("28-floor")
	await view("29-case",13,Vector3(36.071,12.78,-6.176),Vector3(40.29,14.18,-7.525))
	g.pursue(false)
	g.world.blackout=0.
	look(g.enemy.position+Vector3.UP*1.683)
	await photo("30-ghost")
	g.off_threat()
	await view("31-window",14,Vector3(50.35,12.79,-15.096),Vector3(50.367,14.41,-18.873))
	await view("32-out",15,Vector3(50.318,12.78,-18.352),Vector3(50.38,8.304,-30.122))
	g.command("journal")
	await photo("33-items")
	g.set_mode("pause")
	await photo("34-pause")
	g.command("settings")
	g.interface.selection=3
	await photo("35-options")
	if not require(g.interface.targets.size()==10 and g.interface.targets[3][1]=="sound","single audio entry"):return
	var adapter:String = g.gpu_name
	if not require(not adapter.is_empty() and not g.gpu_api.is_empty(),"actual graphics adapter"):return
	for test in [[.86,1],[1.,1],[.72,1]]:
		if not require(is_equal_approx(get_viewport().scaling_3d_scale,test[0]),"actual 3D scale %s"%test[0]):return
		print("GPU PRESET ",g.settings.detail," ",g.render_info())
		g.change_option("quality",test[1])
		await RenderingServer.frame_post_draw
	g.change_option("quality",-1)
	g.interface.option_click(g.interface.off+Vector2(1193,450)*g.interface.ratio)
	if not require(g.mode=="sound","mouse opens audio settings"):return
	await photo("35-sound")
	if not require(g.settings.subtitles,"captions default to on"):return
	g.interface.option_click(g.interface.off+Vector2(1367,338)*g.interface.ratio)
	if not require(not g.settings.subtitles,"mouse disables captions"):return
	await photo("36-no-subtitles")
	await press(KEY_ESCAPE)
	if not require(g.mode=="settings" and g.interface.selection==3,"return to audio row"):return
	await press(KEY_ENTER)
	if not require(g.mode=="sound","keyboard opens audio settings"):return
	await press(KEY_DOWN)
	await press(KEY_RIGHT)
	if not require(g.settings.subtitles,"keyboard enables captions"):return
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	if not require(g.mode=="pause","return to pause after audio"):return
	print("GPU PASS ",g.render_info()," ",g.gpu_name," scale ",get_viewport().scaling_3d_scale)
	print("D104 FRAMES PASS ",steps)
	g.shutdown()

func test_sound():
	g.simulation_active=false
	g.audio.silent=false
	g.audio.volume(68,false,90)
	var audio_bus:=AudioServer.get_bus_index("Dialogue")
	var tap:=AudioEffectCapture.new()
	tap.buffer_length=2.
	AudioServer.add_bus_effect(audio_bus,tap)
	g.showing_menu=false
	g.set_mode("play")
	h.reset_at(Vector3(30.24,12.76,-12.2),.0)
	g.stage=6
	g.read("plea")
	if not require(g.Case.LINES.plea=="Nếu là anh… cứu em.","match both lines of the handwriting"):return
	if not require(g.audio.speaker.playing and g.narration==g.Case.LINES.plea,"speaking on the page"):return
	await capture(tap,"plea")
	if failed:return
	g.back_out()
	if not require(g.audio.speaker.playing and not g.audio.speaker.stream_paused,"leaving the page keeps the plea audible"):return
	g.set_mode("pause")
	if not require(g.audio.speaker.stream_paused,"pause voice"):return
	g.command("settings")
	g.command("sound")
	g.change_option("subtitles",1)
	g.change_option("voice",-20)
	if not require(AudioServer.is_bus_mute(audio_bus) and not AudioServer.is_bus_mute(0),"voice mute independent of master"):return
	g.change_option("voice",18)
	g.back_out()
	g.back_out()
	g.back_out()
	if not require(g.mode=="play" and not g.audio.speaker.stream_paused and not g.settings.subtitles,"resume with captions off"):return
	g.audio.end_speech()
	g.say("near",h.camera.global_position+Vector3(.15,0.,-1.4))
	if not require(is_instance_valid(g.audio.student) and g.audio.student.bus=="HallVoice","spatial speech routed"):return
	await capture(tap,"near")
	if failed:return
	g.audio.reset_scene()
	if not require(not g.audio.speaker.playing and not is_instance_valid(g.audio.student),"clear voice on reset"):return
	# A fixed-step headless run exits faster than the audio thread mixes two blocks.
	var start:=Time.get_ticks_msec()
	while Time.get_ticks_msec()-start<220:await get_tree().process_frame
	AudioServer.remove_bus_effect(audio_bus,0)
	print("D104 SOUND PASS ",steps)
	g.shutdown()

func capture(tap: AudioEffectCapture, name_: String):
	tap.clear_buffer()
	var t:=Time.get_ticks_msec()
	var peak:=0.
	while Time.get_ticks_msec()-t<1850 and peak<.02:
		await get_tree().process_frame
		var count:=tap.get_frames_available()
		if count>0:
			for frame in tap.get_buffer(count):
				peak=maxf(peak,frame.length())
	print("Audio capture ",name_," peak ",peak)
	require(peak>.001,"non-silent dialogue "+name_)
