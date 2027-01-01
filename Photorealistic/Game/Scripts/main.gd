extends Node3D

const Director = preload("res://Scripts/director.gd")
var dialogue:=preload("res://Scripts/dialogue.gd").new()
var director := Director.new()
const StoryMemory = preload("res://Scripts/story_memory.gd")
const REST_DURATION := 8.88
const Level = preload("res://Scripts/world.gd")
const Hero = preload("res://Scripts/walker.gd")
const Caller = preload("res://Scripts/presence.gd")
const GUI = preload("res://Scripts/interface.gd")
const Mix = preload("res://Scripts/soundscape.gd")
const Case = preload("res://Scripts/case.gd")
const Profile = preload("res://Scripts/profile.gd")
const Guide = preload("res://Scripts/guide.gd")
const Film = preload("res://Shaders/film.gdshader")
const TOP := 12.75
const START := Vector3(20.26,.102,-307.392)

var profile := Profile.new()
var settings: Dictionary
var world
var guide := Guide.new()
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
var items := {}
var loops := 0
var last_outdoor := -1
var death_reason := ""
var can_continue := false
var showing_menu := false
var menu_eye := Camera3D.new()
var menu_time := 0.
var toast_time := 0.
var toast := ""
var narration_time := 0.
var narration := ""
var spoken_id := ""
var note_key := ""
var nearest := ""
var objective_time := 0.
var hint_time := 0.
var save_clock := 0.
var toggles := [false,false,false,false]
var stress := 0.
var shock := 0.
var fade := 1.
var blink := 0.
var catching_time := 0.
var game_clock := .0
var progress_clock := .0
var best_distance := INF
var last_goal := Vector3.INF
var stalled := 0.
var memory:=StoryMemory.new()
var scare_flags := {}
var reply_wait:=0.
var reply_cooldown:=0.
var pocket_time:=0.
var memory_dirty:=false
var input_delay := .0
var show_fps := false
var gpu_name := ""
var gpu_api := ""
var render_scale := 1.
var upscale := ""
var qa_mode := ""
var qa_path := ""
var auto_walk := false
var qa_vector := Vector2.ZERO
var qa_fast := false
var qa_low := false
var simulation_active := false
var pending_save := false
var cabin:=preload("res://Scripts/lift_cabin.gd").new()
var lift_time := 0.
var lift:=preload("res://Scripts/lift_state.gd").new()
var lift_floor := 0
var last_lift := -1
var chase_path: Array[Vector3] = []
var resting := 0.
var rest_from := Vector3.ZERO
var rest_yaw := 0.
var rest_pitch := 0.
var strike := 0.
var marker_timer := 0.
var next_mark := Vector3.ZERO
var held_hammer: Node3D
var hit_glass := false
var alarm_ring := 0.
var alarm_on := false
var phone_seen := false
var wake_time := 0.
var early_ghost_dir := Vector3.ZERO
const Ritual = preload("res://Scripts/ritual.gd")
var ritual: Ritual
var at_window:=false
var at_carbon:=false
var preview_scene:=-1

func _ready() -> void:
	get_tree().auto_accept_quit = false
	for arg in OS.get_cmdline_user_args():
		if arg=="--sau-cua-so":at_window=true
		if arg=="--lien-hai":at_carbon=true
		if arg=="--thu-f1":preview_scene=9
		if arg=="--thu-cong-f":preview_scene=11
		if arg=="--cuoc-goi-15":preview_scene=12
		if arg=="--nguoi-muon-phong":preview_scene=20
		if arg.begins_with("--qa="):qa_mode = arg.trim_prefix("--qa=")
		if arg.begins_with("--out="):qa_path = arg.trim_prefix("--out=")
	var headless := DisplayServer.get_name()=="headless"
	if headless and qa_mode.is_empty():
		qa_mode = "check"
	if preview_scene>=0 and qa_mode.is_empty():
		# A preview starts from its own checkpoint, never the current playthrough.
		profile.load_data(false)
		profile.location="user://thu-canh-%d.cfg"%preview_scene
		if preview_scene==20:
			profile.location="user://tai-d104-muon-phong.cfg"
			profile.read_file()
			if not profile.saved:
				profile.unlocked=15
				profile.court_unlocked=30
				var start_data:=profile.court_scene_start(19)
				start_data.merge({"answer":"quiet","found":7,"turns":1,"message":1,"given":true})
				profile.record(start_data)
				profile.saved=true
		elif preview_scene==12:
			# The chapter shortcut resumes a separate playthrough from the gate.
			# It must not pre-unlock later discoveries or replace a user's main save.
			profile.location="user://tai-d104-cuoc-goi-15.cfg"
			profile.read_file()
			if not profile.saved:
				profile.unlocked=15
				profile.court_unlocked=22
				profile.record(profile.court_scene_start(11))
				profile.saved=true
		else:
			profile.unlocked=15
			profile.court_unlocked=22
			profile.checkpoint=profile.court_scene_start(preview_scene)
			profile.saved=true
	elif (at_window or at_carbon) and qa_mode.is_empty():
		# Inherit user's graphics/audio/accessibility settings from main profile first!
		profile.load_data(false)
		var main_settings:=profile.settings.duplicate()
		profile.location="user://tai-d104-lien-hai.cfg" if at_carbon else "user://tai-d104-san.cfg"
		profile.read_file()
		if not FileAccess.file_exists(profile.location):
			profile.settings=main_settings
		if not profile.saved or profile.checkpoint.stage!=15:
			profile.unlocked=15
			if at_carbon:
				profile.court_unlocked=11
				profile.record(profile.court_scene_start(4))
			else:profile.record(profile.scene_start(15))
	else:profile.load_data(not qa_mode.is_empty())
	settings = profile.settings
	can_continue = profile.saved
	add_child(player)
	player.setup()
	add_child(menu_eye)
	menu_eye.current = true
	menu_eye.fov = 67.
	menu_eye.far = 154.
	add_child(audio)
	audio.silent = qa_mode not in ["","soundcheck","sample"]
	audio.init()
	player.step.connect(on_step)
	player.breathe.connect(func():audio.effort("breath",lerpf(-3.,-11.,player.energy/.53)))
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
	if headless:
		gpu_name = "Không kết xuất hình ảnh"
	else:
		gpu_name = RenderingServer.get_video_adapter_name()
		gpu_api = RenderingServer.get_current_rendering_driver_name().to_upper()
		print("Graphics: ",gpu_name," • ",gpu_api," • ",RenderingServer.get_current_rendering_method())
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
	world=Level.new()
	add_child(world)
	world.prepare(settings.detail,settings.brightness,settings.reduced)
	world.add_child(cabin)
	cabin.install(world)
	guide.start(world)
	audio.install(world)
	enemy=Caller.new()
	world.add_child(enemy)
	enemy.install(world)
	apply_difficulty()
	player.camera.far=205.
	held_hammer=Node3D.new()
	player.camera.add_child(held_hammer)
	held_hammer.visible=false
	var hands:=preload("res://Models/Carbon.glb").instantiate()
	var grip:MeshInstance3D=hands.get_node("TaiGrip")
	grip.owner=null
	grip.reparent(held_hammer,false)
	hands.free()
	grip.position=Vector3(.042,-.158,.063)
	grip.rotation=Vector3(.06,PI-.27,-1.57)
	grip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var add_part := func(r_top: float, r_bot: float, h_len: float, pos: Vector3, rot: Vector3, mat_name: String):
		var cyl := CylinderMesh.new()
		cyl.top_radius = r_top
		cyl.bottom_radius = r_bot
		cyl.height = h_len
		cyl.radial_segments = 24
		cyl.rings = 1
		cyl.material = world.paint.material(mat_name)
		var mi := MeshInstance3D.new()
		mi.mesh = cyl
		mi.position = pos
		mi.rotation = rot
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		held_hammer.add_child(mi)
	add_part.call(.016,.019,.308,Vector3(0,-.074,0),Vector3.ZERO,"redink")
	for i in 7:
		add_part.call(.0215,.0215,.012,Vector3(0,-.216+i*.019,0),Vector3.ZERO,"rubber")
	add_part.call(.022,.022,.014,Vector3(0,-.234,0),Vector3.ZERO,"chrome")
	add_part.call(.023,.019,.034,Vector3(0,.068,0),Vector3.ZERO,"chrome")
	add_part.call(.026,.026,.168,Vector3(0,.092,0),Vector3(PI*.5,0,0),"redink")
	for k in [-1,1]:
		add_part.call(.0015,.024,.058,Vector3(0,.092,k*.112),Vector3(k*PI*.5,0,0),"chrome")
	to_menu()
	if profile.recovered:notify("Đã khôi phục mốc từ bản dự phòng.",4.)
	if (at_window or at_carbon or preview_scene>=0) and qa_mode.is_empty():start_from_save()
	if qa_mode.begins_with("tai"):
		var test=load("res://Scripts/check.gd").new()
		add_child(test)
		test.run(self,qa_mode,qa_path)

