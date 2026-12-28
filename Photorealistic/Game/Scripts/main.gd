extends Node3D

const Level = preload("res://Scripts/world.gd")
const Hero = preload("res://Scripts/walker.gd")
const Caller = preload("res://Scripts/presence.gd")
const GUI = preload("res://Scripts/interface.gd")
const Mix = preload("res://Scripts/soundscape.gd")
const Story = preload("res://Scripts/story.gd")
const Profile = preload("res://Scripts/profile.gd")
const Film = preload("res://Shaders/film.gdshader")

var profile := Profile.new()
var settings: Dictionary
var endings: Dictionary
var world
var guide = preload("res://Scripts/guide.gd").new()
var player := Hero.new()
var enemy
var interface := GUI.new()
var audio := Mix.new()
var mode := "boot"
var return_mode := "title"
var journal_return := "play"
var atlas_return := "play"
var note_return := "play"
var stage := 0
var docs := {}
var tapes := {}
var code := "417"
var restored := false
var answered := false
var can_continue := false
var showing_menu := false
var menu_eye := Camera3D.new()
var menu_time := 0.
var menu_timer := 8.
var toast_time := 0.
var toast := ""
var narration_time := 0.
var narration := ""
var note_key := ""
var nearest := ""
var objective_time := 0.
var hint_time := 0.
var save_clock := 0.
var pin := ""
var toggles := [false,true,false,true]
var stress := 0.
var shock := 0.
var fade := 1.
var blink := 0.
var ride = preload("res://Scripts/elevator.gd").new()
var catching_time := 0.
var hidden_at := ""
var last_position := Vector3.ZERO
var last_heading := 0.
var tutorial_time := 0.
var game_clock := .0
var progress_clock := .0
var scare_flags := {}
var spawn_delay := .0
var input_delay := .0
var aim_assist := 0.
var show_fps := false
var qa_mode := ""
var qa_path := ""
var auto_walk := false
var qa_vector := Vector2.ZERO
var qa_fast := false
var qa_low := false
var simulation_active := false
var pending_save := false
var shift_ui := false
var base_speed := 1.
var previous_target := ""
var external_pause := false

var follow := ""
var echo = preload("res://Scripts/echo.gd").new()
var library
var relay
const LIBRARY_DOOR = Vector3(1.8,1.34,-161.08)

func goal_text() -> String:
	if follow=="":return Story.GOALS[stage]
	if echo.step!="":
		if echo.step=="silence":return "Tắt đèn, đứng yên   %.1f / 4 s"%echo.still
		return echo.TASKS[echo.step][0]
	return "Mang chìa 04 đến thư viện khu A"

func goal_tip() -> String:
	if follow=="":return Story.TIPS[stage]
	if echo.step!="":return echo.TASKS[echo.step][1]
	return "Lần theo đường trên bản đồ tới khu A. Tìm cửa có biển 02:18, đối diện sân trong."

func remember_walk(p: Vector3) -> Array:
	# Centimetres survive the text save round-trip even on a diagonal route.
	return [roundi(p.x*100.),roundi((p.y+.04)*100.),roundi(p.z*100.)]

func follow_shift(key: String, at_gate := false) -> void:
	follow=key
	showing_menu=false
	stage=1
	code=profile.checkpoint.code
	docs=profile.checkpoint.get("docs",{}).duplicate()
	tapes=profile.checkpoint.get("tapes",{}).duplicate()
	install_level(true)
	echo.reset()
	guide.story_target="library"
	guide.select_place(-1)
	world.sync(stage,{},true)
	world.campus.haunting.reset()
	enemy.awake=false
	enemy.visible=false
	enemy.hunting=false
	enemy.force_chase=false
	enemy.stress=0.
	enemy.glimpse=0.
	if not world.interact.has("library"):
		world.interact.library={"p":LIBRARY_DOOR,"radius":3.6,"yaw":0.}
		world.box(world,Vector3(1.8,2.75,-164.42),Vector3(2.56,.21,6.65),"frame")
		for side in [-1,1]:
			world.box(world,Vector3(1.8+side*1.15,1.32,-164.42),Vector3(.17,2.65,6.65),"frame")
			world.box(world,Vector3(1.8+side*.53,1.14,-161.32),Vector3(1.04,2.3,.19),"door")
			world.box(world,Vector3(1.8+side*.13,1.06,-161.18),Vector3(.035,.46,.08),"metal")
		world.paint.sign(world,["THƯ VIỆN   /   02:18",1.8,2.52,-161.08,.19,"amber",0,0,"bold",true])
	if profile.checkpoint.get("key_back",false):
		echo.restore(self)
		light_window()
	var done: bool=profile.checkpoint.get("key_back",false)
	var point = profile.checkpoint.get("walk",null)
	if point is Array and point.size()==3 and point[0] is int and point[1] is int and point[2] is int:
		point=Vector3(point[0],point[1],point[2])/100.
	if echo.step in ["guard","watch"]:
		player.reset_at(Vector3(.113,1.601,23.067) if echo.step=="guard" else Vector3(-22.16,.074,121.272),PI)
	elif at_gate:
		player.energy=1.
		player.charge=1.
		audio.play("static",-11.,.84)
		audio.located("key",player.position+Vector3.UP,-6.,1.1)
	elif not done and point is Vector3 and point.is_finite() and not profile.checkpoint.get("inside_before",false):
		player.reset_at(point,0.)
	else:
		player.reset_at(Vector3(1.8,.09,-158 if done else -146),-2.32 if done else 0.,.21 if done else 0.)
	progress_clock=0.
	hint_time=0.
	scare_flags.clear()
	shock=0.
	blink=0.
	player.hand.visible=true
	stress=0.
	fade=0. if at_gate else .7
	tutorial_time=100.
	objective_time=9.
	set_mode("play")
	if done:
		guide.select_place(-1)
		narrate(goal_text(),4.)
	elif profile.checkpoint.get("library",false):
		enter_library(true)
	elif at_gate:
		narrate(Story.ENDINGS[key],5.5)
	else:
		narrate("Chìa phòng nhóm vẫn trong túi. Trên móc có khắc số 04.",4.5)

