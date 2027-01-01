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
	seed(104401)
	g=game
	h=g.player
	folder=output
	test_name=qa_mode
	g.auto_walk=true
	g.simulation_active=true
	await frames(10)
	if not require(g.mode=="title" and g.profile.location=="user://qa-tai-d104.cfg","boot/profile"):return
	if test_name.begins_with("tai-call"):
		var qa=preload("res://Scripts/check_call.gd").new()
		await qa.run(self,test_name)
		if not failed:g.shutdown()
		return
	if test_name=="tai-cover":
		for key in ["trunk_scratch","snap_wet"]:
			if not require(g.audio.streams[key].get_length()>.3,"contact sound "+key):return
		# Probe the blind side of both banks separately from the continuous walk.
		g.profile.unlocked=15
		g.profile.court_unlocked=18
		if not require(g.profile.record(g.profile.court_scene_start(9)),"valid F1 entry"):return
		g.command("continue")
		await frames(32)
		var a=g.ritual.carbon.relay
		await press(KEY_R)
		if not require(a.chase,"chase before cover"):return
		for bank in g.world.F1_CASES:
			g.ritual.place(bank+Vector3.BACK*1.32,0.,0.)
			g.enemy.position=bank+Vector3.FORWARD*4.
			a.lure=0.
			g.qa_low=true
			h.flashlight=false
			await frames(24)
			if not require(a.hiding,"crouch behind field case"):return
			h.flashlight=true
			await frames(3)
			if not require(not a.hiding,"beam reveals cover"):return
		g.qa_low=false
		g.ritual.place(Vector3(144.,.03,-28.),0.,0.)
		g.enemy.position=Vector3(144.,.03,-59.)
		a.cooldown=0.
		look(a.PA[4]+Vector3.UP*2.)
		await press(KEY_T)
		if not require(a.cooldown>0. and a.lure==0.,"broken horn cannot lure"):return
		await frames(45)
		look(a.PA[3]+Vector3.UP*2.)
		await press(KEY_T)
		if not require(a.target==3 and a.lure>0.,"manual speaker aim"):return
		var first_lure:float=a.lure
		a.cooldown=0.
		a.transmit(3)
		if not require(a.lure<first_lure,"repeating a speaker loses effectiveness"):return
		g.command("title")
		print("COVER PASS ",steps)
		g.shutdown()
		return
	if test_name in ["tai-carbon","tai-carbon-frames"]:
		g.profile.unlocked=15
		g.profile.court_unlocked=11
		g.profile.record(g.profile.court_scene_start(4))
		g.command("continue")
		if test_name=="tai-carbon-frames":await carbon_frames()
		else:await carbon_route()
		if not failed:g.shutdown()
		return
	if test_name=="tai-court-frames":
		await court_frames()
		return
	if test_name=="tai-court":
		g.profile.unlocked=15
		g.profile.record(g.profile.scene_start(15))
		g.command("continue")
		await court_route()
		if not failed:g.shutdown()
		return
	if test_name=="tai-lift":
		g.profile.unlocked=11
		g.replay_from(11)
		await frames(18)
		await lift_route()
		return
	if test_name=="tai-layout":
		await test_layout()
		return
	if test_name=="tai-type":
		g.simulation_active=false
		await photo("title")
		g.command("new")
		await view("board",8,Vector3(27.69,12.78,-12.87),Vector3(23.65,14.47,-13.07))
		g.set_mode("pause",5)
		await photo("pause")
		g.command("settings")
		await photo("settings")
		g.set_mode("play")
		g.read("register")
		await photo("register")
		g.set_mode("death")
		await photo("death")
		print("TYPE PASS")
		g.shutdown()
		return
	if test_name=="tai-sound":
		await test_sound()
		return
	if test_name=="tai-frames-lift":
		g.simulation_active=false
		g.showing_menu=false
		g.stage=11
		g.items={"torch":true,"coat":true,"pen":true,"broken":true}
		g.world.set_progress(11,g.items)
		h.reset_at(Vector3(23.00,.025,-2.01),1.92,-.12)
		g.begin_lift()
		for mark in [1.,2.31,3.68,4.98,5.94,7.12]:
			while g.mode=="lift" and g.lift_time<mark:await frames(1)
			await photo("lift-"+str(mark))
		while g.mode=="lift":await frames(1)
		g.loops=2
		g.begin_lift()
		await frames(126)
		g.select_landing()
		while g.lift_time<3.37:await frames(1)
		await photo("lift-overload")
		g.cabin.aim(Vector2(-650,190),1.)
		await photo("lift-look")
		while g.mode=="lift":await frames(1)
		if not require(g.stage==12 and g.loops==3 and not g.cabin.visible and h.camera.current,"leave cabin"):return
		print("D104 LIFT PASS ",steps)
		g.shutdown()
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
		if key=="pen":
			if not require(g.note_key=="pen" and g.spoken_id=="ink" and not g.items.has("pen"),"inspect stained pen before pickup"):return
			await press(KEY_ESCAPE)
			if not require(g.note_key=="pen","debounce accidental double input"):return
			await frames(19)
			await press(KEY_E)
			await frames(102)
			if not require(g.note_key=="plea" and g.items.has("pen") and g.stage==6,"pocket pen before the plea"):return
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
		if id in g.Case.CUES:
			var length:float=vo.get_length()
			if not require(g.Case.caption(id,length-.5,length)==g.Case.LINES[id],"full line before end "+id):return
	if not require(g.Case.caption("plea",1.6,3.98)=="Nếu là anh…" and g.Case.caption("plea",2.8,3.98)==g.Case.LINES.plea,"plea pauses before both final words"):return
	if not require(g.Case.caption("window",.35,1.58)=="" and g.Case.caption("window",1.07,1.58)==g.Case.LINES.window,"short window take remains readable"):return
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
	await frames(8)
	if not require(g.spoken_id=="missed" and g.narration_time>0.,"missed calls after quick close"):return
	await frames(ceili(g.narration_time*60.)+6)
	if not require(g.spoken_id=="exam","exam follows the reaction"):return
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
	var checked_glance:=false
	for i in 4400:
		if g.memory.seen.has("library"):break
		if g.director.court_time>=0. and not checked_glance:
			halt()
			h.flashlight=false
			look(g.director.COURT+Vector3.UP*1.52)
			await frames(79)
			if not require(g.enemy.visible and absf(g.enemy.head.rotation.y)>1.3,"courtyard glance survives base animation"):return
			if not require(g.memory.seen.has("first_fright") and g.spoken_id=="gasp","first sight breath"):return
			checked_glance=true
			h.flashlight=true
		await step_toward(g.next_mark)
	halt()
	await frames(65)
	if not require(g.memory.seen.has("courtyard") and g.narration==g.Case.LINES.library,"library voice"):return
	if not check_disk():return
	if not require(checked_glance and g.world.wet_prints.visible,"wet prints after the courtyard encounter"):return
	var before: Dictionary=g.memory.seen.duplicate()
	g.command("checkpoint")
	await frames(15)
	if not require(g.memory.seen==before and not g.enemy.visible and g.pocket_time<=0. and not g.story_once("library"),"mid-route cue memory"):return
	if not require(g.world.wet_prints.visible,"the trace remains after a reload"):return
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
	# The book cannot reveal the number of papers before the player looks.
	look(g.world.interact.register.p)
	await press(KEY_E)
	await frames(196)
	if not require(g.memory.seen.has("next_page") and g.world.chair.position.distance_to(g.world.chair_base.origin)>.16,"long reading shifts the empty seat"):return
	if not require(g.mode=="note" and not g.memory.seen.has("papers") and not g.memory.linked(),"read 40/41 only"):return
	await press(KEY_E)
	if not require(g.reply_wait>g.narration_time and not g.usable("pen"),"room falls silent before the reply"):return
	await frames(ceili(g.reply_wait*60.)+6)
	if not require(g.spoken_id=="far" and g.reply_cooldown>0.,"first reply has priority over the pen"):return
	await frames(97)
	if not require(g.memory.answers==1 and g.narration=="Dạ.","back row answers"):return
	if not check_disk():return
	g.command("checkpoint")
	await frames(30)
	if not require(g.target_key()=="papers" and not g.usable("pen"),"papers before deduction"):return
	await follow(-1,"papers")
	await act("papers",5,"note")
	if not require(g.target_key()=="register" and not g.usable("pen"),"return to the roll"):return
	await follow(-1,"register")
	await act("register",5,"note")
	await frames(158)
	if not require(g.memory.linked() and g.spoken_id=="near" and g.narration==g.Case.LINES.near,"near answer"):return
	await frames(ceili(g.reply_cooldown*60.)+3)
	await act("register",5,"note")
	await frames(90)
	if not require(g.memory.answers==2 and g.reply_wait<=0. and g.narration_time<=0.,"empty third reading"):return
	await frames(89)
	if not require(g.world.seat.position.distance_to(g.world.seat_base.origin)>.3 and g.memory.seen.has("scrape"),"the third reading moves the chair without a voice"):return
	var moved: Transform3D=g.world.seat.transform
	g.command("checkpoint")
	await frames(20)
	if not require(moved.is_equal_approx(g.world.seat.transform) and g.director.scrape_wait<0.,"chair stays moved silently"):return
	await follow(-1,"pen")
	await act("pen",5,"note")
	if not require(g.spoken_id=="plea" and g.narration_time>0. and g.mode=="play","message audible through early close"):return
	if not check_disk():return
	await frames(ceili(g.narration_time*60.)+25)
	if not require(g.spoken_id=="answer" and g.narration_time>0.,"anonymous answer follows broken plea"):return
	await follow(-1,"search")
	await act("search",6)
	look(h.camera.global_position+Vector3.BACK)
	await frames(245)
	if not require(not g.memory.seen.has("crossing") and g.target_key()=="search","looking away does not consume the shadow"):return
	look(g.world.interact.search.p)
	await frames(12)
	if not require(g.memory.seen.has("crossing") and g.enemy.visible,"apparition in sight"):return
	await frames(69)
	g.command("checkpoint")
	await frames(9)
	if not require(not g.enemy.visible and g.target_key()=="switch","shadow already witnessed"):return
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
	if not require(g.mode=="play" and g.memory.seen.has("trip") and g.world.blackout>0. and not g.world.powered,"recoverable short"):return
	g.command("checkpoint")
	if not require(g.mode=="play" and g.items.has("pen") and g.stage==6 and g.memory.diagram_read and g.memory.answers==2,"shock/retry"):return
	await follow(-1,"switch")
	await act("switch",6,"switch")
	await press(KEY_1)
	await press(KEY_3)
	await press(KEY_ENTER)
	if not require(g.mode=="play" and g.stage==7 and g.world.powered and g.world.wall_clock.visible and g.world.second_hand.visible and g.world.wall_clock is MeshInstance3D,"power"):return
	if not require(g.world.tubes.size()==5,"two lit classroom fittings, three corridor fittings"):return
	if not require(g.world.examinees.get_child_count()==39,"39 shadows with two places missing and the coat left alone"):return
	var crystal: MeshInstance3D=g.world.wall_clock.get_node("ClockGlass/Crystal")
	var plate:=crystal.get_aabb()
	if not require(crystal.is_visible_in_tree() and plate.position.z>g.world.second_hand.get_aabb().end.z and plate.end.x<.10,"fractures sit above the seconds hand and clear 2 and 3"):return
	var display: Label3D=g.world.detail_scene.get_node("BrokenPhone/DisplayTime")
	if not require(display.is_visible_in_tree() and display.text=="02:15","phone lit before pickup"):return
	await follow(-1,"clock")
	if not require(g.memory.seen.has("class_return") and not g.world.examinees.visible,"doorway shadows vanish before the clock"):return
	await act("clock",8)
	if not require(g.menu_eye.current and g.director.inspect_time>0. and g.spoken_id=="clock","clock close-up"):return
	await press(KEY_ESCAPE)
	if not require(g.mode=="pause","pause in clock close-up"):return
	var remaining: float=g.director.inspect_time
	await press(KEY_ESCAPE)
	if not require(g.menu_eye.current and g.director.inspect_time>=remaining-.05,"resume at the cracked dial"):return
	var seen_moving:=false
	var held_frames:=0
	var longest_hold:=0
	for i in 116:
		await frames(1)
		if not g.world.second_hand.basis.is_equal_approx(g.world.hand_basis):
			seen_moving=true
			held_frames=0
		elif seen_moving:
			held_frames+=1
			longest_hold=maxi(longest_hold,held_frames)
	if not require(longest_hold>=24,"the seconds hand returns and holds its notch"):return
	await frames(230)
	if not require(h.camera.current and g.director.inspect_time<=0.,"clock returns camera"):return
	if not require(g.narration==g.Case.LINES.clock,"clock dialogue"):return
	g.command("journal")
	g.command("clock_note")
	if not require(g.mode=="note" and g.note_key=="clock_note" and not g.items.has("broken"),"clock note without the phone"):return
	g.back_out()
	g.back_out()
	await follow(-1,"broken")
	await act("broken",9,"note")
	if not require(not display.is_visible_in_tree() and g.target_key()=="guard","phone and time leave the landing together"):return
	if not check_disk():return
	await act("heel",9)
	if not require(g.world.heel_fill.visible and g.menu_eye.current and g.memory.seen.has("heel"),"optional heel insert"):return
	await frames(266)
	if not require(not g.world.heel_fill.visible and h.camera.current and not g.usable("heel") and g.director.landing_step<=0.,"a single heel sound after Tài speaks"):return
	g.command("checkpoint")
	await frames(18)
	if not require(g.memory.seen.has("heel") and not display.is_visible_in_tree() and g.director.landing_step<0. and g.items.size()==4,"landing stays silent after reload"):return
	await follow(-1,"guard")
	await act("guard",10)
	await frames(ceili(g.narration_time*60.)+70)
	if not require(g.memory.seen.has("guard_answer") and g.narration_time<=0.,"vibration behind the desk"):return
	await follow(-1,"blocked")
	await act("blocked",11)
	await lift_route()
	if failed:return
	await follow(-1,"stop")
	await act("stop",12)
	await press(KEY_TAB)
	if not require(g.mode=="play","no journal interruption at the bench"):return
	await frames(83)
	if not require(g.narration==g.Case.LINES.rest and not g.enemy.visible,"rest dialogue before ghost"):return
	await frames(239)
	if not require(g.spoken_id=="reply","whisper at the empty bench"):return
	await frames(ceil(g.REST_DURATION*60.)-319)
	if not require(g.stage==13 and g.enemy.visible and g.enemy.hunting,"chase"):return
	# Wait until the initial 314 ms blackout has passed.
	await frames(24)
	var darkened:=0
	for tube in g.world.tubes:
		if tube.position.z> -8. and not tube.visible:darkened+=1
	if not require(darkened==1,"the first corridor light goes out behind the ghost"):return
	if not check_disk():return
	await frames(347)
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
	if not require(g.mode=="play" and g.stage==15 and g.world.broken_glass and g.loops==6 and g.items.size()==5 and g.toast_time<=0.,"resume at window without draft overlay"):return
	g.command("journal")
	g.command("plea")
	if not require(g.note_key=="plea" and g.audio.recall.stream==g.audio.streams.vo_plea and not g.settings.subtitles,"journal replays the plea with captions off"):return
	await press(KEY_E)
	g.command("register")
	await press(KEY_E)
	if not require(g.mode=="journal" and g.reply_wait<=0.,"no answers outside the classroom"):return
	g.command("title")
	var main_save:Dictionary=g.profile.checkpoint.duplicate(true)
	if not require(g.profile.unlocked==15 and prefs.unlocked==15,"all scene starts saved"):return
	g.command("new")
	g.command("start")
	if not require(g.mode=="wake" and g.stage==0 and g.alarm_on and g.items.is_empty(),"restart at the first checkpoint"):return
	await frames(175)
	g.command("title")
	g.command("chapters")
	if not require(g.mode=="chapters" and g.profile.unlocked==15,"restart preserves all unlocked checkpoints"):return
	for step in range(1,16):
		g.command("scene_"+str(step))
		await frames(9)
		if not require(g.stage==step and g.mode=="play" and g.profile.valid(g.profile.active()) and h.position.y>-.5,"replay scene "+str(step)):return
		if step==5:
			if not require(not g.items.has("pen") and g.usable("pen") and g.find_target()=="pen","replay pickup before owning the pen"):return
			g.save_progress()
			g.command("checkpoint")
			if not require(g.stage==5,"retry uses the replay checkpoint"):return
		g.set_mode("pause")
		g.command("chapters")
	g.command("title")
	g.command("continue")
	prefs.read_file()
	if not require(g.stage==15 and g.profile.checkpoint==main_save and prefs.checkpoint==main_save and prefs.unlocked==15,"replay preserves main save in memory and on disk"):return
	await court_route()
	if failed:return
	print("D104 PASS ",steps," checks / walked ",snappedf(distance,.1)," m / ",g.items.keys())
	g.shutdown()