func apply_difficulty() -> void:
	if enemy:
		enemy.speed_scalar = [.73,1.,1.173][int(settings.difficulty)]
		enemy.soft_mode = settings.reduced

func apply_options() -> void:
	player.sense = settings.sense
	player.reduced = settings.reduced
	player.preference = settings.detail
	audio.volume(settings.volume,settings.reduced,settings.voice)
	apply_difficulty()
	if world:
		world.set_quality(settings.detail,settings.brightness,settings.reduced)
	if qa_mode=="":
		var desired := DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode()!=desired:
			DisplayServer.window_set_mode(desired)
	var viewport := get_viewport()
	var forward := RenderingServer.get_current_rendering_method()=="forward_plus" and not gpu_api.is_empty()
	render_scale = [.72,.86,1.][settings.detail]
	var fsr := forward and render_scale<1.
	viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if fsr else Viewport.SCALING_3D_MODE_BILINEAR
	viewport.scaling_3d_scale = render_scale
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if settings.detail<2 or not forward else Viewport.SCREEN_SPACE_AA_DISABLED
	if forward:
		viewport.use_taa = settings.detail==2
		if fsr:viewport.fsr_sharpness = .56
	upscale = "FSR" if fsr else ("TAA" if forward else "FXAA")

func render_info() -> String:
	return "%s   ·   %s   ·   %d%%"%[gpu_api,upscale,roundi(render_scale*100.)]

func change_option(id: String,delta: int) -> void:
	match id:
		"sound":
			command("sound")
			return
		"quality":settings.detail = posmod(settings.detail+delta,3)
		"brightness":settings.brightness = clampf(snappedf(settings.brightness+.05*delta,.05),.65,1.75)
		"volume":settings.volume = clampi(settings.volume+delta*5,0,100)
		"voice":settings.voice = clampi(settings.voice+delta*5,0,100)
		"subtitles":settings.subtitles = not settings.subtitles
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

func remember_walk(p: Vector3) -> Array:
	# Centimetres survive the text save round-trip even on a diagonal route.
	return [roundi(p.x*100.),roundi((p.y+.04)*100.),roundi(p.z*100.)]

func ui_sound() -> void:
	audio.play("click",-20.1,1.38)

func notify(message: String, seconds: float=2.5) -> void:
	toast = message
	toast_time = seconds

func narrate(message: String,seconds: float=4.6) -> void:
	narration = message
	narration_time = seconds

func set_mode(next: String,index: int=0) -> void:
	mode = next
	if next in ["title","catch","death"]:
		dialogue.cancel(self)
	if next!="note":audio.recall.stop()
	var live_page:=next=="note" and note_return=="play" and note_key in ["register","plea","wakeup","pen"]
	audio.pause_speech(next not in ["play","wake","lift"] and not live_page)
	interface.focus(index)
	input_delay = .078
	toast_time = 0.
	if qa_mode=="":
		var ritual_menu:=ritual!=null and next=="play" and ritual.wants_cursor()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if (next in ["play","catch","lift"] and not ritual_menu) else Input.MOUSE_MODE_VISIBLE
	if next=="play":
		if director.inspect_time>0.:menu_eye.current=true
		else:player.camera.current=true
		nearest = ""
		save_clock = maxf(save_clock,0)
	if next!="play" and next!="catch":
		player.running = false
		qa_vector = Vector2.ZERO

func menu_camera(dt: float) -> void:
	menu_time+=dt
	var x:=0. if settings.reduced else .177*sin(menu_time*.26)
	menu_eye.position=Vector3(35.72+x,TOP+1.582,-10.26)
	menu_eye.look_at(Vector3(27.343,TOP+1.231,-15.072))
	world.tick(dt,menu_eye.position)

func to_menu() -> void:
	profile.replay={}
	persist_preferences()
	showing_menu=true
	menu_time=0.
	menu_eye.current=true
	menu_eye.fov=67.
	can_continue=profile.saved
	player.hand.hide()
	player.torch.hide()
	player.spill.hide()
	player.strobe.hide()
	held_hammer.hide()
	offstage()
	world.set_progress(4,{"coat":true,"torch":true})
	world.move_lift(-1,0.)
	world.blackout=0.
	fade=.18
	stress=0.
	shock=0.
	narration_time=0.
	save_clock=0.
	set_mode("title")
	menu_camera(0.)

func offstage() -> void:
	if ritual:
		ritual.release()
		ritual=null
	if cabin.visible:
		cabin.leave(menu_eye)
		director.exit_lift(self)
		audio.freeze_car(false)
	lift.restore(0)
	audio.reset_scene()
	dialogue=preload("res://Scripts/dialogue.gd").new()
	world.reset_apparitions()
	director=Director.new()
	spoken_id=""
	reply_wait=0.
	reply_cooldown=0.
	pocket_time=0.
	player.pocket_reach=0.
	memory_dirty=false
	enemy.visible=false
	enemy.awake=false
	enemy.hunting=false
	enemy.force_chase=false
	enemy.glimpse=0.
	enemy.hurt=0.
	enemy.stress=0.
	enemy.velocity=Vector3.ZERO
	enemy.scale=Vector3.ONE
	chase_path.clear()
	resting=0.
	# Crossing is restored from the evidence ledger.
	early_ghost_dir=Vector3.ZERO
	strike=0.
	held_hammer.hide()
	hit_glass=false
	alarm_on=false
	wake_time=0.
	audio.motor.stop()