func crossing() -> void:
	if player.position.y < -3.:
		command("checkpoint")
		return
	if echo.step!="":
		echo.tick(self,get_physics_process_delta_time())
		if world.outdoor and guide.pin>=0 and player.position.distance_to(guide.outdoor_goal(world,stage))<3.:
			guide.select_place(-1)
		return
	var p := player.position
	if progress_clock>5.6 and p.z>85. and once("dispatch"):
		audio.play("three",-12.,.79,true)
		narrate("Đài bảo vệ  ·  “Em trực A11, mang chìa về thư viện. Đừng để người kia ký.”",6.)
	var distance := p.distance_to(LIBRARY_DOOR)
	# Keep each crossed section on disk so a reload cannot put the player back in the chase.
	var leg: int = profile.checkpoint.get("leg",0)
	var next := 3 if distance<24. else (2 if distance<120. else (1 if distance<211. else 0))
	if next>leg:
		profile.checkpoint.leg=next
		profile.checkpoint.walk=remember_walk(p)
		if profile.flush():save_clock=2.2
		else:notify("Không ghi được mốc trên đường tới thư viện.",3.)
		match next:
			1:
				audio.located("caster",p+player.basis.z*3.,-8.,.84,16.)
				narrate("Tiếng kéo ghế ở phòng 101… nghe sát ngay sau lưng.",4.)
			2:
				audio.play("static",-12.,.73)
				narrate("Đài bảo vệ  ·  “Sao em còn ở ngoài? Chú vừa mở cửa cho em mà.”",5.5)
			3:
				audio.located("knock",LIBRARY_DOOR,-4.,.75,32.)
				narrate("Có người ở trong đang gõ cửa xin ra.",4.)
	if guide.pin>=0 and p.distance_to(guide.outdoor_goal(world,stage))<3.:guide.select_place(-1)

const WINDOW=Vector3(11.68,5.15,-148.8)

func light_window():
	if world.interact.has("window"):return
	world.interact.window={"p":WINDOW-Vector3(.22,0,0),"radius":16.,"yaw":0.}
	world.box(world,WINDOW,Vector3(.09,1.56,2.4),"window")
	world.box(world,WINDOW-Vector3(.07,0,0),Vector3(.08,1.63,.08),"frame")
	world.create_light([10.9,5.12,-148.8,"warm",3.,5.,"steady",false,0,0,0])
	if profile.checkpoint.get("signed",false):
		enemy.position=WINDOW+Vector3(-.2,-1.26,.58)
		enemy.rotation.y=-2.32
		enemy.visible=true
		enemy.awake=false
		enemy.glimpse=30.

func return_to_court():
	var session=library
	session.site.visible=false
	session.remove_child(session.site)
	session.site.queue_free()
	session.site=null
	await get_tree().process_frame
	install_level(true)
	world.sync(1,{},true)
	profile.checkpoint.signed=session.d.decision=="signed"
	light_window()
	player.reset_at(Vector3(1.8,.07,-158),-2.32,.21)
	guide.select_place(-1)
	session.window=WINDOW
	leave_library(true)

func end_relay():
	if not relay:return
	relay.d.seen=true
	relay.record.last=relay.d.duplicate(true)
	relay.record.write()
	relay.mix.stop_all()
	relay.queue_free()
	relay=null

func enter_library(resuming: bool=false) -> void:
	if library or follow=="":return
	set_mode("library")
	persist_preferences()
	interface.show()
	audio.process_mode=Node.PROCESS_MODE_DISABLED
	if world:
		remove_child(world)
		world.queue_free()
		world=null
		enemy=null
	library=load("res://Season2/session.gd").new()
	library.host=self
	library.hero=player
	add_child(library)
	library.play("" if resuming and not library.record.run.is_empty() else follow)
	if not library.d.doors.has("entry"):
		library.rules.open("entry")
	if not library.d.returned and library.d.checkpoint in ["court","desk"] and library.d.decision=="":
		player.reset_at(Vector3(0,.03,-1.2),0.)
		library.d.checkpoint="desk"
		library.record.write()
	profile.checkpoint.library=true
	profile.flush()

func leave_library(done: bool, walking: bool=false) -> void:
	if not library:return
	library.record.write()
	persist_preferences()
	player.step.disconnect(library.step)
	if done:
		# The radio keeps playing in 3D while campus controls, map and saves are live.
		relay=library
		relay.begin_relay()
	else:
		remove_child(library)
		library.queue_free()
	library=null
	interface.show()
	audio.process_mode=Node.PROCESS_MODE_INHERIT
	if walking:
		profile.checkpoint.library=false
		profile.checkpoint.inside_before=true
		profile.flush()
		await follow_shift(follow)
		if world:
			player.reset_at(Vector3(1.8,.09,-158),PI)
			narrate("Chìa vẫn trong túi. Mình còn việc ở quầy.",4.)
	elif done:
		profile.checkpoint.library=false
		profile.checkpoint.key_back=true
		echo.advance(self,"window")
		set_mode("play")
		objective_time=7.
		narration_time=0.
		player.hand.visible=true
	else:to_menu()