func photo(label: String):
	for i in (3 if test_name.ends_with("-frames") else 7):await RenderingServer.frame_post_draw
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
	g.read("pen")
	await frames(74)
	await photo("17-pickup")
	await frames(131)
	await photo("18-plea")
	await frames(215)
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
	g.read("clock_note","journal")
	await photo("21-clock-note")
	await view("21-door",7,Vector3(25.48,12.78,-6.58),Vector3(28.53,14.04,-11.73),false)
	g.world.examinees.show()
	await photo("21-occupied")
	g.world.examinees.hide()
	await view("22-phone",8,Vector3(57.985,2.21,-13.67),Vector3(56.94,2.17,-15.08))
	g.read("broken")
	await photo("23-glass")
	g.set_mode("play")
	g.stage=9
	g.items.broken=true
	g.world.set_progress(9,g.items)
	g.director.inspect_time=2.72
	g.director.inspect_heel(g,.64)
	h.visual(0.,0.,false)
	await photo("23-heel")
	g.director.inspect_heel(g,3.)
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
	g.profile.unlocked=6
	g.profile.checkpoint={"stage":6}
	g.command("chapters")
	await photo("37-chapters")
	print("GPU PASS ",g.render_info()," ",g.gpu_name," scale ",get_viewport().scaling_3d_scale)
	print("D104 FRAMES PASS ",steps)
	g.shutdown()