func new_game() -> void:
	offstage()
	stage=0
	memory=StoryMemory.new()
	items.clear()
	loops=0
	last_outdoor=-1
	showing_menu=false
	player.reset_at(START,1.58,-.371)
	player.camera.current=true
	player.flashlight=false
	player.visual(0.,0.,false)
	world.door_amount=0.
	world.blackout=0.
	world.set_progress(stage,items)
	world.tick(.017,player.camera.global_position)
	guide.reset(player.position)
	scare_flags.clear()
	guide.select_place(-1)
	hint_time=0.
	objective_time=7.
	reset_guidance()
	stress=0.
	blink=0.
	shock=0.
	narration_time=0.
	nearest=""
	marker_timer=0.
	alarm_on=true
	phone_seen=false
	next_mark=guide.aim(self)
	fade=1.
	wake_time=0.
	alarm_ring=.15
	menu_eye.current=true
	menu_eye.fov=68.
	menu_eye.position=Vector3(18.38,2.24,-307.75)
	menu_eye.look_at(Vector3(21.5,2.85,-304.4))
	audio.is_outside=false
	audio.play("static",-28.,1.8)
	save_progress()
	set_mode("wake")

# Record one-shot cues immediately, without moving the safe respawn position.
func save_memory() -> void:
	var current:=profile.active()
	if current.is_empty():return
	current.memory=memory.snapshot(alarm_on,phone_seen)
	memory_dirty=false
	if profile.replay.is_empty() and not profile.flush():notify("Chưa lưu được mốc.",3.)

func save_progress() -> void:
	memory_dirty=false
	# Never resume in mid-fall, in the lift animation or in the middle of a jump scare.
	var at:=remember_walk(player.position)
	at.append(roundi(wrapf(player.rotation.y,-PI,PI)*1000.))
	at.append(roundi(player.pitch*1000.))
	var next_save:={"schema":1,"stage":stage,"items":items.duplicate(),"at":at,"loops":loops,"memory":memory.snapshot(alarm_on,phone_seen)}
	if ritual and ritual.mark>0:
		next_save.court=ritual.mark
		if ritual.mark>=12:next_save.kept=ritual.kept
		if ritual.carbon and ritual.mark>=13:next_save.knocks=ritual.carbon.intervals.duplicate()
		if ritual.mark>=Profile.CALL_START:
			next_save.at=Profile.call_anchor(ritual.mark)
			ritual.carbon.relay.calling.write_memory(next_save)
	if profile.record(next_save):
		can_continue=true
		save_clock=1.71
	else:notify("Không thể lưu mốc. Kiểm tra dung lượng ổ đĩa.",4.)

func start_from_save() -> void:
	var c:=profile.active()
	if not profile.valid(c):
		notify("Mốc không đọc được.",4.)
		return
	offstage()
	showing_menu=false
	stage=c.stage
	items=c.items.duplicate()
	loops=c.loops
	lift.restore(loops)
	var a: Array=c.at
	var p:=Vector3(a[0],a[1],a[2])/100.
	player.reset_at(p,a[3]*.001,a[4]*.001)
	player.flashlight=items.has("torch")
	player.visual(0.,0.,player.flashlight)
	guide.reset(p)
	memory.restore(c,p)
	memory.recover(stage)
	world.restore_traces(memory.seen)
	last_outdoor=guide.street_stop
	scare_flags.clear()
	narration_time=0.
	reset_guidance()
	objective_time=7.
	hint_time=0.
	marker_timer=0.
	blink=0.
	shock=0.
	fade=.4
	stress=0.
	world.set_progress(stage,items)
	world.door_amount=1. if stage>=2 else 0.
	world.blackout=0.
	world.move_lift(-1,0.)
	set_mode("play")
	alarm_on=stage==0 and c.get("memory",{}).get("alarm",items.is_empty())
	phone_seen=stage>0 or c.get("memory",{}).get("phone",false)
	next_mark=guide.aim(self)
	if stage==15:begin_court(c.get("court",0))
	if stage in [13,14]:pursue(true)
	if stage==5 and memory.answers==0 and in_class():reply_wait=.84

func begin_court(checkpoint:int) -> void:
	ritual=Ritual.new()
	world.add_child(ritual)
	ritual.setup(self,checkpoint)

func progress(next: int) -> void:
	stage=next
	reset_guidance()
	objective_time=7.4
	hint_time=0.
	marker_timer=0.
	nearest=""
	world.set_progress(stage,items)
	guide.select_place(-1)
	save_progress()

func on_step(strength: float) -> void:
	audio.step(strength)
	if ritual:
		ritual.step()
		return
	director.footfall(self,strength)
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
	audio.play("scream",-16. if not settings.reduced else -21.,.82,true)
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
	if not ritual:say("run")

func catching(dt: float) -> void:
	dialogue.tick(self,dt)
	catching_time+=dt
	enemy.elapsed+=dt
	enemy.animate(dt)
	var k:=smoothstep(0.,.38,catching_time)
	var swing := 0. if settings.reduced else sin(catching_time*71.)*.015
	menu_eye.position = enemy.position+enemy.basis.z*(.846-.289*k)+Vector3.UP*(1.966+swing)
	menu_eye.look_at(enemy.position+Vector3.UP*2.021)
	menu_eye.rotation.z = -.072+swing*3.71
	if catching_time>.68:fade = minf(1.,fade+dt*3.5)
	if catching_time>1.36 and narration_time<=0.:
		if menu_eye.has_node("LastLight"):menu_eye.get_node("LastLight").queue_free()
		fade = .87
		shock = 0.
		stress = .0
		set_mode("death")

func goal_text() -> String:
	if ritual:return ritual.goal_text()
	if stage==5 and not memory.linked():
		return "Nãy ai vừa trả lời?" if memory.seen.has("papers") else "Cả lớp đi thi hết sao?"
	if stage==6 and not memory.seen.has("crossing"):
		return "Cái áo vừa động đậy…" if memory.seen.has("search") else "Còn ai trong lớp không?"
	if stage==12 and loops<2:return "Thử xuống tầng trệt"
	if stage==6:
		if memory.diagram_read:return "Cấp điện cho hai mạch đèn"
		if memory.panel_read:return "Tìm sơ đồ dây ngoài cửa 401"
	if stage==0:
		if alarm_on:return "Tắt đồng hồ báo thức trên bàn"
		if not phone_seen:return "Xem điện thoại trên bàn"
		if items.has("torch"):return "Lấy áo mưa bên cửa"
		if items.has("coat"):return "Lấy đèn pin trên bàn"
	if stage==2:
		if player.position.z> -35:return "Vào sảnh A4 – A5 phía sân bóng"
		if player.position.z> -121:return "Đi qua nhà vòm đến A5"
		if player.position.z> -215:return "Đi men theo bên hông thư viện"
		if player.position.z> -266:return "Đi qua sân B về phía thư viện"
	if stage==8 and player.position.y<1.61:return "Quay lại chiếu nghỉ thang bộ A5"
	if stage==8 and player.position.y<4.62:return "Kiểm tra ánh sáng trên chiếu nghỉ"
	return Case.TASKS[stage]