func _ready() -> void:
	get_tree().auto_accept_quit = false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa="):qa_mode = arg.trim_prefix("--qa=")
		if arg.begins_with("--out="):qa_path = arg.trim_prefix("--out=")
	if qa_mode.begins_with("s2"):
		player.setup()
		for unused in [player,menu_eye,interface,audio]:unused.free()
		get_tree().change_scene_to_file.call_deferred("res://Season2/season.tscn")
		return
	var headless := DisplayServer.get_name()=="headless"
	if headless and qa_mode.is_empty():
		qa_mode = "check"
	profile.load_data(not qa_mode.is_empty())
	settings = profile.settings
	endings = profile.endings
	# Older saves only recorded which A11 outcomes were reached.
	if qa_mode=="" and not profile.checkpoint.has("follow"):
		var old=preload("res://Season2/record.gd").new()
		if old.read() and not old.run.seen and not profile.checkpoint.has("unified"):
			if profile.checkpoint.is_empty():
				profile.checkpoint={"stage":0,"code":"123","tapes":{},"docs":{},"restored":false}
			profile.checkpoint.follow=old.run.memory
			profile.checkpoint.library=true
			profile.saved=true
		elif profile.checkpoint.get("stage",0)==6 and endings.size()==1 and not profile.checkpoint.has("unified"):
			profile.checkpoint.follow=endings.keys()[0]
	can_continue = profile.saved
	add_child(player)
	player.setup()
	add_child(menu_eye)
	menu_eye.current = true
	menu_eye.fov = 62.
	menu_eye.far = 154.
	add_child(audio)
	audio.silent = qa_mode not in ["","soundcheck","sample"]
	audio.init()
	player.step.connect(on_step)
	player.breathe.connect(func():audio.play("breath",-14.,1.04))
	var film_layer := CanvasLayer.new()
	film_layer.layer = 3
	add_child(film_layer)
	var post := ColorRect.new()
	post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var filter := ShaderMaterial.new()
	filter.shader = Film
	post.material = filter
	film_layer.add_child(post)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	layer.add_child(interface)
	interface.film = filter
	interface.setup(self)
	apply_options()
	if not headless:
		if qa_mode=="" and not settings.fullscreen:
			var bounds := DisplayServer.screen_get_usable_rect()
			var size := DisplayServer.window_get_size()
			var fit := minf(float(bounds.size.x-48)/size.x,float(bounds.size.y-78)/size.y)
			if fit<1. and fit>.1:
				size=Vector2i(Vector2(size)*fit)
				DisplayServer.window_set_size(size)
				DisplayServer.window_set_position(bounds.position+(bounds.size-size)/2)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
	launch()

func launch() -> void:
	install_level(false)
	to_menu()
	if profile.recovered:notify("Đã khôi phục tiến độ từ bản lưu dự phòng.",4.2)
	if qa_mode!="":
		print("QA: begin ",qa_mode," on ",DisplayServer.get_name())
		if qa_mode=="check":
			return
		var tests = load("res://Scripts/tests.gd").new()
		add_child(tests)
		tests.run(self,qa_mode,qa_path)

func install_level(outdoor: bool) -> void:
	if world and world.outdoor==outdoor:
		world.blackout = .0
		return
	if world:
		remove_child(world)
		world.queue_free()
	world = Level.new()
	add_child(world)
	world.build(outdoor,settings.detail,settings.brightness,settings.reduced)
	# Avoid banded flashlight shadows on the long exterior facades in OpenGL.
	if RenderingServer.get_current_rendering_method()=="gl_compatibility":
		player.torch.shadow_bias=.25 if outdoor else .041
	audio.install(world)
	enemy = Caller.new()
	world.add_child(enemy)
	enemy.install(world)
	guide.install(world)
	enemy.found.connect(caught)
	enemy.footsteps_at.connect(audio.pursuer_step)
	enemy.howl_at.connect(audio.warning)
	apply_difficulty()

func apply_difficulty() -> void:
	if enemy:
		enemy.speed_scalar = [.73,1.,1.173][int(settings.difficulty)]
		enemy.soft_mode = settings.reduced

func apply_options() -> void:
	player.sense = settings.sense
	player.reduced = settings.reduced
	player.preference = settings.detail
	audio.volume(settings.volume,settings.reduced)
	apply_difficulty()
	if library:library.apply_preferences()
	if world:
		world.set_quality(settings.detail,settings.brightness,settings.reduced)
	if qa_mode=="":
		var desired := DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode()!=desired:
			DisplayServer.window_set_mode(desired)
	var viewport := get_viewport()
	viewport.scaling_3d_scale = [.68,.852,1.0][int(settings.detail)]
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if settings.detail<2 else Viewport.SCALING_3D_MODE_BILINEAR
		viewport.fsr_sharpness = .48
		viewport.use_taa = settings.detail==2

func change_option(id: String,delta: int) -> void:
	match id:
		"quality":settings.detail = posmod(settings.detail+delta,3)
		"brightness":settings.brightness = clampf(snappedf(settings.brightness+.05*delta,.05),.65,1.75)
		"voice":
			if library:library.set_voice(delta)
			return
		"volume":settings.volume = clampi(settings.volume+delta*5,0,100)
		"sensitivity":settings.sense = clampf(snappedf(settings.sense+delta*.1,.1),.2,3.)
		"fullscreen":settings.fullscreen = not settings.fullscreen
		"reduced":settings.reduced = not settings.reduced
		"guidance":settings.assist = not settings.assist
		"difficulty":settings.difficulty = posmod(settings.difficulty+delta,3)
		_:return
	apply_options()
	pending_save = true
	ui_sound()

func persist_preferences() -> void:
	if pending_save:
		pending_save = false
		if not profile.flush():notify("Không lưu được thiết lập.",3.)

func save_progress() -> void:
	profile.checkpoint = {"unified":true,"stage":stage,"docs":docs.duplicate(),"tapes":tapes.duplicate(),"code":code,"restored":restored,"answered":answered}
	if profile.flush():
		can_continue = true
		save_clock = 2.21
	else:
		notify("Không ghi được mốc lưu. Kiểm tra thư mục AppData.",4.1)

func ui_sound() -> void:
	if library:
		library.mix.play("click",-20.1,1.38)
		return
	audio.play("click",-20.1,1.38)

func notify(message: String, seconds: float=2.5) -> void:
	toast = message
	toast_time = seconds

func narrate(message: String,seconds: float=4.6) -> void:
	narration = message
	narration_time = seconds