func refresh_ui():
	await get_tree().process_frame
	await get_tree().process_frame
	RenderingServer.force_draw(false)

func test_layout():
	# Headless draws still build real click targets and use the game's font metrics.
	g.simulation_active=false
	g.showing_menu=false
	g.can_continue=true
	g.profile.unlocked=15
	g.profile.court_unlocked=g.Profile.COURT_LAST
	g.stage=15
	g.items={"coat":true,"torch":true,"pen":true,"broken":true,"hammer":true}
	g.phone_seen=true
	g.memory.diagram_read=true
	g.memory.seen["heel"]=true
	g.memory.recover(15)
	h.reset_at(Vector3(50.39,12.76,-16.51),0.)
	var ui=g.interface
	var root:=get_tree().root
	for dim in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1440,900),Vector2i(1600,900),
			Vector2i(1920,1080),Vector2i(2560,1080),Vector2i(1024,768)]:
		root.size=dim
		for screen in ["title","pause","chapters","settings","help","sound","switch","journal","atlas","credits","confirm","death"]:
			g.set_mode(screen)
			await refresh_ui()
			var bounds:=Rect2(Vector2.ZERO,Vector2(dim)).grow(1.)
			for i in ui.targets.size():
				var box: Rect2=ui.targets[i][0]
				var area:=root.get_stretch_transform()*Rect2(ui.off+box.position*ui.ratio,box.size*ui.ratio)
				if not require(bounds.encloses(area),screen+" target off screen"):return
				for j in i:
					if not require(not box.intersects(ui.targets[j][0]),screen+" target overlap "+ui.targets[i][1]):return
		g.set_mode("settings")
		await refresh_ui()
		if not require(ui.targets.size()==10,"settings options"):return
		ui.option_click(ui.off+Vector2(1193,450)*ui.ratio)
		await refresh_ui()
		if not require(g.mode=="sound","sound menu by mouse"):return
		ui.option_click(ui.off+Vector2(1367,338)*ui.ratio)
		if not require(not g.settings.subtitles,"mouse subtitles"):return
		await press(KEY_RIGHT)
		if not require(g.settings.subtitles,"keyboard subtitles"):return
		for i in 3:
			g.change_option("quality",1)
			if not require(is_equal_approx(root.scaling_3d_scale,[.72,.86,1.][g.settings.detail]),"3D scale"):return
		g.set_mode("play")
		g.command("journal")
		await refresh_ui()
		if not require(ui.targets.size()==14,"seven notes, five items, map and back"):return
		for target in ui.targets:
			if target[1]=="clock_note":
				ui.click(ui.off+target[0].get_center()*ui.ratio)
				break
		if not require(g.note_key=="clock_note" and g.mode=="note","clock by mouse"):return
		for key in ["clock_note","broken","diagram","wakeup","register","papers","plea","pen","schedule"]:
			g.read(key,"journal")
			await refresh_ui()
			if not require(ui.targets.size()==1,"close "+key):return
		print("SCREEN ",dim," logical ",ui.size)
	print("D104 LAYOUT PASS ",steps)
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
	g.audio.ring_alarm()
	var first_ring=g.audio.alarm_source
	g.audio.ring_alarm()
	if not require(first_ring==g.audio.alarm_source and first_ring.stream.get_length()<.95,"single alarm pulse inside interval"):return
	g.audio.stop_alarm()
	if not require(not first_ring.playing and g.audio.alarm_source==null,"silence alarm immediately"):return
	if not require(g.audio.streams.lift_bell.get_length()/.94<1.69,"elevator chime ends before the outside call"):return
	g.read("wakeup")
	await frames(36)
	if not require(g.spoken_id=="missed" and g.audio.speaker.playing,"missed calls on the phone"):return
	await capture(tap,"missed")
	if failed:return
	g.back_out()
	g.stage=6
	g.read("plea")
	if g.spoken_id=="missed":
		if not require(g.dialogue.queue.size()==1 and g.dialogue.queue[0].id=="plea","queue behind missed"):return
	for i in 150:
		if g.spoken_id=="plea":break
		await frames(1)
	g.say("locked")
	g.say("run")
	if not require(g.spoken_id=="plea" and g.dialogue.queue.size()==1,"critical cannot be interrupted, reject false emergency"):return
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
	g.command("journal")
	g.command("plea")
	if not require(g.audio.speaker.stream_paused and g.audio.recall.playing and g.audio.recall.bus=="Dialogue","recall is isolated from the paused voice"):return
	g.back_out()
	g.back_out()
	if not require(not g.audio.recall.playing and g.audio.speaker.playing and not g.audio.speaker.stream_paused,"resume the paused line after replay"):return
	g.dialogue.cancel(g)
	g.stage=2
	g.director.react_to_sight(g)
	if not require(g.spoken_id=="gasp" and g.memory.seen.has("first_fright"),"first breath"):return
	await capture(tap,"gasp")
	g.dialogue.cancel(g)
	g.director.react_to_sight(g)
	if not require(g.spoken_id=="","one gasp only"):return
	g.stage=5
	g.say("far",h.camera.global_position+Vector3(3.,0.,0.))
	if not require(g.audio.student.bus=="HallVoice","far reply in room"):return
	await capture(tap,"far")
	g.dialogue.cancel(g)
	g.say("near",h.camera.global_position+Vector3(.15,0.,-1.4))
	if not require(is_instance_valid(g.audio.student) and g.audio.student.bus=="Dialogue","dry near reply, still spatial"):return
	await capture(tap,"near")
	if failed:return
	g.dialogue.cancel(g)
	g.audio.effort("sigh",-5.)
	g.audio.effort("breath",-3.)
	if not require(g.audio.lungs.bus=="Dialogue" and g.audio.lungs.stream==g.audio.streams.sigh,"one breath at a time on the voice bus"):return
	g.audio.pause_speech(true)
	if not require(g.audio.lungs.stream_paused,"pause fatigue with speech"):return
	g.audio.pause_speech(false)
	g.audio.speak("guard")
	if not require(g.audio.lungs.volume_db<=-18.,"breathing yields to words"):return
	if not require(g.audio.speaker.bus=="HallVoice","projected voice in the hall"):return
	g.audio.duck_db=0.
	g.audio.duck_ambience(.05)
	var lowered:float=g.audio.duck_db
	g.audio.end_speech()
	g.audio.duck_ambience(.05)
	if not require(lowered<g.audio.duck_db and g.audio.duck_db<0.,"slow recovery after speech"):return
	g.audio.speak("hold_door",h.camera.global_position+Vector3(2.,0.,0.))
	g.audio.lift_door(1.)
	var open_hz:float=g.audio.door_filter.cutoff_hz
	g.audio.lift_door(0.)
	if not require(g.audio.student.bus=="DoorVoice" and g.audio.door_filter.cutoff_hz<open_hz*.25,"closed lift muffles the outside voice"):return
	await capture(tap,"hold_door")
	if failed:return
	g.audio.end_speech()
	g.audio.speak("inside",h.camera.global_position+Vector3(.2,0.,.5))
	if not require(g.audio.student.bus=="Dialogue","inside the cabin bypasses the door"):return
	await capture(tap,"inside")
	if failed:return
	g.audio.reset_scene()
	if not require(not g.audio.speaker.playing and not g.audio.lungs.playing and not is_instance_valid(g.audio.student),"clear voice on reset"):return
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