func goal_tip() -> String:
	if ritual:return ritual.tip()
	if stage==5 and not memory.linked():
		return "Mở lại sổ ở bàn cô hoặc trong sổ tay khi còn ở lớp. Đối chiếu với xấp bài." if memory.seen.has("papers") else "Cạnh cuốn sổ còn một xấp bài kẹp dưới tờ bàn giao."
	if stage==6 and not memory.seen.has("crossing"):
		return "Soi lại chiếc áo trên ghế cạnh cửa sổ. Hình như phía sau có người."
	if stage==12 and loops<2:return "Gọi lại thang máy. Vào cabin và nhấn phím 1."
	if stage==6:
		if memory.diagram_read:return "Đối chiếu ký hiệu trên phiếu với đường dây ở sơ đồ. Chỉ bật hai mạch đèn."
		if memory.panel_read:return "Sơ đồ treo trên cột giữa hai cửa lớp 401, phía hành lang."
	if stage==0 and phone_seen and items.has("coat"):return "Đèn pin nằm cạnh điện thoại trên bàn học."
	if stage==0 and alarm_on:return "Nhìn đồng hồ cạnh laptop. Nhấn E để tắt chuông."
	if stage==0 and not phone_seen:return "Màn hình điện thoại còn sáng. Nhấn E để xem."
	if stage==0 and items.has("torch"):return "Áo mưa vàng treo cạnh giường tầng, bên trái cửa."
	if stage==8 and player.position.y<1.61:return "Mình vừa đi ngang cái gì sáng lên thì phải. Lên lại nửa tầng xem thử."
	if stage==14 and player.position.z< -9.:return "Đến sát cửa sổ phía trước và nhấn E để đập kính."
	return Case.HINTS[stage]

func location_title() -> String:
	var p:=player.position
	if ritual and ritual.carbon and ritual.carbon.relay.active:return ritual.carbon.relay.location()
	if ritual and p.y<1.:return "SÂN MÁI VÒM" if p.z<=-37. else "SÂN SAU A5"
	if stage<2:return "D1-104     22:00"
	if p.z< -28. or p.x>62.49 or p.x<17.5 or p.z>17.:
		if p.z<= -276.:return "KÝ TÚC XÁ KHU D"
		if p.z< -207. and p.z> -276. and p.x> -12. and p.x<32.:return "SÂN TRONG KHU B"
		if p.z< -105. and p.z>= -207. and p.x>8. and p.x<42.:return "BÊN THƯ VIỆN"
		if p.z< -27. and p.z>= -105. and p.x>18. and p.x<68.:return "NHÀ VÒM"
		if p.z>= -28. and p.x>14. and p.x<86. and p.z<24.:return "SẢNH A4 – A5"
		return world.campus.PLACES[world.campus.nearest(Vector2(p.x,p.z))][0].to_upper()
	if stage>=4 and p.y>12. and p.z< -8.1 and p.x<36.6:return "PHÒNG A5-401"
	if p.z< -8.21 and p.x>53.67:return "THANG BỘ A5"
	if p.x<21. and p.z> -5.05:return "THANG MÁY A1"
	return "TẦNG %d KHU A"%clampi(roundi(p.y/4.25)+1,1,4)

func target_key() -> String:
	if stage==5 and not memory.linked():return "register" if memory.seen.has("papers") else "papers"
	if stage==6 and not memory.seen.has("crossing"):return "search"
	if stage==12 and loops<2:return "repeat"
	if stage==6 and memory.panel_read and not memory.diagram_read:return "diagram"
	if stage==0:
		if alarm_on:return "alarm"
		if not phone_seen:return "phone"
		if items.has("torch"):return "coat"
	return Case.KEYS[stage]

func project_marker(location: Vector3, final: bool) -> Array:
	var screen: Vector2 = player.camera.unproject_position(location)
	var eye_local := player.camera.to_local(location)
	if player.camera.is_position_behind(location):
		screen = get_viewport().get_visible_rect().size*Vector2(-.3 if eye_local.x<0 else 1.3,.5)
	return [screen,player.camera.global_position.distance_to(location),final]

func reset_guidance() -> void:
	progress_clock=0.
	best_distance=INF
	last_goal=Vector3.INF
	stalled=0.

func track_guidance(dt: float) -> void:
	# An outdoor waypoint or a flight of stairs is progress, even on a long walk.
	var goal:=guide.goal
	if stage in [3,8,9] and player.position.x>53. and player.position.z< -8.:
		goal=guide.stair_marks[guide.next_step]
	var d:=player.position.distance_to(goal)
	if goal!=last_goal or d<best_distance-1.:
		last_goal=goal
		best_distance=d
		stalled=0.
	else:stalled+=dt

func marker() -> Array:
	if stage==15 or (nearest!="" and nearest==target_key()) or not player.camera.current:return []
	return project_marker(next_mark,next_mark.is_equal_approx(guide.goal))

func usable(key: String) -> bool:
	if key=="class":return false
	if key=="papers":return stage==5 and in_class() and reply_wait<=0. and reply_cooldown<=0. and not memory.seen.has("papers")
	if key=="search":return stage==6 and in_class() and not memory.seen.has("search")
	if key=="register":return stage in [4,5,6,7] and in_class() and reply_cooldown<=0. and reply_wait<=0.
	if key in ["pen","clock"] and (reply_wait>0. or reply_cooldown>0.):return false
	if key=="heel":return stage==9 and not memory.seen.has("heel") and absf(player.position.y-2.125)<.55 and player.position.z< -13.5
	if key=="diagram":return stage==6 and player.position.z> -8.05
	if key=="switch":return stage==6 and memory.seen.has("crossing") and player.position.z> -8.05
	if key=="locked_402":return stage in [4,5,6,7,8,12]
	if key=="locked_tech":return stage in [3,9,10,11]
	if key=="schedule":return stage in [0,1] and not alarm_on
	if key=="alarm":return stage==0 and alarm_on
	if key=="phone":return stage in [0,1] and not alarm_on
	if stage==0:return not alarm_on and phone_seen and ((key=="coat" and not items.has("coat")) or (key=="bag" and not items.has("torch")))
	if stage==12:return key=="repeat" or (key=="stop" and loops>=2)
	return key==target_key()

func find_target() -> String:
	if stage<2 and world.looking_at_print(player.camera):return ""
	var best: float=-INF
	var chosen:=""
	var eye:=player.camera.global_position
	for key in world.interact:
		if not usable(key):continue
		var slot: Dictionary=world.interact[key]
		var delta: Vector3=slot.p-eye
		if delta.length()>slot.radius:continue
		var dot:=(-player.camera.global_basis.z).dot(delta.normalized())
		var need:=.57 if stage in [0,1,5,8,13,14] else .712
		if dot<need and (delta.length()>1.51 or dot<.219):continue
		if key=="pen" and not in_class():continue
		if key=="clock" and player.position.z> -8.361:continue
		if key=="broken" and absf(player.position.y-2.125)>.705:continue
		if key=="heel" and dot<.944:continue
		if key=="stop" and player.position.z> -6.13:continue
		var score:=dot-delta.length()*.18+(.16 if key==target_key() and dot>.87 else 0.)
		if score>best:
			best=score
			chosen=key
	return chosen

func prompt() -> String:
	return Case.ACTION.get(nearest,"")

func read(key: String,back: String="play") -> void:
	note_key=key
	note_return=back
	set_mode("note")
	if key not in ["alarm","wakeup","plea","pen"]:audio.play("page",-11.,.87)
	if back=="journal":
		if key=="plea" and not audio.silent:audio.recall.play()
		return
	if key=="wakeup" and not phone_seen:
		director.phone_queue=["missed"]
	elif key=="pen":
		audio.play("pen_drop",-13.,.73)
		say("ink")
		input_delay=.32
	elif key=="plea":
		say("plea")

