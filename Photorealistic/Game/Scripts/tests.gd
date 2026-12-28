extends Node

# Opt-in local test harness (-- --qa=...). Always uses a separate save slot.
var g
var out := ""
var failed := 0
var passed := 0
var failures := []
var checks := []
var render := true
var case_name := ""
var metrics := {}

func run(main, which: String, folder: String) -> void:
	g=main
	out=folder
	case_name=which
	render = DisplayServer.get_name()!="headless"
	g.auto_walk = true
	g.simulation_active = false
	if out!="":DirAccess.make_dir_recursive_absolute(out)
	await get_tree().process_frame
	match which:
		"review":await review()
		"sample":await sample()
		"graphics":await graphics()
		"cinema":await cinema()
		"bench","perf":await benchmark()
		"soundcheck":await soundcheck()
		"storage":storage()
		"navigation":await navigation()
		"grounds":await grounds()
		"controls":await controls()
		"route":await route()
		"systems":await systems()
		"resume":
			g.profile.read_file()
			check(g.profile.saved,"persisted checkpoint reloaded")
			if g.profile.saved:
				g.command("continue")
				if not await wait_for("play",3000):return
				check(g.follow=="returned" and g.tapes.size()==3,"tape state across processes")
				check(g.docs.size()==3 and g.profile.endings.has("returned"),"evidence and choice across processes")
				check(g.player.position.distance_to(g.LIBRARY_DOOR)<25. and g.guide.story_target=="library","last part of walk restored")
				key(KEY_H)
				check(g.hint_time>0. and "02:18" in g.goal_tip(),"hint matches journal at library")
		_:
			check(false,"unknown test "+which)
	finish()

func finish() -> void:
	var summary := {"case":case_name,"passes":passed,"failures":failed,"checks":checks,"errors":failures}
	if not metrics.is_empty():summary["metrics"]=metrics
	if not out.is_empty():
		var f := FileAccess.open(out.path_join(case_name+".json"),FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(summary,"  "))
			f.close()
	print("QA: FINISH ",case_name," PASSES ",passed," FAILURES ",failed)
	g.shutdown(0 if failed==0 else 2)

func check(result: bool,label: String) -> bool:
	if result:passed+=1
	else:
		failed+=1
		failures.append(label)
	checks.append([label,result])
	print("QA: ", "PASS " if result else "FAIL ",label)
	return result

func frame(n: int=1) -> void:
	for i in range(n):
		await get_tree().process_frame

func shot(label: String,n: int=9) -> void:
	if not render:return
	for i in range(n):
		await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var status := image.save_png(out.path_join(label+".png"))
	print("QA: capture ",label," ",status," ",image.get_size())
	if status!=OK:check(false,"capture "+label)

func key(scancode: int) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = scancode
	e.keycode = scancode
	e.pressed = true
	g.input_delay=0
	g._input(e)

func look(at: Vector3) -> void:
	var v: Vector3 = at-g.player.camera.global_position
	g.player.rotation.y = atan2(-v.x,-v.z)
	g.player.pitch = clampf(atan2(v.y,Vector2(v.x,v.z).length()),-1.37,1.37)
	g.player.view.rotation.x = g.player.pitch

func place(p: Vector3,at: Vector3) -> void:
	g.player.reset_at(p,0.)
	g.player.camera.current=true
	look(at)
	g.player.visual(.02,0,true)
	g.world.tick(.025,g.player.camera.global_position)
	g.fade = 0.
	g.blink = 0.
	g.narration_time=0.
	g.save_clock=0.
	g.nearest = g.find_target()

func review() -> void:
	g.fade=0.
	await shot("01_Menu",40)
	g.command("help")
	await shot("02_Controls")
	g.back_out()
	g.command("settings")
	await shot("03_Settings")
	g.back_out()
	g.new_game()
	await frame(3)
	place(Vector3(-30.64,.073,139.57),Vector3(-28.21,3.22,126.8))
	await shot("04_Entrance",35)
	place(Vector3(-22.42,.009,122.287),g.world.interact.guard.p)
	await shot("05_Guard")
	key(KEY_E)
	check(g.stage==1 and g.mode=="note","guard interaction")
	await shot("06_Note")
	key(KEY_E)
	key(KEY_TAB)
	await shot("07_JournalOut")
	key(KEY_TAB)
	g.stage = 2
	g.save_progress()
	g.start_from_save()
	await frame(2)
	place(Vector3(.142,.019,19.471),Vector3(.042,1.534,6.2))
	await shot("08_Hall",25)
	key(KEY_ESCAPE)
	await shot("09_Paused")
	key(KEY_ESCAPE)
	key(KEY_TAB)
	await shot("10_Journal")
	key(KEY_TAB)
	place(Vector3(-7.13,.012,13.47),g.world.interact.register.p)
	await shot("11_Register")
	key(KEY_E)
	check(g.stage==3 and g.mode=="note","register interaction")
	key(KEY_E)
	place(Vector3(7.07,.019,2.44),g.world.interact.panel.p)
	key(KEY_E)
	check(g.mode=="switch","breaker interaction")
	await shot("12_Panel")
	for k in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_ENTER]:key(k)
	check(g.stage==4,"breaker resolved")
	key(KEY_E)
	g.world.blackout=0.
	g.enemy.spawn(Vector3(.161,.017,10.24),false)
	place(Vector3(.14,.01,14.59),Vector3(0,1.753,10.24))
	await shot("13_Caller",22)
	place(Vector3(-.515,.017,15.141),g.world.interact["hide_15.1"].p)
	key(KEY_E)
	check(g.player.hidden,"locker")
	g.blink=0.
	await shot("14_Hide")
	if g.player.hidden:key(KEY_E)
	var i=0
	for keyname in g.Story.ORDER:
		var obj: Vector3 = g.world.interact[keyname].p
		place(Vector3(obj.x,.015,obj.z+1.263),obj)
		key(KEY_E)
		check(g.mode=="note" and g.tapes.has(keyname),"read "+keyname)
		if i==0:await shot("15_Tape")
		key(KEY_E)
		i+=1
	place(Vector3(-.478,.012,-11.626),g.world.interact.keypad.p)
	key(KEY_E)
	check(g.mode=="keypad","keypad interaction")
	await shot("16_Keypad")
	for c in g.code:key(KEY_0+int(c))
	key(KEY_ENTER)
	check(g.stage==6 and g.world.door_open,"unlock room")
	g.world.tick(1.,g.player.position)
	await frame(2)
	place(Vector3(-7.2,.022,-15.18),g.world.interact.deck.p)
	key(KEY_E)
	check(g.mode=="choice","deck interaction")
	await shot("17_Decision")
	g.command("answer")
	g.fade=.57
	await shot("18_Gate")