func set_mode(next: String,index: int=0) -> void:
	mode = next
	if relay:relay.mix.process_mode=Node.PROCESS_MODE_INHERIT if next=="play" else Node.PROCESS_MODE_DISABLED
	interface.focus(index)
	input_delay = .078
	toast_time = 0.
	if qa_mode=="":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if next in ["play","catch"] else Input.MOUSE_MODE_VISIBLE
	# Simulations send controls through the same handlers without grabbing the desktop mouse.
	if next=="play":
		player.camera.current = true
		nearest = ""
		save_clock = maxf(save_clock,0)
	if next!="play" and next!="catch":
		player.running = false
		qa_vector = Vector2.ZERO

func to_menu() -> void:
	end_relay()
	echo.reset()
	guide.story_target=""
	follow=""
	guide.select_place(-1)
	persist_preferences()
	install_level(false)
	showing_menu = true
	menu_eye.current = true
	menu_eye.fov = 62.
	player.hand.visible = false
	player.torch.visible = false
	player.spill.visible = false
	player.strobe.visible = false
	player.hidden = false
	enemy.awake = false
	enemy.hunting = false
	enemy.hurt = 0
	enemy.stress = 0.
	world.sync(0,{},true)
	enemy.apparate(Vector3(.29,.018,10.3),Vector3(-.86,1.55,18.94),22.)
	menu_time = .0
	menu_timer = 8.
	shock = 0.
	blink = 0.
	stress = .0
	fade = .85
	narration_time = .0
	save_clock = .0
	set_mode("title")
	menu_camera(0.)

func menu_camera(dt: float) -> void:
	menu_time += dt
	var m := menu_time*(.13 if settings.reduced else 1.)
	menu_eye.position = Vector3(-.959+.119*sin(m*.157),1.529+.023*sin(m*.363),18.913+.364*sin(m*.148))
	menu_eye.look_at(Vector3(-3.141+.206*sin(m*.21),1.51,8.6))
	menu_eye.rotation.z = -.023+.006*sin(m*.154)
	enemy.elapsed = menu_time
	enemy.animate(dt)
	if menu_time>menu_timer:
		menu_timer = menu_time+randf_range(8.,16.)
		world.blackout = .325
		enemy.visible = not enemy.visible
		audio.play("knock",-17.,.61,true)
	world.tick(dt,menu_eye.position)
	fade = move_toward(fade,0.,dt*.98)

func new_game() -> void:
	var deck := ["1","2","3","4","5","6","7","8","9"]
	deck.shuffle()
	code = deck[0]+deck[1]+deck[2]
	stage = 0
	docs.clear()
	tapes.clear()
	restored = false
	answered = false
	save_progress()
	start_from_save()

func start_from_save() -> void:
	echo.reset()
	guide.story_target=""
	follow=""
	if not profile.valid(profile.checkpoint):
		to_menu()
		notify("Không tìm thấy mốc phù hợp.",3.)
		return
	var snap: Dictionary = profile.checkpoint
	stage = snap.stage
	guide.select_place(-1)
	tapes = snap.tapes.duplicate()
	docs = snap.docs.duplicate()
	code = snap.code
	restored = snap.get("restored",false)
	answered = snap.get("answered",false)==true
	showing_menu = false
	fade = 1.
	shock = 0.
	blink = 0.
	stress = 0.
	install_level(stage<2 or stage==8)
	var spawns := [
		[Vector3(-30.64,.073,139.57),-.042,.096],
		[Vector3(-22.16,.074,121.272),-.79,.009],
		[Vector3(.103,.059,19.457),.169,-.034],
		[Vector3(.017,.05,16.92),-.219,-.018],
		[Vector3(.09,.062,14.067),-.039,-.03],
		[Vector3(.134,.066,-9.39),.346,-.014],
		[Vector3(-.1,.06,-12.43),1.526,-.05],
		[Vector3(-6.8,.054,-15.41),-2.07,-.039],
		[Vector3(.113,1.601,23.067),PI,-.133]]
	var point: Array = spawns[stage]
	player.reset_at(point[0],point[1],point[2])
	world.sync(stage,tapes,true)
	if world.outdoor:world.campus.haunting.reset()
	enemy.awake = false
	enemy.hunting = false
	enemy.force_chase = false
	enemy.visible = false
	enemy.observed = false
	enemy.glimpse = 0.
	enemy.safe = 0.
	enemy.hurt = 0.
	enemy.bellow = 0.
	enemy.distance = 1000.
	enemy.seen_grace = 0.
	enemy.stress = 0.
	enemy.hurt = 0.
	enemy.phase(stage,player.position,true)
	scare_flags.clear()
	hint_time = 0.
	tutorial_time = 0.
	game_clock = 0.
	progress_clock = 0.
	save_clock = .0
	spawn_delay = .0
	objective_time = 7.6
	hidden_at = ""
	narration_time = .0
	set_mode("play")
	match stage:
		0:narrate("W A S D    Di chuyển          SHIFT    Chạy          E    Tương tác",6.4)
		1:narrate("Thẻ trực đã nhận. Sảnh A1 ở cuối hàng đèn.",4.4)
		2:narrate("A11.   Đồng hồ vẫn chỉ 02:17.",4.6)
		4:narrate("Tìm băng ở 102, 103 và 106.  R để chớp đèn, Ctrl để cúi.",5.3)
		7:narrate("Chạy về thang máy! Đừng dừng lại.",3.1)
		8:narrate("Qua sân rồi rẽ phải. Cổng vẫn còn mở!",4.9)

func progress(next: int) -> void:
	guide.select_place(-1)
	stage = next
	progress_clock = 0.
	hint_time = 0.
	objective_time = 7.6
	world.sync(stage,tapes)
	enemy.phase(stage,player.position)
	save_progress()

func switch_level(next: int) -> void:
	stage = next
	save_progress()
	ride.start(self,next)

func on_step(strength: float) -> void:
	if library:return
	audio.step(strength)
	if enemy and enemy.awake:
		enemy.mark_noise(player.position,15.2 if strength>.89 else (5.12 if strength>.4 else 1.63))