func lift_route():
	await follow(-1,"lift")
	await act("lift",11,"lift")
	await frames(135)
	if not require(g.spoken_id=="hold_door" and g.narration_time>0.,"voice outside lift"):return
	await frames(83)
	if not require(g.fade==0. and g.cabin.visible and g.cabin.position.y>0. and g.cabin.position.y<12.75 and g.menu_eye.cull_mask==g.cabin.CAR and g.cabin.display.text=="02","visible moving cabin"):return
	await frames(264)
	if not require(g.stage==12 and g.loops==1 and h.is_on_floor() and h.position.y>12.6,"lift→4"):return
	if not require(not g.usable("stop") and g.target_key()=="repeat" and g.spoken_id!="lift","bench locked before contradiction"):return
	g.command("checkpoint")
	await frames(16)
	if not require(g.loops==1 and not g.usable("stop"),"first landing checkpoint"):return
	for trip in [2,3,4,5,6]:
		if trip==3:g.audio.silent=false
		await act("repeat",12,"lift")
		await frames(80)
		if not require(g.director.variant==trip-1 and g.enemy.visible==(trip==5),"lift apparition "+str(trip)):return
		await frames(54)
		if not require(g.world.fingers.visible==(trip==6),"lift hand "+str(trip)):return
		if not require(g.lift.phase==g.lift.Phase.SELECT and g.lift.requested==0,"wait for human input"):return
		if trip==2:
			await press(KEY_4)
			await frames(38)
			if not require(g.lift.requested==0 and g.lift_time==1.83,"cannot auto-select"):return
		await press(KEY_1)
		if not require(g.lift.requested==1,"button 1"):return
		if trip==2:await press(KEY_1)
		var observed:=[]
		var paused:=false
		var overload_checked:=false
		for i in 490:
			if g.mode!="lift":break
			var n:int=g.lift.displayed
			if observed.is_empty() or observed.back()!=n:observed.append(n)
			if g.lift_time>3.9 and g.lift_time<4.31 and trip==3 and not overload_checked:
				if not require(g.spoken_id=="inside" and g.narration_time>0.,"voice inside lift"):return
				if not require(g.cabin.warning.visible and g.fade==0. and g.cabin.display.text=="02","overload on cabin display"):return
				overload_checked=true
			if trip==3 and g.lift_time>4.02 and not paused:
				await press(KEY_ESCAPE)
				var freeze:float=g.lift_time
				var voice_left:float=g.narration_time
				var eye:Transform3D=g.menu_eye.transform
				await frames(33)
				print("Cabin paused ", g.lift_time==freeze," ",g.audio.motor.stream_paused," ",g.menu_eye.transform==eye," ",g.narration_time==voice_left)
				if not require(g.mode=="pause" and g.lift_time==freeze and g.audio.motor.stream_paused and g.menu_eye.transform==eye and g.narration_time==voice_left,"freeze audio/camera/timers"):return
				await press(KEY_ESCAPE)
				if not require(g.mode=="lift" and not g.audio.motor.stream_paused,"resume car"):return
				paused=true
			await frames(1)
		if not require(observed==[4,3,2,1,4] and g.lift.actual==4 and g.lift.returns==trip-1,"ordered indicators "+str(observed)):return
		if trip==3 and not require(overload_checked and paused,"sampled warning during return"):return
		if trip==3:
			g.audio.stop_all()
			var drain_start:=Time.get_ticks_msec()
			while Time.get_ticks_msec()-drain_start<240:await get_tree().process_frame
		await frames(20)
		if not require(g.loops==trip and g.mode=="play" and g.stage==12 and not g.world.fingers.visible and not g.enemy.visible and h.is_on_floor() and h.position.y>12.6 and g.usable("stop"),"safe lift exit "+str(trip)):return
		if trip==2:
			if not require(g.spoken_id=="lift","first return reaction"):return
			g.command("checkpoint")
			await frames(20)
			if not require(g.usable("stop") and g.lift.returns==1,"return remembered"):return
	if test_name=="tai-lift":
		print("D104 CABIN PASS ",steps)
		g.shutdown()
		return