var pathfinder
var move_count := 0
var caught_count := 0
var chase_ticks := 0
var stun_count := 0
var focus_world
var key_states := []

func wait_for(target: String, limit: int=750) -> bool:
	for i in range(limit):
		if g.mode==target:return true
		await get_tree().process_frame
	return check(false,"timed out waiting for "+target+" from "+str(g.mode))

func prep_path() -> void:
	pathfinder=preload("res://Scripts/routes.gd").new()
	pathfinder.prepare(g.world,.326)
	focus_world = g.world

func walk(dest: Vector2,fast: bool=false) -> bool:
	if not is_instance_valid(focus_world) or focus_world!=g.world:prep_path()
	pathfinder.door(g.stage>=6)
	var a=Vector3(dest.x,.01,dest.y)
	var plan: PackedVector2Array=pathfinder.path(g.player.position,a)
	if plan.size()<1:
		return check(false,"no route to "+str(dest)+" from "+str(g.player.position))
	var i:=1
	var idle:=0
	var t:=0
	var prev: Vector3=g.player.position
	g.simulation_active = true
	g.qa_vector=Vector2.ZERO
	while t<11000:
		t+=1
		move_count+=1
		var p: Vector3 = g.player.position
		if g.mode!="play":
			g.simulation_active = false
			if g.mode=="transition":return false
			caught_count+=1
			return check(false,"route interrupted "+g.mode+" stage "+str(g.stage)+" player "+str(p)+" enemy "+str(g.enemy.position)+" at "+str(dest))
		var here := Vector2(p.x,p.z)
		var diff := here.distance_to(dest)
		if diff<.202:break
		while i<plan.size() and here.distance_to(plan[i])<(.301 if g.world.outdoor else .185):
			i+=1
		var q: Vector2 = plan[i] if i<plan.size() else dest
		# Follow the grid using ordinary walk/run input and CharacterBody3D physics.
		var heading := (q-here).normalized()
		var yaw := atan2(-heading.x,-heading.y)
		var fleeing: bool = g.enemy.hunting and g.enemy.hurt<=0. and g.enemy.distance<7.
		if fleeing:
			chase_ticks+=1
		if fleeing and g.player.charge>=.999 and g.enemy.distance<5.4 and g.world.clear_between(g.player.camera.global_position,g.enemy.position+Vector3.UP*1.55):
			look(g.enemy.position+Vector3.UP*1.55)
			key(KEY_R)
			if g.enemy.hurt>0:stun_count+=1
		g.player.rotation.y=yaw
		g.player.pitch=0
		g.qa_vector = Vector2(0,-1)
		g.qa_fast=(fast or fleeing) and diff>.824
		if t%36==0:
			if prev.distance_to(p)<.138:
				idle+=1
				if idle>=3:
					g.simulation_active=false
					return check(false,"blocked stage "+str(g.stage)+" at "+str(p)+" grid point "+str(q)+" final "+str(dest))
				plan=pathfinder.path(p,a)
				i=1
			else:idle=0
			prev=p
		await get_tree().physics_frame
	g.qa_fast=false
	g.qa_vector=Vector2.ZERO
	for k in range(5):await get_tree().physics_frame
	g.simulation_active=false
	if t>=11000:return check(false,"walk timeout "+str(dest))
	return true

func approach(keyname: String,p: Vector2,fast=false) -> bool:
	if not await walk(p,fast):return false
	var pos: Vector3=g.world.interact[keyname].p
	look(pos)
	var actual: String=g.find_target()
	print("QA: at ",keyname," position ",g.player.position," target ",actual," hunter ",g.enemy.position," state ",g.enemy.state)
	if not check(keyname==actual,"walk to and aim at "+keyname):return false
	key(KEY_E)
	return true