func caught() -> void:
	if mode!="play":return
	set_mode("catch")
	catching_time = .0
	player.hand.visible = false
	player.torch.visible = false
	player.spill.visible = false
	player.strobe.visible = false
	audio.play("scream",-6.7 if not settings.reduced else -12.6,.82,true)
	enemy.hunting = false
	enemy.visible = true
	enemy.hurt = 0
	var toward := player.position-Vector3(enemy.position)
	if toward.length_squared()>.001:enemy.rotation.y=atan2(toward.x,toward.z)
	menu_eye.current = true
	menu_eye.fov = 61.
	menu_eye.position = enemy.position+enemy.basis.z*.846+Vector3.UP*1.927
	menu_eye.look_at(enemy.position+Vector3.UP*2.016)
	var key := OmniLight3D.new()
	key.light_color = Color("f8b597")
	key.light_energy = .66
	key.omni_range = 2.67
	key.position = Vector3(.21,.13,-.093)
	key.name = "LastLight"
	menu_eye.add_child(key)
	stress = 1.
	shock = .93
	narration_time = 0.

func catching(dt: float) -> void:
	catching_time+=dt
	enemy.elapsed+=dt
	enemy.animate(dt)
	var k:=smoothstep(0.,.38,catching_time)
	var swing := 0. if settings.reduced else sin(catching_time*71.)*.015
	menu_eye.position = enemy.position+enemy.basis.z*(.846-.289*k)+Vector3.UP*(1.966+swing)
	menu_eye.look_at(enemy.position+Vector3.UP*2.021)
	menu_eye.rotation.z = -.072+swing*3.71
	if catching_time>.68:fade = minf(1.,fade+dt*3.5)
	if catching_time>1.36:
		if menu_eye.has_node("LastLight"):menu_eye.get_node("LastLight").queue_free()
		fade = .87
		shock = 0.
		stress = .0
		set_mode("death")

func reach_gate() -> void:
	var key := "called" if answered else ("returned" if restored else "absent")
	endings[key] = true
	profile.endings[key] = true
	profile.checkpoint={"unified":true,"stage":6,"docs":docs.duplicate(),"tapes":tapes.duplicate(),
		"code":code,"restored":false,"follow":key,"walk":remember_walk(player.position),"leg":0}
	var wrote := profile.flush()
	follow_shift(key,true)
	if wrote:save_clock=2.2
	else:notify("Không ghi được mốc ở cổng.",3.)

func usable(key: String) -> bool:
	if echo.step!="":return echo.step!="silence" and key==echo.target()
	if follow!="":return key=="library" and not profile.checkpoint.get("key_back",false)
	if key=="library":return false
	if key.begins_with("hide_"):return stage<7
	if key.begins_with("tape"):return not tapes.has(key) and stage<7
	if key.begins_with("evidence"):return stage<7
	match key:
		"guard":return stage==0 or stage==1
		"entrance":return stage<2
		"exit":return stage==8
		"register":return stage<7
		"notice":return stage<7
		"panel":return stage<=3
		"keypad":return stage<6
		"deck":return stage==6
		"lift":return true
	return false

func find_target() -> String:
	if player.hidden:return hidden_at
	var candidate := ""
	var best := -8.
	var eye := player.camera.global_position
	var dir := -player.camera.global_basis.z
	for key in world.interact:
		if not usable(key):continue
		var desc: Dictionary = world.interact[key]
		var vec: Vector3 = desc.p-eye
		var d := vec.length()
		if d>desc.radius:continue
		var dot := dir.dot(vec.normalized())
		var tolerance := .838 if d>1.48 else .619
		if key in ["exit","lift","entrance"]:tolerance = .519
		if key=="exit" and d<2.261:tolerance = -.99
		if dot<tolerance:continue
		var rating := dot-d*.194
		if rating>best:
			var target: Vector3 = desc.p
			if key!="window" and not world.clear_between(eye,target-vec.normalized()*.051):
				continue
			best = rating
			candidate = key
	return candidate

func prompt() -> String:
	if echo.step!="" and nearest!="":return echo.TASKS[echo.step][2]
	if nearest=="library":return "Vào thư viện"
	if nearest.begins_with("hide_"):return "Trốn vào tủ"
	if nearest=="guard" and stage==1:return "Đọc lại lời nhắn"
	if nearest.begins_with("evidence") and docs.has(nearest):return "Đọc lại hồ sơ"
	return Story.VERBS.get(nearest,"Kiểm tra")

func marker() -> Array:
	if not world or not player.camera.current:return []
	if follow!="" and guide.pin<0:
		if echo.step in ["watch","silence"] or nearest!="":return []
		if echo.step=="window":return project_marker(WINDOW,true)
		if echo.step=="" and player.position.distance_to(LIBRARY_DOOR)<6.:return project_marker(LIBRARY_DOOR,true)
	var location: Vector3=guide.destination(world,stage,tapes,player.position)
	if guide.current_target=="" or nearest==guide.current_target:return []
	return project_marker(location,location==guide.goal)

func project_marker(location: Vector3, final: bool) -> Array:
	var screen: Vector2 = player.camera.unproject_position(location)
	var eye_local := player.camera.to_local(location)
	if player.camera.is_position_behind(location):
		screen = get_viewport().get_visible_rect().size*Vector2(-.3 if eye_local.x<0 else 1.3,.5)
	return [screen,player.camera.global_position.distance_to(location),final]

func hide_in(key: String) -> void:
	if stage>=7:
		narrate("Không còn thời gian để trốn.",2.3)
		return
	if enemy.awake and enemy.hunting and enemy.observed and enemy.distance<2.66 and enemy.hurt<=0:
		narrate("Nó ở quá gần! Chớp đèn vào mặt nó.",2.54)
		return
	var slot: Dictionary = world.interact[key]
	last_position = player.position
	last_heading = player.rotation.y
	hidden_at = key
	player.hidden = true
	player.flashlight = false
	player.velocity = Vector3.ZERO
	player.position = Vector3(slot.p.x+signf(-slot.p.x)*.314,.011,slot.p.z)
	player.rotation.y = slot.yaw+PI
	player.hide_heading = player.rotation.y
	player.pitch = 0
	player.visual(0.,stress,true)
	enemy.seen_grace = minf(enemy.seen_grace,1.4)
	audio.play("slam",-14.,.82,true)
	blink = .99