# This route drives the same interaction keys, physics and saves as the player.
func court_wait(expected:String, limit:int=1000):
	for i in limit:
		if failed:return
		var r=g.ritual
		if r.phase==expected and r.controls<=0.:return
		await frames(1)
	require(false,"court expected "+expected+", saw "+str(g.ritual.phase))

func court_act(expected:String):
	await court_wait(expected)
	if failed:return
	var r=g.ritual
	for i in 840:
		look(r.goal())
		if not r.prompt().is_empty():
			await press(KEY_E)
			return
		await frames(1)
	require(false,"no prompt "+expected+" "+r.phase+" at "+str(r.goal())+" actor "+str(r.priest.position))

func court_route():
	if not require(g.ritual and g.ritual.script_lines.size()==17,"screenplay packaged"):return
	var page:=FileAccess.get_file_as_string(g.Ritual.SCRIPT_TEXT)
	var rewrite:Dictionary=g.Ritual.parse_text(page.replace("mình còn đi được hả?","mình đi được nè."))
	if not require(g.Ritual.compatible(g.ritual.script_lines,rewrite) and rewrite[2][-1][1].ends_with("được nè."),"editable subtitle copy"):return
	if not require(not g.Ritual.compatible(rewrite,g.Ritual.parse_text(page.replace("[12]","[92]"))),"invalid text falls back"):return
	var invalid=g.profile.checkpoint.duplicate(true)
	invalid.court=18
	if not require(not g.profile.valid(invalid),"reject impossible court mark"):return
	var r=g.ritual
	var opening:Vector3=r.priest.position
	await court_wait("torch")
	if failed:return
	if not require(h.position.y<.3 and not h.flashlight and r.stage_set.torch.visible,"lost torch"):return
	if not require(r.priest.footfalls>10 and r.priest.rig.get_bone_count()>=14 and r.priest.position.distance_to(opening)>9.,"continuous approach from A5"):return
	if not check_disk():return
	await court_act("torch")
	look(r.GLASS)
	await court_wait("inspect")
	if not require(r.glass_lit and not r.stepped and r.max_shift<.093,"walk around glass without teleport"):return
	look(r.goal())
	await frames(41)
	if not require(r.stage_set.shade_pair.is_visible_in_tree() and r.stage_set.shade_pair.get_child_count()==2 and r.section==4 and r.index==3,"torch reveals second shadow"):return
	await court_wait("escort")
	if failed:return
	await walk(46.,-41.8,true)
	await court_wait("papers")
	if failed:return
	for i in 590:
		if r.arrived:break
		await frames(1)
	await walk(46.,-42.2)
	await court_act("papers")
	if failed:return
	print("A5 PASS ",r.priest.footfalls," footsteps, max displacement ",r.max_shift)
	await walk(31.8,-47.85,true)
	await court_act("posts")
	if not require(r.mark==5,"first seal"):return
	await walk(31.02,-63.04,true)
	for i in 580:
		if r.marked_post==1:break
		await frames(1)
	look(r.stage_set.wrong.position)
	await frames(25)
	await press(KEY_E)
	if not require(r.wrong_count==1 and r.mark==5 and r.slip_time>0.,"false palm returns seal"):return
	await press(KEY_F)
	await frames(80)
	if not require(not r.wrong_mark and not r.stage_set.wrong.visible,"light test"):return
	await court_act("posts")
	if not require(r.mark==6 and r.max_shift<.093,"real palm and second seal"):return
	if not check_disk():return
	if test_name=="tai-court":
		g.command("title")
		g.command("continue")
		await frames(30)
		r=g.ritual
		if not require(r.mark==6 and r.stage_set.darkened and r.stage_set.papers[1].visible and r.active_seals_left()==2,"restore two seals"):return
	else:
		if not require(r.stage_set.papers[1].visible and r.active_seals_left()==2,"two seals during continuous play"):return
	await walk(58.07,-64.13,true)
	await court_wait("rescue")
	await frames(44)
	if not require(r.priest.down>.78 and r.stage_set.bells.visible,"fall and bell"):return
	await court_act("rescue")
	await walk(57.1,-64.14)
	await press(KEY_E)
	if not require(r.slide>0. and r.phase=="rescue","release partway"):return
	await court_act("rescue")
	await walk(54.53,-64.14)
	await court_wait("posts")
	if not require(r.slide==1. and r.marked_post==2,"pull across dry line"):return
	await walk(60.16,-64.14,true)
	await court_act("posts")
	if not require(r.priest.limp and r.mark==7,"third seal after rescue"):return
	await walk(60.08,-47.87,true)
	await court_act("posts")
	await court_act("ankle")
	if failed:return
	await frames(40)
	if not require(r.phase=="dropped" and r.stage_set.reflection.visible and r.early and r.stage_set.stain.visible,"hand before heel"):return
	await court_act("dropped")
	await court_act("posts")
	if failed:return
	if not require(r.mark==8 and r.phase=="bell","fourth seal by hand"):return
	await walk(59.,-62.14,true)
	await court_act("bell")
	await walk(46.,-55.65,true)
	await court_act("seat")
	if failed:return
	print("SEALS PASS ",r.priest.footfalls," footsteps, max displacement ",r.max_shift)
	await court_wait("mind")
	if failed:return
	if not require(r.stage_set.pupils.visible and r.stage_set.faces.size()==39 and g.audio.hush>.5,"39 apparitions on fifth second"):return
	g.back_out()
	var left:float=r.remaining
	await frames(45)
	if not require(g.mode=="pause" and r.remaining==left,"captions paused"):return
	g.back_out()
	look(r.RIGHT)
	await frames(67)
	if not require(r.touched and r.reading_right and not r.reading_left,"right clue first"):return
	look(r.LEFT)
	await court_wait("choice",1700)
	if failed:return
	if not check_disk():return
	await frames(230)
	if not require(r.phase=="choice" and r.max_shift<.093,"decision has no timer, no jumps"):return
	var decision:Dictionary=g.profile.checkpoint.duplicate(true)
	await press(KEY_2)
	if not require(r.phase=="keep","keep seal"):return
	await court_wait("dawn")
	await walk(46.,-51.9)
	await court_wait("carbon")
	if failed:return
	if not require(r.carbon.state=="desk" and r.kept and g.mode=="play","keep seal leads to the desk"):return
	g.profile.record(decision)
	g.command("title")
	if not require(g.audio.hush==0. and not g.ritual,"menu releases stage"):return
	g.command("continue")
	await frames(26)
	r=g.ritual
	if not require(r.phase=="choice" and r.stage_set.pupils.visible,"restore choice"):return
	await press(KEY_1)
	if not require(r.phase=="tear","tear seal"):return
	await court_wait("bench")
	if not require(r.stage_set.girl.visible and not r.priest.visible and r.priest.distance>2.,"limping exit before bench"):return
	if not check_disk():return
	await court_act("bench")
	if failed:return
	look(h.position+Vector3.BACK*4.)
	await frames(32)
	look(r.BENCH+Vector3.UP)
	await court_wait("empty")
	await press(KEY_F)
	await court_wait("heels")
	if failed:return
	await frames(224)
	if not require(r.hoof==3 and r.caption==g.Case.LINES.teacher,"three heels and final line"):return
	await court_wait("carbon")
	if not require(g.mode=="play" and g.ritual.carbon.state=="desk" and g.profile.checkpoint.court==12,"teacher leads directly to desk"):return
	if test_name=="tai":
		await field_route()
		if not failed:print("COURT PASS ",steps," checks")
		return
	g.command("title")
	g.command("continue")
	await frames(5)
	if not require(g.ritual.phase=="carbon" and not g.ritual.stage_set.torch.visible,"resume at carbon desk"):return
	if test_name=="tai-court":
		await court_variants()
		if failed:return
	g.command("title")
	print("COURT PASS ",steps," checks")