func interact() -> void:
	if mode=="play" and ritual:
		ritual.use()
		return
	if mode!="play" or resting>0 or strike>0 or director.inspect_time>0.:return
	var key:=find_target()
	if key=="":
		if stage==15:hint_time=4.
		elif settings.assist and reply_wait<=0. and reply_cooldown<=0.:hint_time=maxf(hint_time,2.3)
		return
	match key:
		"alarm":
			alarm_on=false
			audio.stop_alarm()
			audio.play("click",-8.,1.25)
			save_progress()
			say("alarm")
			objective_time=7.
			marker_timer=0.
		"phone":
			read("wakeup")
			input_delay=.14 if phone_seen else .9
		"schedule":
			read("schedule")
		"locked_402":
			audio.play("click",-7.,.62,true)
			audio.play("knock",-14.,1.35,true)
			say("room")
		"locked_tech":
			audio.play("click",-7.,.58,true)
			say("locked")
		"bag","coat":
			items["torch" if key=="bag" else "coat"]=true
			audio.play("key",-12.,1.19 if key=="bag" else .667)
			if key=="bag":player.flashlight=true
			progress(1 if items.size()==2 else 0)
		"exit":
			audio.play("sliding_door",-13.,1.51,true)
			progress(2)
			director.phone_queue.append("exit")
		"papers":
			story_once("papers")
			save_memory()
			marker_timer=0.
			objective_time=6.
			read("papers")
		"search":
			story_once("search")
			save_memory()
			notify("Dưới bàn trống trơn. Khoan…",2.)
			director.plea_wait=maxf(.47,director.plea_wait)
		"register":
			if stage==4:progress(5)
			read("register")
		"pen":
			read("pen")
		"diagram":
			memory.diagram_read=true
			save_progress()
			marker_timer=0.
			read("diagram")
		"switch":
			if not memory.panel_read:
				memory.panel_read=true
				save_progress()
				marker_timer=0.
			toggles=[false,false,false,false]
			set_mode("switch")
		"clock":
			progress(8)
			director.inspect_time=2.65
			director.inspect_clock(self,0.)
			say("clock")
			audio.play("click",-10.,.53,true)
		"broken":
			items.broken=true
			progress(9)
			read("broken")
		"heel":
			if story_once("heel"):
				director.inspect_time=2.72
				director.inspect_heel(self,0.)
				save_memory()
		"guard":
			progress(10)
			audio.located("knock",Vector3(19.66,1.35,-1.25),-8.1,.711)
			say("guard")
		"blocked":
			progress(11)
			audio.play("slam",-6.,.627,true)
			player.shake=.018
			say("blocked")
		"lift","repeat":begin_lift()
		"stop":
			resting=REST_DURATION
			rest_from=player.position
			rest_yaw=player.rotation.y
			rest_pitch=player.pitch
			audio.effort("sigh",-5.)
		"hammer":
			items.hammer=true
			audio.play("key",-5.,.686,true)
			progress(14)
			audio.located("thunder",world.interact.window.p,-5.,.81,27.)
		"window":
			strike=.87
			hit_glass=false
			enemy.hurt=1.2
			audio.effort("exertion",-2.)

func power() -> void:
	if not memory.diagram_read:
		notify("Phải xem sơ đồ ngoài cửa 401 đã.",3.)
		return
	if toggles==[true,false,true,false]:
		set_mode("play")
		progress(7)
		world.blackout=.61
		audio.play("breaker",-5.,.707,true)
		audio.located("click",world.wall_clock.position,-14.,.84)
	else:
		var first:=story_once("trip")
		toggles.fill(false)
		set_mode("play")
		audio.play("wrong",-9.,.69,true)
		world.blackout=1.55
		audio.located("heel",player.position+player.camera.global_basis.z*(4.6 if first else 1.4),-6. if first else -2.,.78,16.)
		notify("Tối thui… Cầu dao tự ngắt rồi." if first else "Có tiếng giày ngay sau lưng.",2.8)
		save_memory()

func command(id: String) -> void:
	match id:
		"new":
			if can_continue:set_mode("confirm")
			else:new_game()
		"start":replay_from(0)
		"continue":
			profile.replay={}
			start_from_save()
		"checkpoint":start_from_save()
		"chapters":
			return_mode=mode
			set_mode("chapters",maxi(0,profile.scene_index(profile.active())))
		"title":to_menu()
		"quit":shutdown()
		"credits":set_mode("credits")
		"help","settings":
			return_mode=mode
			set_mode(id)
		"sound":
			if mode=="settings":set_mode("sound")
		"resume":resume_game()
		"back":back_out()
		"journal":
			journal_return=mode
			set_mode("journal")
		"campus":
			atlas_return=mode
			set_mode("atlas")
		"read":back_out()
		"power":power()
		"papers","fall_note","ritual_note","copy_note":read(id,"journal")
		"register","plea","pen","broken","schedule","diagram","clock_note":read(id,"journal")
		"find_diagram":back_out()
		"retry_chase":
			if stage==15:
				player.reset_at(Vector3(23.63,TOP+.064,-6.559),-PI/2)
				items.erase("hammer")
				set_mode("play")
				progress(13)
				pursue(true)
		_:
			if mode=="chapters" and id.begins_with("scene_"):
				replay_from(int(id.trim_prefix("scene_")))
			elif id.begins_with("toggle"):
				var i:=int(id.trim_prefix("toggle"))
				toggles[i]=not toggles[i]
				audio.play("click",-10.,1.31 if toggles[i] else .847)
			elif id.begins_with("item_"):
				interface.selected_item=id.trim_prefix("item_")
				ui_sound()
			elif mode in ["settings","sound"]:change_option(id,1)

func replay_from(step: int) -> void:
	var c:Dictionary=profile.scene_start(step) if step<Profile.STARTS.size() else profile.court_scene_start(step-Profile.STARTS.size())
	if not profile.valid(c):return
	profile.replay=c
	if step==0:new_game()
	else:start_from_save()

func say(id: String, origin: Variant=null) -> void:
	dialogue.request(self,id,origin)

func in_class() -> bool:
	var p:=player.position
	return p.y>12. and p.x>23.55 and p.x<36.382 and p.z< -8.41

func close_register() -> void:
	if stage not in [5,6,7] or not in_class():return
	if note_return=="journal" and journal_return!="play":return
	# Re-reading from the desk or the notebook counts. Away from 401 it is just a copy.
	if reply_wait>0. or reply_cooldown>0.:return
	if memory.answers==1 and not memory.seen.has("papers"):return
	if memory.answers>=2:
		if not memory.seen.has("scrape") and director.scrape_wait<=0.:
			set_mode("play")
			director.scrape_wait=1.9
		return
	set_mode("play")
	var remaining:=narration_time
	reply_wait=remaining+(.83 if memory.answers==0 else 1.08)

func answer_roll(dt: float) -> void:
	reply_cooldown=maxf(0.,reply_cooldown-dt)
	if reply_wait<=0.:return
	reply_wait-=dt
	if reply_wait>0. or not in_class():return
	director.quiet=.71
	var close:=memory.answers==1
	var far_seat:=Vector3(35.11,TOP+1.28,-16.45)
	var ear:=player.camera.global_position
	var source:=ear.direction_to(far_seat)*2.05+ear if close else far_seat
	say("near" if close else "far",source)
	memory.answers+=1
	marker_timer=0.
	objective_time=6.
	if close:director.scrape_wait=2.1
	reply_cooldown=maxf(1.36,narration_time-.2)
	save_memory()