func leave_hide() -> void:
	player.position = last_position
	player.rotation.y = last_heading
	player.pitch = 0.
	player.hidden = false
	player.velocity = Vector3.ZERO
	hidden_at = ""
	blink = .98
	audio.play("slam",-17.,1.13,true)
	if enemy.awake and enemy.distance<1.816:enemy.safe = .6

func read(key: String,back: String="play") -> void:
	note_key = key
	note_return = back
	if Story.TAPES.has(key):audio.reel(key)
	else:audio.play("page",-10.)
	set_mode("note")

func interact() -> void:
	if mode!="play":return
	if player.hidden:
		leave_hide()
		return
	var key := find_target()
	if key=="":
		return
	nearest = key
	if echo.step!="":
		echo.use(self)
		return
	if key=="library":
		set_mode("library")
		enter_library.call_deferred(profile.checkpoint.get("inside_before",false))
		return
	if key.begins_with("hide_"):
		hide_in(key)
		return
	if key.begins_with("evidence"):
		if not docs.has(key):
			docs[key] = true
			save_progress()
		read(key)
		return
	if key.begins_with("tape"):
		if stage<4:
			narrate("Đầu băng bị kẹt. Phải có điện mới nhả được băng.",3.44)
			return
		tapes[key] = code[Story.ORDER.find(key)]
		enemy.mark_noise(player.position,23.)
		if tapes.size()==3:
			progress(5)
		else:
			save_progress()
			world.sync(stage,tapes)
			progress_clock = 0.
		read(key)
		return
	match key:
		"guard":
			if stage==0:progress(1)
			audio.play("static",-11.6)
			read("guard")
		"entrance":
			if stage!=1:
				narrate("Máy quẹt thẻ đang chờ. Thẻ ở chốt bảo vệ gần cổng.",3.77)
			else:
				switch_level(2)
		"register":
			if stage==2:progress(3)
			read("register")
		"notice":read("notice")
		"panel":
			if stage==3:
				toggles=[false,true,false,true]
				audio.play("click")
				set_mode("switch")
			else:narrate("Mảnh giấy trên cầu dao ghi “xem bìa sổ phòng 101”.",3.81)
		"keypad":
			if stage==5:
				pin = ""
				set_mode("keypad")
			else:narrate("Khóa yêu cầu ba nhãn băng. Phòng phát thanh vẫn đóng.",3.84)
		"deck":
			audio.play("static",-9.,.84)
			set_mode("choice")
		"lift":
			if stage==7:switch_level(8)
			else:
				audio.play("wrong",-15.)
				narrate("Không có tín hiệu. Loa đang phát đè lên nút gọi tầng.",3.4)
		"exit":
			if stage==8:reach_gate()

func power() -> void:
	if toggles==[true,false,true,false]:
		audio.play("breaker",-4.7,.74,true)
		progress(4)
		world.blackout = .69
		read("power")
	else:
		audio.play("wrong",-12.1)
		notify("Sai vị trí. Kiểm tra lại thứ tự lẻ và chẵn.",2.8)

func pad(value: String) -> void:
	if value=="XÓA":
		pin = pin.left(maxi(0,pin.length()-1))
	elif value=="MỞ":
		if pin==code:
			audio.play("slam",-9.1,.613,true)
			progress(6)
			set_mode("play")
			narrate("Cửa phòng 107 đã mở.",2.7)
			enemy.mark_noise(player.position,21.)
		else:
			audio.play("wrong",-8.2)
			notify("Mã không đúng. Kiểm tra lại nhãn băng.",2.4)
			pin = ""
	elif pin.length()<3 and value.is_valid_int():
		pin+=value
		audio.play("key",-10.22)

func command(id: String) -> void:
	if library:
		library.action(id)
		return
	match id:
		"new":
			if can_continue:set_mode("confirm")
			else:new_game()
		"start":new_game()
		"continue","checkpoint":
			var key: String=profile.checkpoint.get("follow","")
			if key!="" and profile.checkpoint.get("library",false):
				follow=key
				stage=1
				code=profile.checkpoint.code
				tapes=profile.checkpoint.tapes.duplicate()
				docs=profile.checkpoint.docs.duplicate()
				guide.select_place(-1)
				showing_menu=false
				enter_library(true)
				return
			if key!="" and profile.checkpoint.get("key_back",false):resume_echo()
			elif key!="":follow_shift(key)
			else:start_from_save()
		"title":to_menu()
		"quit":shutdown()
		"credits":set_mode("credits")
		"help","settings":
			return_mode=mode
			set_mode(id)
		"resume":set_mode("play")
		"back":back_out()
		"journal":
			journal_return = mode
			set_mode("journal",game_docs_count())
		"campus":
			if world.outdoor:
				atlas_return=mode
				set_mode("atlas",guide.pin+1)
		"read":back_out()
		"power":power()
		"answer","erase","restore":
			answered = id=="answer"
			if id=="restore" and docs.size()!=3:return
			restored = id=="restore"
			progress(7)
			set_mode("play")
			player.energy=1.
			player.charge=1.
			audio.play("bell",-8.,.81,true)
			audio.play("three",-7.,.81,true)
			world.blackout = .53
			narrate("Loa thư viện vừa đáp bằng giọng mình. Chạy về thang máy!" if answered else "Chạy về thang máy ở đầu dãy! Đừng quay lại.",4.74)
		_:
			if id.begins_with("place_") and mode=="atlas":
				guide.select_place(int(id.trim_prefix("place_")))
				set_mode("play")
			elif id.begins_with("toggle"):
				var which := int(id.right(1))
				toggles[which] = not toggles[which]
				world.sync_breakers(toggles)
				audio.play("click",-5.5,.93)
			elif id.begins_with("pad"):pad(id.substr(3))
			elif id.begins_with("doc_"):read(id.substr(4),"journal")
			elif mode=="settings":change_option(id,1)