func restore_court(mark:int):
	g.profile.checkpoint.court=mark
	g.profile.checkpoint.at=[5000,9,-2200,0,0]
	g.command("checkpoint")
	await frames(24)

func court_variants():
	# Halfway checkpoints, missed warnings, and no-input recovery.
	await restore_court(1)
	var r=g.ritual
	await frames(574)
	if not require(r.phase=="torch" and r.stepped and not r.glass_lit and r.glass_wait>=1.48,"independent runner steps on unlit glass"):return
	await court_act("torch")
	await court_wait("inspect")
	if failed:return
	await restore_court(7)
	r=g.ritual
	await walk(60.08,-47.87,true)
	await court_act("posts")
	if failed:return
	look(r.DROP)
	await court_wait("dropped")
	if not require(not r.early and r.snapped,"late hand pull"):return
	await court_act("dropped")
	await walk(60.18,-47.87)
	await court_act("posts")
	if not require(r.phase=="bell","recover from late pull"):return
	await restore_court(9)
	r=g.ritual
	await court_wait("mind")
	if failed:return
	look(r.LEFT)
	await frames(414)
	if not require(r.reading_left and r.touched and not r.reading_right and r.phase=="mind","automatic page, no automatic decision"):return
	look(r.RIGHT)
	await court_wait("reply")
	if failed:return
	await restore_court(11)
	r=g.ritual
	await court_act("bench")
	await walk(52.,-42.58)
	look(h.position+Vector3(1.,1.57,.0))
	await court_wait("empty")
	await court_wait("heels")
	if not require(not r.light_raised and not r.stage_set.girl.visible,"rain extinguishes lamp if idle"):return
	await court_wait("carbon")
	if not require(r.hoof==3 and r.carbon.state=="desk","idle continuation"):return
	print("COURT VARIANTS PASS")

func court_frames():
	g.simulation_active=false
	g.profile.unlocked=15
	g.profile.record(g.profile.scene_start(15))
	g.command("continue")
	for n in 139:g.ritual.tick(1./60.)
	await photo("court-window")
	for mark in [2,4,5,6,7,9,10,11]:
		g.profile.checkpoint.court=mark
		g.profile.checkpoint.at=[5000,9,-2200,0,0]
		g.command("checkpoint")
		var r=g.ritual
		match mark:
			2:
				for i in 601:
					r.tick(1./60.)
					if i in [233,302,374,483]:
						look(r.priest.position+Vector3.UP)
						await photo("approach-"+str(i))
				look(r.priest.position+Vector3.UP)
			4,5,7:
				r.place(r.station(mark-4)+Vector3(1.68 if mark<6 else -1.4,0.,1.52),0.,0.)
				look(r.goal())
				for i in 146:
					r.tick(1./60.)
					if i==48:await photo("seal-"+str(mark))
				if mark==7:
					r.place(r.station(3),0.,0.)
					look(r.goal())
					r.use()
					look(r.DROP)
					for i in 57:r.tick(1./60.)
			6:
				r.place(r.TRAP+Vector3(-2.53,0,1.21),0.,0.)
				look(r.TRAP+Vector3.UP*.57)
				for i in 132:r.tick(1./60.)
			9:
				for i in 662:r.tick(1./60.)
				look(r.LEFT)
				for i in 22:r.tick(1./60.)
				await photo("left")
				look(r.RIGHT)
				for i in 57:r.tick(1./60.)
			10:
				for i in 27:r.tick(1./60.)
			11:
				for i in 122:r.tick(1./60.)
				await photo("bench")
				look(r.goal())
				r.use()
				look(r.BENCH+Vector3.UP*.87)
				for i in 61:r.tick(1./60.)
		g.fade=0.
		await photo("court-"+str(mark))
	print("COURT FRAMES PASS")
	g.shutdown()