func route() -> void:
	g.new_game()
	await frame(3)
	check(g.mode=="play" and g.stage==0,"new game at campus")
	if not await walk(Vector2(-30.63,123.23)):return
	if not await approach("guard",Vector2(-22.311,122.101)):return
	check(g.stage==1 and g.mode=="note","card registered")
	key(KEY_E)
	if not await walk(Vector2(-.211,95.33),true):return
	if not await walk(Vector2(0,30.411),true):return
	if not await approach("entrance",Vector2(-.14,22.81)):return
	if not check(g.player.position.y>1.41 and g.mode=="transition","climbed A1 entrance stairs"):return
	if not await wait_for("play"):return
	check(g.stage==2,"entered hallway")
	if not await approach("register",Vector2(-7.123,13.142)):return
	check(g.stage==3,"register read")
	key(KEY_E)
	if not await approach("panel",Vector2(7.138,2.48)):return
	if not check(g.mode=="switch","opened switch puzzle"):return
	key(KEY_ENTER)
	check(g.mode=="switch" and g.stage==3,"incorrect switch order rejected")
	for k in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_ENTER,KEY_E]:key(k)
	if not check(g.stage==4 and g.enemy.awake,"power restored, pursuer active"):return
	for info in [["tape103",-7.008,3.061],["tape102",7.24,13.17],["evidence102",6.318,17.694],["evidence105",-7.265,-7.314],["tape106",7.134,-6.963],["evidence108",7.126,-17.32]]:
		if not await approach(info[0],Vector2(info[1],info[2]),true):return
		if not check(g.mode=="note" and g.note_key==info[0],"acquired "+info[0]):return
		key(KEY_E)
		if info[0] in ["evidence102","evidence105"]:
			if info[0]=="evidence102":
				if not await approach("hide_5",Vector2(.494,5.157),true):return
			else:
				if not await approach("hide_-5",Vector2(-.494,-4.961),true):return
			if not check(g.player.hidden,"break line of sight inside a locker"):return
			g.simulation_active=true
			# After 105, wait until the pursuer actually passes the far end of
			# the hall. Distance alone can also mean it is approaching from 107.
			for j in range(2600):
				await get_tree().physics_frame
				if j<=632 or g.enemy.distance<=7.4 or g.player.charge<.999:continue
				if info[0]=="evidence105" and g.enemy.position.z<12.:continue
				break
			print("QA: hiding ends, hunter ",g.enemy.position," state ",g.enemy.state," charge ",g.player.charge)
			key(KEY_E)
			g.simulation_active=false
	check(g.tapes.size()==3 and g.docs.size()==3,"inventory complete")
	check(pathfinder.path(g.player.position,Vector3(-7.1,0,-15.38)).is_empty(),"locked door blocks navigation")
	if not await approach("keypad",Vector2(-.56,-11.537),true):return
	if not check(g.mode=="keypad","keypad available"):return
	for j in range(3):key(KEY_0)
	key(KEY_ENTER)
	check(not g.world.door_open and g.stage==5 and g.pin=="","bad code rejected")
	for c in g.code:key(KEY_0+int(c))
	key(KEY_ENTER)
	check(g.stage==6 and g.world.door_open,"correct generated code opens door")
	if not await approach("deck",Vector2(-7.04,-15.573),true):return
	if not check(g.mode=="choice","choose broadcast response"):return
	g.command("restore")
	check(g.stage==7 and g.restored and g.enemy.force_chase,"chase after restoring name")
	if not await approach("lift",Vector2(0,20.34),true):return
	if not await wait_for("play"):return
	check(g.stage==8,"return to campus")
	if not await walk(Vector2(.041,96.981),true):return
	if not await walk(Vector2(-30.71,121.761),true):return
	if not await walk(Vector2(-30.71,130.362),true):return
	check(g.mode=="play" and g.follow=="returned" and g.player.position.z>128.,"gate keeps control and position with all evidence")
	check(g.guide.story_target=="library" and g.player.camera.current and not g.enemy.awake,"library route active without end menu")
	if not await walk(Vector2(1.8,-158.6),true):return
	look(g.LIBRARY_DOOR)
	check(g.find_target()=="library" and g.profile.checkpoint.get("leg")==3,"walk from gate to usable library door")
	print("QA: route simulation ",move_count," movement ticks, ",chase_ticks," close pursuit ticks, ",stun_count," flashes hit, ",caught_count," captures")

func systems() -> void:
	g.new_game()
	g.stage=4
	g.save_progress()
	g.start_from_save()
	await frame(2)
	g.enemy.spawn(Vector3(0,.014,9.4),false)
	g.enemy.safe=0.
	g.player.reset_at(Vector3(.11,.012,13.144),0.)
	g.simulation_active=true
	for i in range(15):await get_tree().physics_frame
	check(g.enemy.hunting,"pursuer sees player")
	look(g.enemy.position+Vector3.UP*1.49)
	key(KEY_R)
	check(g.enemy.hurt>2. and g.player.charge<.01,"flash stuns pursuer")
	var charge: float = g.player.charge
	key(KEY_R)
	check(g.player.charge==charge,"flash cooldown")
	key(KEY_ESCAPE)
	var frozen: Vector3=g.enemy.position
	await frame(21)
	check(g.enemy.position==frozen and g.mode=="pause","pause freezes enemy")
	key(KEY_ESCAPE)
	await wait_for("death",480)
	check(g.mode=="death","caught leads to game over")
	g.command("checkpoint")
	check(g.stage==4 and g.mode=="play" and not g.player.hidden,"safe restart")
	g.simulation_active=false
	place(Vector3(-.588,.015,15.11),g.world.interact["hide_15.1"].p)
	key(KEY_E)
	check(g.player.hidden,"enter locker")
	g.simulation_active=true
	for i in range(155):await get_tree().physics_frame
	check(g.player.hidden and g.mode=="play" and not g.enemy.hunting,"concealed")
	key(KEY_E)
	check(not g.player.hidden and g.player.position.distance_to(Vector3(-.588,.015,15.11))<.15,"leave locker")
	g.simulation_active=false
	g.enemy.spawn(Vector3(-3.25,.041,6.931),false)
	g.enemy.safe=0.
	g.enemy.mark_noise(Vector3(.44,.04,6.44),8.)
	check(g.enemy.state=="search","footstep detection")
	g.stage=6
	g.tapes={"tape102":g.code[0],"tape103":g.code[1],"tape106":g.code[2]}
	g.save_progress()
	g.start_from_save()
	await frame(2)
	place(Vector3(-7.2,.022,-15.18),g.world.interact.deck.p)
	key(KEY_E);g.command("answer")
	check(g.answered and g.stage==7 and g.mode=="play" and g.profile.checkpoint.answered,"answer continues through the chase")
	g.stage=6
	g.answered=false
	g.save_progress()
	g.start_from_save()
	place(Vector3(-7.2,.022,-15.18),g.world.interact.deck.p)
	key(KEY_E);g.command("erase")
	check(not g.restored and g.stage==7,"erase recording")
	g.stage=8
	g.save_progress()
	g.start_from_save()
	await frame(3)
	place(Vector3(-30.622,.01,128.42),g.world.interact.exit.p)
	key(KEY_E)
	check(g.follow=="absent" and g.mode=="play" and g.profile.checkpoint.follow=="absent","erased recording continues at gate")
	g.to_menu()
	check(g.can_continue and g.profile.checkpoint.stage==6,"post-ending replay")