func resume_echo() -> void:
	end_relay()
	follow=profile.checkpoint.follow
	echo.restore(self)
	if echo.step not in echo.INDOOR:
		await follow_shift(follow)
		return
	showing_menu=false
	stage=6
	code=profile.checkpoint.code
	player.hand.visible=true
	tapes=profile.checkpoint.tapes.duplicate()
	docs=profile.checkpoint.docs.duplicate()
	install_level(false)
	world.sync(6,tapes,true)
	if world.props.has("tape102"):world.props.tape102.visible=echo.step=="tape102"
	enemy.awake=false
	enemy.visible=false
	enemy.hunting=false
	enemy.stress=0.
	guide.select_place(-1)
	var at_deck: bool=echo.step in ["silence","lift"]
	player.reset_at(Vector3(-7.04,.06,-15.57) if at_deck else Vector3(.103,.059,19.457),0.)
	player.camera.current=true
	fade=.82
	blink=0.
	stress=0.
	objective_time=8.
	set_mode("play")
	narrate("Đồng hồ ở A11 vẫn chỉ 02:17. Mình nghe tiếng mưa chạy ngược.",5.)

func game_docs_count() -> int:
	return docs.size()+tapes.size()

func back_out() -> void:
	match mode:
		"play":
			set_mode("pause")
		"pause":set_mode("play")
		"credits":set_mode("help")
		"help","settings":
			persist_preferences()
			set_mode(return_mode)
		"journal":set_mode(journal_return)
		"atlas":set_mode(atlas_return)
		"note":
			if Story.TAPES.has(note_key):audio.cassette.stop()
			audio.play("page",-15.,.93)
			set_mode(note_return)
			if note_return=="play":
				if note_key=="power":
					audio.play("bell",-11.,.847,true)
					narrate("R    Chớp đèn       CTRL    Cúi       E    Nấp trong tủ",4.27)
				elif note_key.begins_with("tape"):
					audio.play("static",-14.3,.925)
					world.blackout = .35
					narrate("Băng lưu trong sổ tay.   %d / 3"%tapes.size(),2.7)
				elif note_key=="guard":narrate("Theo hàng đèn giữa sân đến tòa A1.",4.1)
				elif note_key=="register":narrate("Đến phòng 104. Lẻ bật, chẵn tắt.",3.44)
				elif note_key.begins_with("evidence"):narrate("Hồ sơ đã lưu vào sổ tay.   %d / 3"%docs.size(),2.6)
		"switch":
			world.sync_breakers([false,true,false,true])
			set_mode("play")
		"choice","keypad":set_mode("play")
		"confirm":set_mode("title")
		"death":to_menu()

func _notification(what: int) -> void:
	if library:return
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and qa_mode=="" and mode=="play" and is_inside_tree():
		set_mode("pause")
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		shutdown()

func _input(event: InputEvent) -> void:
	if library:return
	if mode=="boot" or mode=="catch":return
	if mode=="transition":
		if ride.time>.49 and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_E,KEY_ESCAPE,KEY_ENTER,KEY_SPACE]:
			ride.skip=true
		return
	if event is InputEventMouseMotion:
		if mode=="play":
			if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or auto_walk:
				player.aim(event.screen_relative)
		else:interface.hover(event.position)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.physical_keycode if event.physical_keycode else event.keycode
		if key==KEY_F11:
			change_option("fullscreen",1)
			persist_preferences()
			return
		if key==KEY_F3:
			show_fps = not show_fps
			return
		if input_delay>0. and key!=KEY_ESCAPE:return
		if key==KEY_ESCAPE:
			back_out()
			return
		if mode=="play":
			match key:
				KEY_E:interact()
				KEY_H:
					guide.select_place(-1)
					objective_time=8.
					hint_time=8.
				KEY_TAB,KEY_J:command("journal")
				KEY_M:command("campus")
				KEY_F:
					if not player.hidden:
						player.flashlight=not player.flashlight
						audio.play("click",-8.,1.15 if player.flashlight else .81)
				KEY_R:flash()
			return
		if mode=="note" and key in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_TAB]:
			back_out()
			return
		if mode=="atlas" and key in [KEY_M,KEY_TAB,KEY_J]:
			back_out()
			return
		if mode=="journal" and key==KEY_M:
			command("campus")
			return
		if mode=="journal" and key in [KEY_J,KEY_TAB]:
			back_out()
			return
		if mode=="switch":
			if key>=KEY_1 and key<=KEY_4:
				command("toggle"+str(key-KEY_1))
				return
			if key in [KEY_ENTER,KEY_KP_ENTER]:
				power()
				return
		if mode=="keypad":
			if key>=KEY_0 and key<=KEY_9:
				pad(str(key-KEY_0))
				return
			if key>=KEY_KP_0 and key<=KEY_KP_9:
				pad(str(key-KEY_KP_0))
				return
			if key in [KEY_ENTER,KEY_KP_ENTER]:
				pad("MỞ")
				return
			if key in [KEY_BACKSPACE,KEY_DELETE]:
				pad("XÓA")
				return
		match key:
			KEY_ENTER,KEY_SPACE,KEY_KP_ENTER:interface.activate()
			KEY_UP,KEY_W:interface.advance(-3 if mode=="keypad" else -1)
			KEY_DOWN,KEY_S:interface.advance(3 if mode=="keypad" else 1)
			KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D:
				var dir := 1 if key in [KEY_RIGHT,KEY_D] else -1
				if mode=="settings" and interface.selection<interface.targets.size():
					change_option(interface.targets[interface.selection][1],dir)
				else:interface.advance(dir)
	if event is InputEventMouseButton and event.pressed and input_delay<=0.:
		if event.button_index==MOUSE_BUTTON_LEFT:
			if mode=="play":
				if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED and qa_mode=="":
					Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
				else:interact()
			elif mode=="settings":
				interface.option_click(event.position)
			else:interface.click(event.position)
		elif event.button_index==MOUSE_BUTTON_RIGHT:
			if mode=="play":flash()
			else:back_out()