func carbon_act(wanted:String):
	if failed:return
	var r=g.ritual
	var c=r.carbon
	if not require(c and c.state==wanted,"carbon state "+wanted+" at "+str(h.position)):return
	look(c.goal())
	halt()
	for i in 650:
		if r.controls<=0. and (not c.prompt().is_empty() or wanted in ["rub"]):break
		await frames(1)
	if wanted not in ["rub"] and not require(not c.prompt().is_empty(),"carbon prompt "+wanted):return
	await press(KEY_E)

func carbon_route():
	await court_act("bench")
	if failed:return
	look(h.position+Vector3.BACK*4.)
	await frames(32)
	look(g.ritual.BENCH+Vector3.UP)
	await court_wait("empty")
	await press(KEY_F)
	await court_wait("carbon")
	if failed:return
	await field_route()

func field_route():
	var c=g.ritual.carbon
	if not require(g.mode=="play" and g.profile.checkpoint.court==12 and g.ritual.script_lines.size()==31,"seamless third screenplay"):return
	await walk(49.5,-43.5)
	await carbon_act("desk")
	await frames(11)
	await carbon_act("desk")
	await frames(39)
	await carbon_act("desk")
	if not require(c.state=="reply" and c.intervals[1]>c.intervals[0]+350,"free knock pattern"):return
	var rhythm:Array=c.intervals.duplicate()
	for i in 1020:
		if c.state=="cross":break
		await frames(1)
	if not require(c.state=="cross" and c.heard_echo==3 and g.profile.checkpoint.knocks==rhythm,"echo and save"):return
	if not check_disk():return
	print("CARBON taps ",rhythm," saved")
	await walk(48.28,-43.52)
	await walk(48.12,-45.62)
	await press(KEY_F)
	for i in 370:
		if g.mode!="play":break
		await step_toward(c.PAGE,true)
	halt()
	if not require(g.mode=="catch","running past the proctor is fatal"):return
	await frames(130)
	if not require(g.mode=="death" and g.profile.checkpoint.court==13,"retry just before rows"):return
	g.command("checkpoint")
	await frames(24)
	c=g.ritual.carbon
	if not require(c.state=="cross" and c.intervals==rhythm and g.items.has("pen"),"persistent rhythm and inventory"):return
	for i in 2050:
		if g.mode!="play" or c.state!="cross":break
		if c.watcher>0.:
			halt()
			await frames(1)
		else:await step_toward(c.PAGE)
	halt()
	if not require(g.mode=="play" and c.state=="sheet" and c.glances>0,"cross safely"):return
	await walk(42.,-63.91)
	await carbon_act("sheet")
	if not require(c.state=="rub","lift sheet"):return
	await frames(39)
	g.ritual.aim_look(Vector2(430,0))
	await frames(30)
	if not require(c.row==1,"mouse reveals first line"):return
	for i in 2:await carbon_act("rub")
	if not require(c.row==3 and not c.on_back,"keyboard reveals two lines"):return
	await frames(580)
	await carbon_act("rub")
	if not require(c.on_back,"turn over the carbon copy"):return
	await carbon_act("rub")
	if not require(c.state=="wire" and g.profile.checkpoint.court==15,"decoded slip launches field walk"):return
	await press(KEY_TAB)
	if not require(g.mode=="journal","open notebook"):return
	g.command("copy_note")
	if not require(g.note_key=="copy_note" and g.mode=="note","retained copy"):return
	await press(KEY_ESCAPE)
	await frames(22)
	await press(KEY_ESCAPE)
	if not require(g.mode=="play","back outdoors"):return
	var a=c.relay
	var station:int=a.correct
	await walk(59.44,-79.18,true,.4)
	await walk(69.,-85.,true,.4)
	await walk(96.,-88.1,true,.4)
	if not require(c.state=="lever" and g.profile.checkpoint.court==16,"walk to F1 along campus path"):return
	await walk(94.53,-86.52)
	await carbon_act("lever")
	await walk(97.53,-88.76)
	for i in 3:await carbon_act("pump")
	if not require(a.rolls==3 and c.state=="panel","release Nhân with pump"):return
	if not require(g.ritual.speaker=="Nhân" and a.field.crew.visible,"sound tech introduced after rescue"):return
	print("F1 PASS ",h.position," ",distance)
	await walk(103.2,-88.93,true)
	await carbon_act("panel")
	if not require(a.freed>4. and a.field.crew.position.x>100. and c.state=="patch","crew walked to mixer"):return
	await press(KEY_F)
	await frames(15)
	await press(KEY_1)
	if not require(a.errors==1 and a.progress==0,"wrong socket recoverable"):return
	for k in [KEY_3,KEY_1,KEY_2]:
		await frames(14)
		await press(k)
	if not require(c.state=="take","follow carbon wiring"):return
	await carbon_act("take")
	if not require(g.profile.checkpoint.court==18 and a.inventory().has("radio"),"radio in inventory"):return
	if not check_disk():return
	if test_name=="tai-carbon":
		await frames(17)
		await press(KEY_R)
		await frames(560)
		if not require(g.mode in ["death","catch"],"proctor catches idle player after bait"):return
		if g.mode=="catch":await frames(140)
		g.command("checkpoint")
		await frames(31)
		c=g.ritual.carbon
		a=c.relay
		if not require(a.correct==station and c.state=="test" and c.intervals==rhythm,"restore broadcast and rhythm"):return
	await press(KEY_R)
	if not require(c.state=="run" and a.lure>0. and a.chase,"play recorded knocks"):return
	var decoys:=0
	if test_name=="tai-carbon":
		if not require(a.field.pole_lights[4].light_energy==0. and a.field.wrist.visible,"dead horn and radio hand"):return
	for p in [Vector3(118.,.03,-87.12),Vector3(144.27,.03,-86.54),Vector3(144.3,.03,-38.32),Vector3(143.,.03,17.49)]:
		for i in 1400:
			if g.mode!="play" or a.r.flat(h.position-p)<.44:break
			if a.cooldown<=0.:
				await press(KEY_R)
				decoys+=1
			await step_toward(p,true)
		if not require(g.mode=="play" and a.r.flat(h.position-p)<.51,"run to "+str(p)+" pursued from "+str(g.enemy.position)):return
	halt()
	await frames(16)
	await carbon_act("run")
	await frames(82)
	if not require(c.state=="key" and decoys>0 and not g.enemy.visible,"cut power after real chase"):return
	await carbon_act("key")
	if not require(c.state=="bikes" and a.inventory().has("keys"),"collected keys"):return
	print("PITCH PASS ",h.position," ",distance)
	await walk(148.,17.35,true,.4)
	await walk(155.,12.22,true,.42)
	await walk(160.,11.81,true)
	await press(KEY_R)
	await frames(95)
	if not require(not a.visual_knocks and a.counts.count(3)==3 and not a.inspected,"all three stop together before the hidden knock"):return
	await press(KEY_V)
	if not require(a.visual_knocks,"visual counter opt-in"):return
	await frames(330)
	if not require(a.inspected and a.counts[station]==4 and a.counts.count(3)==2,"only one fourth knock"):return
	var wrong:int=(station+1)%3
	await walk(a.BIKES[wrong].x,11.74,true,.36)
	await carbon_act("bikes")
	if not require(a.siren>0. and c.state=="bikes","wrong trunk raises alarm"):return
	await walk(a.BIKES[station].x,11.93,true,.28)
	await carbon_act("bikes")
	await carbon_act("open_box")
	if not require(c.state=="ticket" and a.inventory().has("ticket") and g.profile.checkpoint.court==21,"stamped half"):return
	print("BIKES PASS ",h.position," ",distance)
	await walk(165.82,11.78,true,.35)
	await walk(165.82,-23.5,true,.42)
	await walk(193.52,-26.15,true,.47)
	await walk(225.95,-25.85,true,.36)
	await carbon_act("ticket")
	await frames(17)
	await press(KEY_E)
	if not require(c.state=="join" and a.gate_bad==1,"reject bad registration"):return
	for k in [KEY_LEFT,KEY_LEFT,KEY_LEFT,KEY_DOWN,KEY_DOWN]:await press(k)
	await press(KEY_E)
	if not require(c.state=="gate" and g.mode=="play" and a.field.double.visible,"live gate, no credits"):return
	if not check_disk():return
	await walk(228.,-27.82)
	await walk(230.27,-27.87)
	await frames(122)
	for i in 3:await carbon_act("gate")
	await frames(430)
	if not require(a.rattles==1 and g.mode=="play" and a.point>0.,"gate knock and fourth answer"):return
	await frames(92)
	if not require(a.reaction=="stay" and a.field.double.visible and not a.field.rail_hand.visible,"waiting lets the mirror lead"):return
	var saved:Dictionary=g.profile.checkpoint.duplicate(true)
	g.command("checkpoint")
	await frames(83)
	c=g.ritual.carbon
	a=c.relay
	if not require(c.state=="gate" and c.movable() and c.intervals==rhythm and g.profile.checkpoint.court==22,"resume open scene"):return
	await press(KEY_R)
	await frames(208)
	look(h.camera.global_position+Vector3.LEFT*3.)
	await frames(76)
	if not require(a.reaction=="turn" and not a.field.double.visible and a.field.rail_hand.visible,"turn leaves the hand inside"):return
	if not require(a.rattles==1 and g.mode=="play" and c.state=="gate","radio remains usable"):return
	g.command("checkpoint")
	await frames(61)
	a=g.ritual.carbon.relay
	if not require(a.reaction.is_empty() and a.field.double.visible and not a.field.rail_hand.visible,"gate resets without losing the seal"):return
	await press(KEY_R)
	await frames(150)
	await walk(222.41,-26.04,true,.3)
	if not require(a.reaction=="flee" and g.mode=="play" and g.profile.checkpoint==saved,"run away without closing story"):return
	g.command("chapters")
	if not require(g.profile.court_count()==12 and g.profile.scene_index(saved)==27,"all chapter shortcuts"):return
	g.replay_from(21)
	await frames(24)
	if not require(g.ritual.carbon.state=="desk" and g.profile.checkpoint==saved,"replay separate from main"):return
	var broken:Dictionary=saved.duplicate(true)
	broken.knocks=[-1,9999]
	if not require(not g.profile.valid(broken),"invalid rhythm rejected"):return
	g.command("title")
	if test_name=="tai-carbon":
		var other:Dictionary=saved.duplicate(true)
		other.kept=true
		g.profile.record(other)
		g.command("continue")
		await frames(25)
		if not require(g.ritual.kept and not g.ritual.carbon.relay.field.caught_hand and g.ritual.carbon.state=="gate","kept seal survives reload at F"):return
		g.command("title")
		for old in [15,16,17]:
			var legacy:Dictionary=saved.duplicate(true)
			legacy.court=old
			legacy.at=[4200,6,-6880,0,0]
			legacy.erase("kept")
			g.profile.record(legacy)
			g.command("continue")
			await frames(19)
			if not require(g.ritual.mark==15 and g.ritual.carbon.state=="wire" and h.position.z> -66.,"old room save redirected"):return
			g.command("title")
	print("CARBON PASS ",steps," checks, walked ",snappedf(distance,.1),"m in ",Engine.get_physics_frames()," frames")