func pocket_pen() -> void:
	if items.has("pen"):return
	items.pen=true
	progress(6)
	interface.selected_item="pen"
	audio.play("page",-18.,.68)
	read("plea")

func back_out() -> void:
	match mode:
		"note":
			if note_key=="pen" and note_return=="play":
				if input_delay<=0.:pocket_pen()
				return
			if note_key=="wakeup" and input_delay>0.:return
			set_mode(note_return)
			if note_key=="register":close_register()
			if note_return=="play":
				match note_key:
					"wakeup":
						if not phone_seen:
							phone_seen=true
							save_progress()
							director.phone_queue.append("exam")
						objective_time=7.4
						marker_timer=0.
					"plea":
						director.plea_wait=.26
					"broken":say("broken")
		"play":set_mode("pause")
		"pause":resume_game()
		"switch":
			set_mode("play")
			marker_timer=0.
			objective_time=6.
		"credits":set_mode("help")
		"sound":
			persist_preferences()
			set_mode("settings",3)
		"help","settings":
			persist_preferences()
			set_mode(return_mode)
		"journal":set_mode(journal_return)
		"atlas":set_mode(atlas_return)
		"confirm":set_mode("title")
		"chapters":set_mode(return_mode)
		"death":to_menu()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and qa_mode=="" and mode=="lift":pause_car()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and qa_mode=="" and mode=="play" and is_inside_tree():
		set_mode("pause")
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		shutdown()

func pause_car() -> void:
	lift.paused=true
	set_mode("pause")
	audio.freeze_car(true)

func resume_game() -> void:
	if not lift.paused:
		set_mode("play")
		return
	lift.paused=false
	set_mode("lift")
	audio.freeze_car(false)
	menu_eye.current=true

func _input(event: InputEvent) -> void:
	if mode=="lift":
		if event is InputEventKey and event.pressed and not event.echo:
			var button:int=event.physical_keycode if event.physical_keycode else event.keycode
			if button==KEY_ESCAPE:
				pause_car()
				return
			if button in [KEY_1,KEY_KP_1,KEY_E,KEY_ENTER]:select_landing()
			elif button in [KEY_2,KEY_3,KEY_4] and lift.phase==lift.Phase.SELECT:
				notify("Chỉ còn nút 1 sáng.",1.)
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:select_landing()
		if event is InputEventMouseMotion and lift_time>=1.83:
			cabin.aim(event.screen_relative,player.sense)
		return
	if mode in ["boot","catch","wake"] or strike>0.:return
	if (resting>0. or director.inspect_time>0.) and mode=="play" and event is InputEventMouseMotion:return
	if event is InputEventMouseMotion:
		if mode=="play":
			if ritual and ritual.wants_cursor():
				ritual.hover_mouse(event.position)
				return
			if ritual and not ritual.movable():
				if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or auto_walk:
					ritual.aim_look(event.screen_relative)
				return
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
			if director.inspect_time>0. or resting>0.:return
			if ritual and ritual.key(key):return
			match key:
				KEY_E:interact()
				KEY_H:
					guide.select_place(-1)
					objective_time=8.
					hint_time=8.
				KEY_TAB,KEY_J:command("journal")
				KEY_M:command("campus")
				KEY_F:
					if items.has("torch"):
						player.flashlight=not player.flashlight
						audio.play("click",-8.,1.15 if player.flashlight else .81)
				KEY_R:flash()
			return
		if mode=="switch" and key==KEY_E and not memory.diagram_read:
			back_out()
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
		match key:
			KEY_ENTER,KEY_SPACE,KEY_KP_ENTER:interface.activate()
			KEY_UP,KEY_W:interface.advance(-1)
			KEY_DOWN,KEY_S:interface.advance(1)
			KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D:
				var dir := 1 if key in [KEY_RIGHT,KEY_D] else -1
				var max_open:int=(15+profile.court_count()) if profile.unlocked>=15 else profile.unlocked
				if mode=="chapters" and interface.selection<=max_open:
					var dest:=interface.selection+dir*Profile.COLUMNS_HEIGHT
					if dest>=0 and dest<=max_open:
						interface.selection=dest
						ui_sound()
				elif mode in ["settings","sound"] and interface.selection<interface.targets.size():
					change_option(interface.targets[interface.selection][1],dir)
				else:interface.advance(dir)
	if event is InputEventMouseButton and event.pressed and input_delay<=0.:
		if event.button_index==MOUSE_BUTTON_LEFT:
			if mode=="play":
				if ritual and ritual.click_mouse(event.position):return
				if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED and qa_mode=="":
					Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
				else:interact()
			elif mode in ["settings","sound"]:
				interface.option_click(event.position)
			else:interface.click(event.position)
		elif event.button_index==MOUSE_BUTTON_RIGHT:
			if mode=="play":flash()
			else:back_out()

func flash() -> void:
	if ritual:return
	if not items.has("torch") or resting>0. or director.inspect_time>0.:return
	if player.fire():
		audio.play("flash",-8.9)
		var hit: bool = enemy.stun(player.camera.global_position,-player.camera.global_basis.z)
		if hit:
			audio.located("whisper",enemy.position+Vector3.UP*1.4,-7.,1.34,12.)
		else:
			enemy.mark_noise(player.position,17.1)
	else:notify("Đèn chưa nạp xong.",1.5)

func once(key: String) -> bool:
	if scare_flags.has(key):return false
	scare_flags[key] = true
	return true

func select_landing() -> void:
	if lift.select(1):
		toast_time=0.
		audio.play("click",-6.,1.03)
		cabin.button_one.modulate=Color("94ffd9")

func begin_lift() -> void:
	lift.start(loops)
	lift_floor=0 if stage==11 else 3
	lift_time=0.
	last_lift=-1
	set_mode("lift")
	fade=0.
	cabin.board(menu_eye,lift_floor)
	input_delay=.1
	audio.play("lift_bell",-9.,.94,true)
	audio.play("sliding_door",-10.,1.17,true)
	player.hand.hide()
	player.torch.hide()
	player.spill.hide()
	menu_eye.current=true
	menu_eye.fov=73.
	menu_eye.position=player.camera.global_position
	menu_eye.rotation=player.camera.global_rotation