func flash() -> void:
	if player.hidden:return
	if player.fire():
		audio.play("flash",-8.9)
		var hit: bool = enemy.stun(player.camera.global_position,-player.camera.global_basis.z)
		if hit:
			narrate("Nó khựng lại. Chạy đi!",1.93)
			audio.located("whisper",enemy.position+Vector3.UP*1.4,-7.,1.34,12.)
		else:
			enemy.mark_noise(player.position,17.1)
	elif not player.hidden:narrate("Đèn chớp đang nạp lại.",1.7)

func once(key: String) -> bool:
	if scare_flags.has(key):return false
	scare_flags[key] = true
	return true

func direct_events() -> void:
	if follow!="":
		crossing()
		return
	var p := player.position
	if world.outdoor and guide.pin>=0 and p.distance_to(guide.outdoor_goal(world,stage))<3.:
		notify("Đã đến "+world.campus.PLACES[guide.pin][0],2.4)
		guide.select_place(-1)
	if stage==0:
		if p.z<125.31 and once("gate"):
			audio.located("static",Vector3(-20.94,1.3,122),-4.6,.942,17.)
			narrate("Chiếc đài trong chốt bảo vệ vẫn mở.",3.14)
		if progress_clock>8.2 and once("hint"):narrate("Nhấn TAB để xem sơ đồ và gợi ý.",3.84)
	if stage==1 and absf(p.x)<14. and p.z>20.:
		if p.z<86. and once("figure"):
			enemy.apparate(Vector3(.381,.16,64.96),p,5.5)
			audio.located("three",Vector3(.44,.611,66.),-1.,.941,27.)
			narrate("Có người đang đứng giữa sân.",3.24)
		if p.z<70. and once("dark"):
			enemy.glimpse = .0
			world.blackout = .46
			audio.play("breaker",-10.3,.861)
		if p.z<42. and once("bell"):
			audio.located("bell",Vector3(0,5.6,23),-5.7,.73,39.)
			player.shake = .017
	if stage==2 and p.z<16.97 and once("notice"):
		audio.located("three",Vector3(-7,1.4,12.),-4.76,.831,19.)
	if stage==3 and p.z<12.23 and once("hall"):
		enemy.apparate(Vector3(.103,.015,-5.33),p,2.62)
		world.blackout=.44
		audio.located("slam",Vector3(.69,1.02,-2.1),-6.331,.83,24.)
		player.shake=.019
	if stage==4 and p.x<2.72 and once("hunt"):
		audio.located("whisper",p+Vector3(-1.42,1.4,3.517),-13.8,1.19)
	if stage in [4,5] and p.z< -8.5 and absf(p.x)<2.17 and once("wheelchair"):
		if world.wheelchair and world.wheelchair.position.x>4.:
			world.roll()
			audio.located("caster",Vector3(2.68,.53,-17.4),-7.4,.834,18.)
	if stage in [4,5] and world.roll_time>1.9 and once("wheel_stop"):
		audio.located("slam",Vector3(1.51,.73,-18.6),-9.7,1.26,17.)
		player.shake=.013
	if stage==7 and enemy.delay<=.04 and once("last"):
		audio.warning(enemy.position+Vector3.UP)
		player.shake=.016
	if stage==8:
		if p.z>30. and not enemy.awake:
			enemy.spawn(Vector3(.21,1.54,24.62),true)
			enemy.delay = 1.63
			world.blackout = .48
			audio.warning(enemy.position+Vector3.UP)
		if p.z>85. and absf(p.x)<14. and once("gate2"):narrate("Rẽ phải về phía cổng có đèn đỏ!",4.77)
		if p.z>=129.43 and p.x> -37.11 and p.x< -20.8:
			reach_gate()
	if follow=="" and progress_clock>44 and stage<7 and once("help"+str(stage)+str(tapes.size())):
		narrate("Mở sổ tay bằng TAB để xem gợi ý.",3.77)
	if p.y< -3.:
		start_from_save()

func _physics_process(dt: float) -> void:
	if mode!="play" or not world:return
	if auto_walk and not simulation_active:return
	game_clock+=dt
	progress_clock+=dt
	tutorial_time+=dt
	player.tick(dt,stress,true,auto_walk,qa_vector,qa_fast,qa_low)
	if world.outdoor and stage<2 and echo.step in ["","entrance","guard","watch"]:world.campus.haunting.tick(self,dt)
	direct_events()
	if mode!="play":return
	enemy.tick(dt,player,stage,tapes.size())
	if mode!="play":return
	stress = enemy.stress
	nearest = find_target()
	world.tick(dt,player.camera.global_position)
	narration_time = maxf(0.,narration_time-dt)
	hint_time = maxf(0.,hint_time-dt)
	objective_time = maxf(0.,objective_time-dt)
	save_clock = maxf(0.,save_clock-dt)
	fade = move_toward(fade,0.,dt*1.58)
	blink = move_toward(blink,0.,dt*2.84)

func _process(dt: float) -> void:
	if library:return
	if not interface.game:return
	input_delay = maxf(.0,input_delay-dt)
	toast_time = maxf(.0,toast_time-dt)
	shock = move_toward(shock,.0,dt*1.8)
	if showing_menu:
		menu_camera(dt)
	elif mode=="transition":
		ride.advance(self,dt)
	elif mode=="catch":catching(dt)
	if audio.rain:
		audio.tick(dt,stress,player.hidden,mode!="play",player.camera.global_position,mode=="play")
	interface.update_fx(dt)

func shutdown(status: int=0) -> void:
	if mode=="shutdown":return
	persist_preferences()
	mode = "shutdown"
	showing_menu = false
	fade = 1.
	audio.stop_all()
	await get_tree().create_timer(.15).timeout
	get_tree().quit(status)