func measure(label: String, pos: Vector3, target: Vector3) -> void:
	place(pos,target)
	for i in range(45):
		g.world.tick(.016,g.player.camera.global_position)
		await RenderingServer.frame_post_draw
	var samples: Array[float] = []
	var gpu: Array[float] = []
	var cpu: Array[float] = []
	var viewport := get_viewport().get_viewport_rid()
	var calls := 0
	var tris := 0
	var last := Time.get_ticks_usec()
	var start := last
	for i in range(135):
		g.world.tick(.016,g.player.camera.global_position)
		g.player.rotation.y += .0014*cos(i*.072)
		g.player.visual(.016,g.stress,true)
		if g.enemy.visible:g.enemy.animate(.016)
		await RenderingServer.frame_post_draw
		var stamp := Time.get_ticks_usec()
		samples.append(float(stamp-last)*.001)
		last = stamp
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
		calls+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		tris+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	samples.sort()
	gpu.sort()
	cpu.sort()
	var n:=samples.size()
	var detail: int = g.settings.detail
	var tag := str(detail)+"_"+label
	metrics[tag]={"mean_fps":snappedf(1000000.*n/(last-start),.1),"frames":n,"p95_ms":snappedf(samples[int(.95*n)],.01),"median_ms":snappedf(samples[int(.5*n)],.01),"max_ms":snappedf(samples.back(),.01),"mean_draw_calls":roundi(float(calls)/n),"mean_primitives":roundi(float(tris)/n),"vram_MiB":roundi(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.0)}
	metrics[tag]["gpu_median_ms"]=snappedf(gpu[int(.5*n)],.01)
	metrics[tag]["gpu_p95_ms"]=snappedf(gpu[int(.95*n)],.01)
	metrics[tag]["cpu_median_ms"]=snappedf(cpu[int(.5*n)],.01)
	print("QA: frame metric ",tag," ",metrics[tag])
	check(metrics[tag].mean_fps>0. and n==135,"timed "+tag)

func benchmark() -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	metrics["adapter"]=RenderingServer.get_video_adapter_name()
	metrics["renderer"]=RenderingServer.get_current_rendering_method()
	metrics["window"]=str(DisplayServer.window_get_size())
	for preset in ([1,0,2] if case_name=="perf" else [1]):
		g.settings.detail=preset
		g.apply_options()
		g.new_game()
		await frame(3)
		await measure("gate",Vector3(-30.64,.073,139.57),Vector3(-28.21,3.22,126.8))
		await measure("yard",Vector3(-1.72,.036,58.3),Vector3(-.18,7.08,21.1))
		g.stage=2
		g.save_progress()
		g.start_from_save()
		await frame(3)
		await measure("hall",Vector3(.142,.019,19.471),Vector3(.042,1.534,6.2))
		g.enemy.spawn(Vector3(.161,.017,9.42),false)
		g.stress=.889
		await measure("pursuit",Vector3(.14,.01,14.59),Vector3(0,1.753,10.24))

func soundcheck() -> void:
	var rec := AudioEffectRecord.new()
	var bus := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,rec)
	rec.set_recording_active(true)
	check(not AudioServer.is_bus_mute(0) and g.audio.rain.playing and g.audio.drone.playing and g.audio.danger.playing,"three ambient layers active on sound bus")
	await get_tree().create_timer(1.0).timeout
	g.new_game()
	await frame(3)
	place(Vector3(-22.42,.009,122.287),g.world.interact.guard.p)
	g.simulation_active=true
	g.qa_vector=Vector2(0,-1)
	await get_tree().create_timer(1.1).timeout
	g.qa_vector=Vector2.ZERO
	key(KEY_F)
	g.audio.located("three",g.player.position+Vector3(-1.54,1.,1.77),-8.6,.81)
	await get_tree().create_timer(1.84).timeout
	g.simulation_active=false
	g.stage=4
	g.save_progress()
	g.start_from_save()
	await frame(3)
	for tape in g.Story.ORDER:
		g.read(tape)
		await frame(2)
		check(g.audio.cassette.playing and g.audio.cassette.stream==g.audio.streams[tape],"starts recording "+tape)
		await get_tree().create_timer(.86).timeout
		key(KEY_E)
		check(not g.audio.cassette.playing,"stops "+tape)
	g.enemy.spawn(Vector3(.11,.012,10.37),false)
	g.enemy.safe=0.
	place(Vector3(.042,.01,15.26),Vector3(.11,1.716,10.37))
	g.simulation_active=true
	await get_tree().create_timer(.77).timeout
	key(KEY_R)
	await get_tree().create_timer(1.31).timeout
	g.audio.play("slam",-9.1,.8,true)
	await get_tree().create_timer(3.87).timeout
	check(g.mode in ["death","catch"],"chase reaches the attack with audio on")
	rec.set_recording_active(false)
	var clip := rec.get_recording()
	AudioServer.remove_bus_effect(0,bus)
	if clip:
		metrics["recorded_s"]=clip.get_length()
		metrics["rate"]=clip.mix_rate
		metrics["stereo"]=clip.stereo
		var ok:=clip.save_to_wav(out.path_join("mix.wav"))
		check(ok==OK and clip.stereo and clip.get_length()>8.0,"game-only stereo output recorded")
	else:
		check(false,"empty mix")