func ride_loop(dt: float) -> void:
	lift_time=lift.advance(lift_time,dt)
	dialogue.tick(self,dt)
	var t:=lift_time
	var travel:=smoothstep(2.69,5.42,t)
	var y:=TOP*travel if lift_floor==0 else TOP
	var motion:=0. if settings.reduced else 1.
	var lean:=smoothstep(1.32,2.79,t)-smoothstep(5.55,6.68,t)
	var loc:=Vector3(19.041,y+1.759,-1.201)
	var enter:=smoothstep(.59,1.931,t)
	var turn:=smoothstep(1.08,1.82,t) if lift_floor!=0 else smoothstep(1.492,2.659,t)
	var leave:=smoothstep(6.141,7.508,t)
	menu_eye.position=player.camera.global_position.lerp(loc,enter)+Vector3.RIGHT*leave*3.416
	var sway:=sin(travel*TAU)*(.046 if lift_floor==0 else -.046)
	menu_eye.position.y+=motion*(sway+.003*sin(t*32.)*lean)-leave*.111
	var heading:=lerp_angle(player.rotation.y,PI/2,smoothstep(0.,.63,t))-PI*turn
	heading+=cabin.look.x*lean
	var pitch:=lerpf(player.pitch,-.064,enter)+(.214+cabin.look.y)*lean
	menu_eye.rotation=Vector3(lerpf(pitch,-.051,leave),lerp_angle(heading,.18,smoothstep(.55,1.,leave)),0.)
	var opening: float=smoothstep(.03,.751,t)-smoothstep(1.869,2.605,t)+smoothstep(5.542,6.172,t)
	opening=director.lift(self,dt,opening)
	audio.lift_door(opening)
	world.move_lift(lift_floor if t<3. else 3,opening)
	var floor_index:=lift.displayed
	if floor_index!=last_lift and t>=2.55 and t<5.54:
		last_lift=floor_index
		audio.play("click",-13.,.682,true)
		if last_lift==lift.actual:audio.wind_lift()
	if loops==0 and t>4.357 and t<4.357+dt:
		audio.play("three",-8.,.81,true)
	if t>=5.472 and t<5.472+dt:
		audio.motor.stop()
		audio.play("lift_bell",-10.,.94,true)
		audio.play("sliding_door",-12.,1.147,true)
	var number:=lift.displayed
	cabin.ride(menu_eye,t,y,opening,number,lift.overload,settings.reduced)
	world.tick(dt,menu_eye.position)
	if t>=7.537:
		world.move_lift(-1,0.)
		cabin.leave(menu_eye)
		director.exit_lift(self)
		loops+=1
		lift.restore(loops)
		player.reset_at(Vector3(22.443,TOP+.091,-1.201),.18,-.051)
		set_mode("play")
		progress(12)
		if loops==2:say("lift")
		elif loops==3:say("again")

func pursue(resume: bool) -> void:
	var p:=player.position
	var start:=Vector3(20.917,TOP+.02,-6.789)
	if stage==14:start=Vector3(33.782,TOP+.02,-6.674)
	enemy.apparate(start,p,100.)
	enemy.awake=true
	enemy.hunting=true
	enemy.force_chase=true
	enemy.hurt=0.
	enemy.delay=2.081 if resume else 1.621
	enemy.state="hunt"
	enemy.footsteps=0.
	enemy.bellow=2.64
	enemy.glimpse=0.
	chase_path.clear()
	chase_path.append(Vector3(p.x,TOP,-6.65))
	death_reason="Hành lang A5"
	stress=.731
	audio.warning(start+Vector3.UP*1.331)
	say("winded")
	world.blackout=.314
	blink=.23 if not settings.reduced else .0

func chase(dt: float) -> void:
	# Follow the actual path the player took around furniture and corners.
	# The outdoor guide grid intentionally contains only the ground floor.
	enemy.elapsed+=dt
	enemy.delay-=dt
	enemy.hurt-=dt
	enemy.footsteps-=dt
	var p:=player.position
	var ep: Vector3=enemy.position
	var distance:=p.distance_to(ep)
	if chase_path.is_empty() or p.distance_to(chase_path[-1])>.32:chase_path.append(p)
	while chase_path.size()>1 and ep.distance_to(chase_path[0])<.48:chase_path.pop_front()
	var delta:=chase_path[0]-ep
	var dir:=Vector3(delta.x,0,delta.z).normalized()
	enemy.hunting=enemy.hurt<=0.
	var moving: bool=enemy.delay<=0. and enemy.hunting and strike==0.
	if moving:
		var speed: float=(3.678 if distance<7. else 4.159)*enemy.speed_scalar
		enemy.velocity=dir*speed
		enemy.velocity.y=-1. if enemy.is_on_floor() else -7.
		enemy.move_and_slide()
		enemy.gait+=dt*8.61
		if enemy.footsteps<=0:
			audio.pursuer_step(ep)
			enemy.footsteps=.362
		if dir.length()>.05:enemy.rotation.y=lerp_angle(enemy.rotation.y,atan2(dir.x,dir.z),minf(1.,dt*11.))
		if distance<1.169 and world.clear_between(ep+Vector3.UP*1.22,p+Vector3.UP*1.38):
			caught()
			return
	enemy.animate(dt)
	stress=move_toward(stress,clampf(1.103-distance*.045,.448,1.),dt*1.748)

func shadows(dt: float) -> void:
	if enemy.visible and early_ghost_dir!=Vector3.ZERO:
		enemy.position+=early_ghost_dir*dt
	enemy.tick(dt,player,0,0)
	# Apply the glance after the rig has reset the head pose for this frame.
	director.watch(self,dt)
	if not enemy.visible:
		early_ghost_dir=Vector3.ZERO
	var target_stress := .17 if stage>=5 and stage<15 else (.09 if enemy.visible else .02)
	stress=move_toward(stress,target_stress,dt*.42)

func glimpse_figure(at: Vector3, look_to: Vector3, drift: Vector3, duration: float) -> void:
	early_ghost_dir=drift
	enemy.apparate(at,look_to,duration)

func story_once(key: String) -> bool:
	if memory.seen.has(key):return false
	memory.seen[key]=true
	memory_dirty=true
	return true

func sighting(key: String,at: Vector3,drift: Vector3,span: float) -> bool:
	if memory.seen.has(key) or enemy.visible or director.since_event<8. or stress>.35:return false
	var point:=at+Vector3.UP*1.46
	var camera:=player.camera
	if not camera.is_position_in_frustum(point):return false
	if not world.clear_between(camera.global_position,point):return false
	story_once(key)
	glimpse_figure(at,at+drift,drift,span)
	director.since_event=0.
	return true

func cross_campus() -> void:
	var p:=player.position
	if p.z> -301.8 and p.z< -298.9:
		if sighting("dorm_hall",Vector3(15.9,.05,-300.32),Vector3(-2.6,0,0),1.36):
			audio.located("whisper",Vector3(16.8,1.56,-300.46),-14.,.82,16.)
	elif p.z> -285. and p.z< -276. and story_once("room"):
		audio.located("knock",Vector3(20.54,2.4,-302.47),-12.,.7,27.)
	# The open bay runs from x=10.46 to 15.31. Keep the silhouette on this side of the bars.
	director.courtyard(self)
	if p.z> -183. and p.z< -153. and story_once("library"):
		pocket_time=1.25
		audio.play("page",-15.,.69)
	if p.z> -146. and p.z< -130. and story_once("still"):
		director.echoing=true
	if p.z> -57. and p.z< -36.:
		if sighting("light",Vector3(32.6,.05,-28.4),Vector3(3.46,0,.11),1.62):
			audio.play("breaker",-11.,.604)
			director.quiet=.34
	if p.x>17.6 and p.x<62.2 and p.z> -8.08 and p.z<5.75 and p.y<1.:
		progress(3)
		guide.reset(p)
	elif guide.street_stop>=last_outdoor+3 and player.is_on_floor():
		last_outdoor=guide.street_stop
		save_progress()