func carbon_frames():
	g.simulation_active=false
	for mark in range(15,23):
		var data:Dictionary=g.profile.scene_start(15)
		var kit=preload("res://Scripts/relay.gd")
		var p:Vector3=kit.SAVE_POINTS.get(mark,Vector3(171.,.04,11.84))
		data.court=mark
		data.knocks=[300,767]
		data.at=[roundi(p.x*100),4,roundi(p.z*100),0,0]
		if not require(g.profile.valid(data),"preview coordinates"):return
		g.profile.record(data)
		g.command("checkpoint")
		var r=g.ritual
		var a=r.carbon.relay
		for n in 57:r.tick(1./60.)
		g.fade=0.
		match mark:
			15:
				look(kit.Kit.LEAD[1]+Vector3.UP*1.6)
				await photo("15-cable")
			16:
				r.place(Vector3(97.,.05,-87.69),0.,0.)
				look(kit.AID+Vector3(-.38,.78,-.21))
				await photo("16-crew")
			17:
				look(a.BOARD)
				await photo("17-mixer")
				r.use()
				for n in 22:r.tick(1./60.)
				a.key(KEY_F)
				await photo("17-panel")
			18:
				a.key(KEY_R)
				look(a.PA[0]+Vector3.UP*1.43)
				for n in 34:r.tick(1./60.)
				await photo("18-hunt")
			19:
				look(a.KEY)
				await photo("19-switch")
			20:
				r.place(a.BIKES[1]+Vector3(0,0,-3.),0.,0.)
				look(a.box_pos(1))
				a.key(KEY_R)
				for n in 29:r.tick(1./60.)
				await photo("20-bike")
			21:
				r.place(a.GATE+Vector3.LEFT*1.45,0.,0.)
				look(a.GATE_SLIP)
				await photo("21-ticket")
				r.use()
				await photo("21-join")
			22:
				r.place(Vector3(229.,.04,-27.97),0.,0.)
				look(a.BARS)
				for n in 164:r.tick(1./60.)
				await photo("22-gate")
	print("CARBON FRAMES PASS")