func graphics() -> void:
	g.settings.detail=2
	g.apply_options()
	g.fade=0.
	await shot("A_Title",35)
	g.new_game()
	await frame(4)
	g.interface.hide()
	place(Vector3(-30.64,.073,139.57),Vector3(-28.21,3.22,126.8))
	await shot("B_Main_gate",31)
	place(Vector3(-22.663,.019,122.42),g.world.interact.guard.p)
	await shot("C_Desk",19)
	key(KEY_E)
	check(not g.world.props.card.visible,"campus card removed")
	key(KEY_E)
	place(Vector3(-2.86,.013,84.64),Vector3(-.15,6.62,26.16))
	await shot("D_Courtyard",19)
	place(Vector3(-3.9,.014,43.6),Vector3(-.25,11.11,23.31))
	await shot("E_A1",20)
	place(Vector3(-1.7,.014,30.71),Vector3(.02,3.11,21.31))
	await shot("F_Steps",19)
	g.stage=2
	g.save_progress()
	g.start_from_save()
	await frame(3)
	place(Vector3(.113,.014,18.42),Vector3(.206,1.617,4.311))
	await shot("G_Corridor",22)
	place(Vector3(-4.176,.014,17.41),Vector3(-7.422,1.583,11.223))
	await shot("H_Class",18)
	place(Vector3(-4.125,.014,7.53),Vector3(-7.184,1.243,4.886))
	await shot("I_Lab",17)
	place(Vector3(7.644,.014,3.542),Vector3(7.126,1.551,.837))
	await shot("J_Breakers",19)
	g.stage=4
	g.world.sync(4,{},true)
	check(g.world.switch_handles.size()==4 and g.world.switch_handles[0].position.y>0. and g.world.switch_handles[1].position.y<0.,"powered panel reflects correct pair")
	await shot("K_Electric",18)
	place(Vector3(-.285,.014,-13.513),Vector3(.043,1.341,-18.21))
	g.world.roll()
	for i in range(41):g.world.tick(.051,g.player.camera.global_position)
	await shot("L_Wheelchair",20)
	check(g.world.wheelchair.position.x<1.83,"wheelchair crossed doorway")
	place(Vector3(3.25,.014,-12.682),Vector3(8.13,1.353,-15.116))
	await shot("M_Ward",16)
	place(Vector3(-6.86,.014,-14.776),Vector3(-7.119,1.573,-17.423))
	await shot("N_Studio",19)
	g.enemy.spawn(Vector3(.183,.017,10.11),false)
	place(Vector3(-.257,.017,16.53),Vector3(0,1.594,10.94))
	await shot("O_Presence",18)
	place(Vector3(.247,.014,12.41),Vector3(.173,1.873,10.13))
	await shot("P_Face",18)
	g.caught()
	g.catching(.314)
	g.mode="shoot"
	g.shock=.09
	g.fade=0.
	await shot("Q_Catch",16)
	check(g.menu_eye.current and g.enemy.visible,"attack camera active")
	g.interface.show()
	g.catching(1.37)
	await shot("R_Caught",8)
	check(g.mode=="death","death overlay")

func storage() -> void:
	var prof=g.Profile.new()
	var stem: String="qa-recovery-"+str(OS.get_process_id())+".cfg"
	prof.location="user://"+stem
	check(prof.location!="user://night.cfg" and g.profile.location=="user://qa-night.cfg","test saves isolated from player")
	prof.settings.volume=35
	prof.settings.sense=1.4
	prof.settings.difficulty=2
	prof.settings.reduced=true
	check(prof.flush(),"settings-only file written and reopened")
	var recover=g.Profile.new()
	recover.location=prof.location
	recover.read_file()
	check(not recover.saved and recover.settings==prof.settings,"settings read even before new game")
	prof.endings["called"]=true
	prof.checkpoint={"stage":3,"code":"732","tapes":{},"docs":{"evidence105":true},"restored":false}
	check(prof.flush(),"first checkpoint written")
	prof.checkpoint.stage=4
	check(prof.flush(),"next checkpoint and backup written")
	recover.read_file()
	check(recover.saved and recover.checkpoint.stage==4 and recover.endings.has("called") and not recover.recovered,"normal save read-back")
	var bad := ConfigFile.new()
	bad.set_value("story","checkpoint",{"stage":3,"tapes":{},"docs":{}})
	bad.save(prof.location)
	recover.read_file()
	check(recover.saved and recover.recovered and recover.checkpoint.stage==3 and recover.checkpoint.docs.has("evidence105"),"missing code recovers previous checkpoint")
	check(recover.flush() and recover.matches(prof.location),"recovered checkpoint written and read")
	check(FileAccess.file_exists(prof.location+".bak"),"good backup preserved after recovery")
	for sample in [{"stage":9},{"stage":2,"code":"132","docs":[],"tapes":{}},{"stage":5,"code":"312","docs":{},"tapes":{}},{"stage":4,"code":"312","docs":{},"tapes":{"tape103":"2"}},{"stage":3,"code":"112","docs":{},"tapes":{}},{"stage":1,"code":"-72","docs":{},"tapes":{}},{"stage":7,"code":"123","docs":{},"tapes":{"tape102":"1","tape103":"2","tape106":"3"},"restored":true}]:
		check(not recover.valid(sample),"invalid checkpoint rejected "+str(sample))
	var dir := DirAccess.open("user://")
	for ext in [".tmp",".bak",".damaged",""]:
		if dir.file_exists(stem+ext):dir.remove(stem+ext)