func direct_events() -> void:
	var p:=player.position
	if p.y< -2.5:
		start_from_save()
		return
	match stage:
		2:cross_campus()
		3:
			if p.y<.6 and p.x<57.5 and story_once("atrium_bell"):
				audio.located("bell",Vector3(20.5,1.8,-1.2),-9.5,.74,52.)
				world.blackout=.22
			if p.y>5.8 and p.y<9.2 and story_once("stair_echo"):
				audio.located("step2",Vector3(57.8,10.7,-9.4),-4.5,.73,20.)
			if p.y>TOP-.23 and p.x>52. and p.z> -9.1:
				sighting("stair_top_glimpse",Vector3(48.8,TOP+.04,-6.65),Vector3(-3.7,0.,0.),1.45)
			if p.y>TOP-.32 and p.x>23.55 and p.x<36.382 and p.z< -8.41:
				progress(4)
				director.enter_class(self)
				audio.located("slam",Vector3(61.76,1.54,-1.28),-4.,.511,74.)
				director.class_wait=1.3
		8:
			if p.y<5. and story_once("phone"):
				audio.located("static",Vector3(56.909,2.23,-15.05),-12.1,.841)
		12:
			if resting>0:
				resting-=get_physics_process_delta_time()
				var elapsed:=REST_DURATION-resting
				if elapsed>.46 and once("tired"):say("rest")
				var sitting:=smoothstep(0.,1.,elapsed)
				var rise:=1.-smoothstep(0.,.83,resting)
				var shoulder:=smoothstep(.46,1.96,elapsed)
				player.position=rest_from.lerp(Vector3(23.356,TOP,-6.255),sitting)-Vector3.BACK*rise*.384
				player.rotation.y=lerp_angle(rest_yaw,PI*.5,shoulder)-PI*rise
				player.pitch=lerpf(rest_pitch,-.071,shoulder)
				player.view.rotation.x=player.pitch
				player.view.position.y=1.641-.461*sitting*(1.-rise)
				director.bench(self,elapsed)
				if resting<=0.:
					resting=0.
					progress(13)
					pursue(false)

func hammer(dt: float) -> void:
	var size:=1.-strike/.87
	var swing:=smoothstep(.231,.497,size)-smoothstep(.51,.95,size)
	held_hammer.visible=stage==14 or strike>0.
	if not held_hammer.visible:return
	player.hand.hide()
	held_hammer.position=Vector3(.235-.163*swing,-.189+.124*sin(size*PI),-.373-.137*swing)
	held_hammer.rotation=Vector3(.219-1.362*swing,-.26,-.28+.36*swing)
	if strike<=0.:return
	strike=maxf(0.,strike-dt)
	if strike<.48 and not hit_glass:
		hit_glass=true
		audio.play("slam",-6.,1.624,true)
		audio.play("glass_break",-5.,.98,true)
		world.shatter()
		player.shake=.064
		off_threat()
		progress(15)
		say("window")
		if not settings.reduced:blink=.437
	if strike<=0.:
		held_hammer.hide()
		stress=.621

func off_threat() -> void:
	enemy.awake=false
	enemy.visible=false
	enemy.hunting=false
	enemy.force_chase=false
	chase_path.clear()

func _physics_process(dt: float) -> void:
	if mode!="play" or not world:return
	if auto_walk and not simulation_active:return
	game_clock+=dt
	progress_clock+=dt
	if stage==15 and strike<=0.:
		if not ritual:begin_court(0)
		ritual.tick(dt)
		return
	player.tick(dt,stress,resting<=0. and strike<=0. and director.inspect_time<=0. and player.pocket_reach<.91,auto_walk,qa_vector,qa_fast,qa_low)
	if not items.has("torch"):
		player.hand.hide()
		player.flashlight=false
		player.torch.hide()
		player.spill.hide()
	answer_roll(dt)
	audio.is_outside=stage in [2,3] and player.position.z< -21. and player.position.z> -301.
	player.outdoor_rush=stage==2 and audio.is_outside
	direct_events()
	director.walk(self,dt)
	if pocket_time>0.:
		var prev:=pocket_time
		pocket_time=maxf(0.,pocket_time-dt)
		if prev>.76 and pocket_time<=.76:
			say("library")
			director.phone_wait=narration_time+5.
		player.pocket_reach=sin(PI*pocket_time/1.25)
	if memory_dirty:save_memory()
	if mode!="play":return
	if stage in [13,14]:chase(dt)
	else:shadows(dt)
	if mode!="play":return
	hammer(dt)
	world.tick(dt,player.camera.global_position)
	nearest=find_target() if resting<=0. and strike<=0. and director.inspect_time<=0. else ""
	marker_timer-=dt
	if marker_timer<=0. and stage!=15:
		next_mark=guide.aim(self)
		marker_timer=.097
	if stage<13:track_guidance(dt)
	dialogue.tick(self,dt)
	hint_time=maxf(0.,hint_time-dt)
	objective_time=maxf(0.,objective_time-dt)
	save_clock=maxf(0.,save_clock-dt)
	fade=move_toward(fade,0.,dt*1.58)
	blink=move_toward(blink,0.,dt*2.84)

func wake_loop(dt: float) -> void:
	wake_time+=dt
	var t:=wake_time
	fade=maxf(0.,1.-smoothstep(0.,.85,t))
	var sit:=smoothstep(.35,1.35,t)
	var down:=smoothstep(1.35,2.55,t)
	var p0:=Vector3(18.38,2.24,-307.75)
	var p1:=Vector3(19.02,2.48,-306.95)
	var p2:=START+Vector3(0.,1.641,0.)
	var pos:=p0.lerp(p1,sit).lerp(p2,down)
	if down>0. and down<1. and not settings.reduced:
		pos.y+=absf(sin(down*PI*3.))*.055
	menu_eye.position=pos
	var l0:=Vector3(21.5,2.85,-304.4)
	var l1:=Vector3(20.9,1.85,-305.4)
	var l2:=Vector3(18.55,1.02,-307.35)
	menu_eye.look_at(l0.lerp(l1,sit).lerp(l2,down))
	if t>.55 and once("wake_line"):
		say("wake")
	dialogue.tick(self,dt)
	world.tick(dt,menu_eye.position)
	if t>=2.62:
		fade=0.
		player.reset_at(START,1.58,-.371)
		set_mode("play")
		objective_time=7.
		marker_timer=0.

func _process(dt: float) -> void:
	if not interface.game:return
	input_delay = maxf(.0,input_delay-dt)
	toast_time = maxf(.0,toast_time-dt)
	shock = move_toward(shock,.0,dt*1.8)
	if mode=="note" and note_return=="play" and note_key in ["register","plea","wakeup","pen"]:
		dialogue.tick(self,dt)
		if note_key=="pen" and interface.anim>=1.85:pocket_pen()
		if note_key=="wakeup":director.phone_dialogue(self,true)
	if mode in ["switch","note"]:director.reading(self,dt)
	if mode=="wake":wake_loop(dt)
	elif mode=="lift":ride_loop(dt)
	if alarm_on and mode in ["wake","play"]:
		alarm_ring-=dt
		if alarm_ring<=0.:
			alarm_ring=.95
			audio.ring_alarm()
	if showing_menu:
		menu_camera(dt)
	elif mode=="catch":catching(dt)
	if audio.rain and not lift.paused:
		var zone:="hall"
		if mode=="lift":zone="car"
		elif stage<2 or (ritual and ritual.mark>=29 and player.position.z< -300.):zone="dorm"
		elif audio.is_outside or (ritual and player.position.y<2.):zone="yard"
		elif in_class():zone="class"
		elif player.position.x>53. and player.position.z< -8. and player.position.z> -19.5:zone="stairs"
		audio.set_space(zone)
		audio.tick(dt,stress,false,mode!="play",player.camera.global_position,mode=="play")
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