func navigation() -> void:
	g.new_game()
	await frame(3)
	var gate:Vector3=g.guide.destination(g.world,0,{},g.player.position)
	check(gate.z<127. and absf(gate.x+30.6)<1.,"guide uses open bay through gate")
	var turn:Vector3=g.guide.destination(g.world,1,{},Vector3(-22.,0.,122.1))
	check(absf(turn.x)<1. and turn.z>91.,"guide points around fence")
	g.stage=2
	g.save_progress()
	g.start_from_save()
	await frame(3)
	var cases := [
		[2,.08,19.3,"register"],[2,-7.,13.4,"register"],[3,-7.1,13.0,"panel"],
		[3,-7.1,3.1,"panel"],[3,7.1,2.4,"panel"],[4,.2,-4.1,"tape106"],
		[4,-3.17,2.55,"tape103"],[4,6.5,14.8,"tape102"],[5,7.1,-17.34,"keypad"],
		[6,-.16,-12.3,"deck"],[7,-6.64,-15.66,"lift"]]
	for item in cases:
		var phase:int=item[0]
		g.world.sync(phase,{},true)
		await get_tree().physics_frame
		var p:=Vector3(item[1],.011,item[2])
		var target:Vector3=g.guide.destination(g.world,phase,{},p)
		var blocked:bool=not g.world.clear_between(p+Vector3.UP*1.333,target)
		print("QA: guide ",p," toward ",target," ",g.guide.current_target)
		check(g.guide.current_target==item[3] and not blocked,"guide path to "+item[3]+" near "+str(p))
	g.world.sync(4,{},true)
	var start:=Vector3(7.1,.01,13.44)
	g.guide.destination(g.world,4,{"tape102":"1"},start)
	check(g.guide.current_target!="tape102","collected item removed from guidance")

func click_target(id: String,button: int=MOUSE_BUTTON_LEFT,offset: float=0.) -> bool:
	await frame(3)
	for record in g.interface.targets:
		if record[1]!=id:continue
		var pos:Vector2=(record[0].get_center()+Vector2(offset,0))*g.interface.ratio+g.interface.off
		var e:=InputEventMouseButton.new()
		e.pressed=true
		e.position=pos
		e.button_index=button
		g.input_delay=0.
		g._input(e)
		return true
	return check(false,"no visible input target "+id+" in "+g.mode)

func controls() -> void:
	await frame(7)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(g.mode=="help","keyboard menu navigation")
	await click_target("credits")
	check(g.mode=="credits","credits reached via controls")
	await shot("U_Credits",5)
	key(KEY_ESCAPE)
	check(g.mode=="help","credits returns to controls")
	key(KEY_ESCAPE)
	await click_target("settings")
	check(g.mode=="settings","mouse selection")
	await click_target("volume",MOUSE_BUTTON_LEFT,520.)
	check(g.settings.volume==73,"volume adjustment with pointer")
	key(KEY_LEFT)
	check(g.settings.volume==68,"volume adjustment with arrows")
	await click_target("reduced")
	await click_target("guidance")
	await click_target("difficulty",MOUSE_BUTTON_LEFT,520.)
	check(g.player.reduced and not g.settings.assist and g.settings.difficulty==2 and g.enemy.speed_scalar>1.,"reduced effects, guidance and hard difficulty")
	await click_target("back")
	check(g.mode=="title" and g.profile.matches(g.profile.location),"settings saved on close")
	await click_target("new")
	await frame(4)
	check(g.mode=="play" and g.stage==0,"start game from title button")
	var motion:=InputEventMouseMotion.new()
	motion.screen_relative=Vector2(61.,-7.)
	var old:float=g.player.rotation.y
	g._input(motion)
	check(g.player.rotation.y<old and g.player.pitch>.096,"mouse look")
	key(KEY_F)
	g.player.visual(.05,.0,true)
	check(not g.player.flashlight and not g.player.torch.visible,"flashlight toggle")
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_RIGHT
	e.pressed=true
	g.input_delay=0.
	g._input(e)
	check(g.player.flash_timer>0. and g.player.charge==0.,"right mouse flash")
	g.simulation_active=true
	g.qa_vector=Vector2(0,-1)
	g.qa_fast=true
	for i in range(36):await get_tree().physics_frame
	check(g.player.running and g.player.energy<.97,"sprint consumes stamina")
	g.qa_low=true
	for i in range(33):await get_tree().physics_frame
	check(not g.player.running and not g.player.standing and g.player.view.position.y<1.21,"crouching overrides sprint and lowers view")
	g.simulation_active=false
	g.qa_low=false
	g.qa_fast=false
	g.qa_vector=Vector2.ZERO
	place(Vector3(-22.42,.009,122.287),g.world.interact.guard.p)
	e.button_index=MOUSE_BUTTON_LEFT
	g.input_delay=.0
	g._input(e)
	check(g.stage==1 and g.mode=="note","left mouse physical interaction")
	await click_target("read")
	key(KEY_J)
	check(g.mode=="journal","journal opens")
	key(KEY_TAB)
	key(KEY_ESCAPE)
	await click_target("journal")
	key(KEY_ESCAPE)
	check(g.mode=="pause","journal returns to pause")
	await click_target("title")
	await click_target("new")
	check(g.mode=="confirm","overwriting progress requires confirmation")
	await click_target("back")
	await click_target("continue")
	check(g.mode=="play" and g.stage==1,"cancel overwrite and resume")
	await assume_stage(5)
	g.fade=0.
	check(g.world.terminals.size()>2 and g.world.terminals[0].text=="> CÓ MẶT","lab display reacts to missing recording")
	key(KEY_J)
	await click_target("doc_tape103")
	check(g.mode=="note" and g.note_key=="tape103" and g.note_return=="journal","replay tape 103 from journal")
	await shot("S_Replay",7)
	key(KEY_E)
	check(g.mode=="journal","return to full journal after replay")
	await shot("T_Labels",5)
	key(KEY_J)
	key(KEY_F3)
	check(g.show_fps,"frame rate hotkey")
	key(KEY_F11)
	check(g.settings.fullscreen and g.profile.matches(g.profile.location),"fullscreen preference hotkey persisted in QA slot")

func assume_stage(stage: int) -> void:
	g.stage=stage
	g.docs={}
	g.tapes={}
	if stage>=5:g.tapes={"tape102":g.code[0],"tape103":g.code[1],"tape106":g.code[2]}
	g.save_progress()
	g.start_from_save()
	await frame(2)

func ride_pose(seconds: float,label: String) -> void:
	while g.ride.time<seconds and g.mode=="transition":await get_tree().process_frame
	if g.mode=="transition":await shot(label,1)
	else:check(false,"missed ride shot "+label)

func cinema() -> void:
	g.new_game()
	await assume_stage(1)
	place(Vector3(-.12,1.483,22.85),g.world.interact.entrance.p)
	key(KEY_E)
	check(g.mode=="transition" and g.stage==2,"board lift via badge reader")
	await ride_pose(1.67,"Cab1_Lift")
	check(not g.world.outdoor and g.world.elevator_open<.03 and g.world.cabin_panels.size()==2,"closed doors lead to real hallway")
	await ride_pose(2.897,"Cab2_Alarm")
	check(g.world.cabin_alarm and g.world.readout.text.strip_edges()=="42","unexpected floor")
	await ride_pose(4.12,"Cab3_Opening")
	check(g.world.elevator_open>.67 and g.enemy.visible,"opening reveals figure")
	if not await wait_for("play",1000):return
	check(not g.world.outdoor and g.player.camera.current and g.stage==2 and not g.enemy.visible,"return to first person")
	await assume_stage(7)
	place(Vector3(.052,.012,20.143),g.world.interact.lift.p)
	key(KEY_E)
	check(g.mode=="transition" and g.stage==8,"return ride")
	await ride_pose(1.453,"Cab4_Return")
	if not await wait_for("play",1000):return
	check(g.world.outdoor and g.player.camera.current and g.stage==8,"return to exterior")
	await assume_stage(1)
	place(Vector3(-.12,1.483,22.85),g.world.interact.entrance.p)
	key(KEY_E)
	while g.mode=="transition" and g.ride.time<.72:await get_tree().process_frame
	key(KEY_E)
	if not await wait_for("play",1000):return
	check(g.ride.skip and g.ride.time<2.9 and not g.world.outdoor and g.stage==2,"skip still enters corridor")

# Deterministic camera and input beats for --write-movie at 30 FPS.
# Cut between individual game scenes. The continuous traversal test is route().
func sample() -> void:
	g.settings.detail=2
	g.apply_options()
	await frame(67)
	g.new_game()
	g.simulation_active=true
	g.qa_vector=Vector2(0,-1)
	g.narration_time=0.
	for i in range(108):
		if i>=47:
			g.player.aim(Vector2(1.23,1.98))
		await get_tree().process_frame
	g.simulation_active=false
	g.qa_vector=Vector2.ZERO
	place(Vector3(-22.829,.014,122.108),g.world.interact.guard.p+Vector3(.0,.36,.01))
	for i in range(41):
		g.player.aim(Vector2(.14,2.15))
		g.player.visual(1./30.,0.,true)
		g.world.tick(1./30.,g.player.position)
		g.nearest=g.find_target()
		await get_tree().process_frame
	key(KEY_E)
	check(g.mode=="note","shot of guard card")
	await frame(66)
	key(KEY_E)
	place(Vector3(-2.91,.019,84.13),Vector3(.46,6.55,25.13))
	g.simulation_active=true
	g.qa_vector=Vector2(0,-1)
	await frame(75)
	g.simulation_active=false
	g.qa_vector=Vector2.ZERO
	place(Vector3(-.258,1.473,22.972),g.world.interact.entrance.p)
	await frame(18)
	key(KEY_E)
	check(g.mode=="transition","shot of boarding cabin")
	if not await wait_for("play",290):return
	g.simulation_active=true
	g.qa_vector=Vector2(.0,-1.)
	for i in range(27):
		g.player.aim(Vector2(-9.4,.11))
		await get_tree().process_frame
	g.simulation_active=false
	g.qa_vector=Vector2.ZERO
	place(Vector3(-4.176,.014,17.41),Vector3(-7.422,1.583,11.223))
	g.simulation_active=true
	g.qa_vector=Vector2(0,-1)
	await frame(28)
	g.simulation_active=false
	g.qa_vector=Vector2.ZERO
	place(Vector3(-7.14,.018,13.51),g.world.interact.register.p+Vector3(.0,.52,.0))
	g.simulation_active=true
	for i in range(52):
		g.player.aim(Vector2(.0,2.621))
		await get_tree().process_frame
	g.simulation_active=false
	await assume_stage(3)
	place(Vector3(7.07,.019,2.44),g.world.interact.panel.p)
	key(KEY_E)
	await frame(10)
	for button in [KEY_1,KEY_2,KEY_3,KEY_4]:
		key(button)
		await frame(9)
	key(KEY_ENTER)
	check(g.stage==4,"shot of successful breakers")
	await frame(14)
	key(KEY_E)
	place(Vector3(.186,.014,16.35),Vector3(.094,1.727,9.674))
	g.enemy.spawn(Vector3(.071,.017,4.024),false)
	g.enemy.safe=.05
	g.simulation_active=true
	g.narration_time=.0
	g.world.blackout=.42
	await frame(69)
	check(g.enemy.hunting,"shot of advancing pursuer")
	key(KEY_R)
	check(g.enemy.hurt>0.,"shot of stun")
	g.qa_vector=Vector2(0,1.)
	await frame(26)
	g.qa_vector=Vector2.ZERO
	g.simulation_active=false
	for i in range(20):
		g.fade=(i+1)/20.
		await get_tree().process_frame
	g.interface.hide()
	await frame(5)

func grounds() -> void:
	g.new_game()
	await frame(3)
	var level = g.world
	var campus = level.campus
	var nav = g.guide.pathfinder
	var origin: Vector3=g.player.position
	check(level.outside_grid==g.enemy.graph.grid and nav.grid==level.outside_grid,"one navigation grid for the whole campus")
	for place_info in campus.PLACES:
		var pos: Vector2=place_info[2]
		var at:=Vector3(pos.x,.01,pos.y)
		var route: PackedVector2Array=nav.path(origin,at)
		check(not route.is_empty() and route[-1].distance_to(pos)<.41 and not nav.grid.is_point_solid(nav.index(at)),"gate to "+place_info[0])
		var back: PackedVector2Array=nav.path(at,Vector3(0,.01,31))
		check(not back.is_empty() and back[-1].distance_to(Vector2(0,31))<.41,"return to A1 from "+place_info[0])
	for dest in [Vector3(-198,0,164),Vector3(241,0,-28),Vector3(-100,0,-60),Vector3(101,0,-314),Vector3(130,0,-279)]:
		check(nav.path(origin,dest).is_empty(),"perimeter closed at "+str(dest))
	key(KEY_M)
	check(g.mode=="atlas","map shortcut")
	await frame(2)
	if render:
		await shot("Grounds_Map",2)
		await click_target("place_4")
	else:
		g.command("place_4")
	check(g.mode=="play" and g.guide.pin==4 and g.stage==0,"optional library pin leaves story alone")
	key(KEY_TAB)
	await shot("Grounds_Book",2)
	key(KEY_M)
	check(g.mode=="atlas","map opens from journal")
	key(KEY_ESCAPE)
	check(g.mode=="journal","back to journal")
	key(KEY_TAB)
	g.guide.select_place(-1)
	if render:
		g.interface.hide()
		for view in [
			["Canteen",Vector3(-100,.07,-13),Vector3(-102,1.95,-33)],
			["Library",Vector3(8,.04,-146),Vector3(3,3.05,-167)],
			["Gate",Vector3(-30.64,.03,139.57),Vector3(-28,4,126)],
			["F1",Vector3(78,.03,-85),Vector3(99,8,-99)],
			["G1",Vector3(113,.03,55),Vector3(112,3,-33)],
			["Bikes",Vector3(166,.03,47),Vector3(162,1.6,33)],
			["Round",Vector3(-140,.03,123),Vector3(-140,3,106)],
			["E1",Vector3(-166,.03,8),Vector3(-166,5,-15)],
			["Atrium",Vector3(-22,.08,.63),Vector3(-55,3.05,.63)],
			["Court",Vector3(-56,.03,49),Vector3(-2,8,19)],
			["GateB",Vector3(78,.03,-313),Vector3(92,1.88,-313)],
			["GateE",Vector3(-199,.03,142),Vector3(-198,2,158)],
			["Study",Vector3(-49,.05,-175),Vector3(-42,2.21,-191)],
			["BlockB",Vector3(4,.04,-209),Vector3(2,3,-230)],
			["Tower",Vector3(0,.16,66),Vector3(0,18,14)]]:
			g.enemy.visible=false
			campus.haunting.reset()
			place(view[1],view[2])
			campus.haunting.tick(g,.01)
			campus.haunting.tick(g,1.49)
			level.tick(.016,g.player.camera.global_position)
			await shot("Grounds_"+view[0],3)
		return
	# Cross both former invisible walls on foot and keep the checkpoint untouched.
	for target in [Vector2(-30.6,120),Vector2(-65,95),Vector2(-85,56),Vector2(-100,-13),Vector2(-65,1),Vector2(-40,1),Vector2(-68,-28),Vector2(3,-39),Vector2(4,-132),Vector2(7,-158),Vector2(64,-186),Vector2(112,-87),Vector2(119,38),Vector2(0,31)]:
		if not await walk(target,true):return
		check(g.player.is_on_floor() and g.stage==0,"walk to "+str(target))
	check(g.profile.checkpoint.stage==0 and not g.enemy.awake,"exploration preserves checkpoint and story")
	check(campus.haunting.visited.has("canteen") and campus.haunting.visited.has("library"),"encounters happen along live walk")
	for keyname in campus.haunting.SCENES:
		var scene: Array=campus.haunting.SCENES[keyname]
		campus.haunting.reset()
		g.enemy.visible=false
		var from: Vector3=scene[0]+Vector3(0,0,6)
		if keyname in ["corridor","lab"]:from=scene[0]-Vector3(4,0,0)
		if keyname=="carpark":from=scene[0]+Vector3(0,0,6)
		if keyname in ["east","workshop"]:from=scene[0]+Vector3(6,0,0)
		if keyname=="west":from=scene[0]+Vector3(0,0,2)
		place(from,scene[0]+Vector3.UP)
		campus.haunting.tick(g,.01)
		check(campus.haunting.active==keyname and not g.enemy.awake and (scene[4]==null or g.enemy.visible),"local encounter "+keyname)
		for i in 13:campus.haunting.tick(g,.5)
		check(campus.haunting.active.is_empty() and g.stage==0,"no immediate repeat "+keyname)
		if keyname=="canteen":
			check(campus.haunting.chair.position.distance_to(campus.haunting.chair_start)>1.,"empty chair moves")
		if keyname=="clinic":
			check(campus.haunting.trolley.position.distance_to(campus.haunting.trolley_start)>5.,"clinic wheelchair moves")
	g.new_game()
	check(campus.haunting.visited.is_empty() and not g.enemy.visible,"new shift resets optional events")
