extends Node
# Opt-in QA. No item grants or position writes in walk(). Only targeted unit
# cases reposition the player, and always use an isolated QA save.
var g
var failures=[]
var count=0
var render=false
var begin
var trace=[]
var walked=0.
var positions=[]
var now=0.
var walked_time=0.
var moving=false

func check(ok,t):
	count+=1
	if not ok:failures.append(t)
	print("S2 ", "PASS " if ok else "FAIL ",t)
	trace.append([bool(ok),t])

func frames(n=1):
	for i in n:await get_tree().physics_frame

func shot(id):
	if not render or g.out.is_empty():return
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(g.out+"/"+id+".png")

func aim(p):
	var dir=p-g.hero.camera.global_position
	g.hero.rotation.y=atan2(-dir.x,-dir.z)
	g.hero.pitch=clampf(atan2(dir.y,Vector2(dir.x,dir.z).length()),-1.3,1.36)
	g.hero.view.rotation.x=g.hero.pitch

func walk(x,z,sprint=false):
	if g.mode!="play":
		check(false,"can't walk in "+g.mode)
		return
	var dest=Vector3(x,0,z)
	if g.site.nav_dirty:g.site.set_grid()
	var path=g.site.graph.path(g.hero.position,dest)
	var id=0
	var ticks=0
	var dist=999.
	g.sprint=sprint
	while ticks<540 and g.mode=="play" and not path.is_empty():
		var v=Vector2(g.hero.position.x,g.hero.position.z)
		dist=v.distance_to(Vector2(x,z))
		if dist<.24:break
		while id<path.size()-1 and v.distance_to(path[id])<.27:id+=1
		var p=path[id]
		if id==path.size()-1 and v.distance_to(p)<.22:break
		var a=p-v
		g.hero.rotation.y=atan2(-a.x,-a.y)
		g.hero.pitch=-.04
		g.vector=Vector2(0,-1)
		await get_tree().physics_frame
		ticks+=1
		walked+=v.distance_to(Vector2(g.hero.position.x,g.hero.position.z))
		if g.ending>=0:break
	g.sprint=false
	g.vector=Vector2.ZERO
	await frames(5)
	if dist>1. and g.ending<0:
		check(false,"walk "+str(dest)+" actual "+str(g.hero.position)+" path "+str(path.size())+" state "+g.mode)
	positions.append([x,z,g.hero.position.x,g.hero.position.z,g.d.time])
	return dist

func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._input(e)

func click(id):
	if not g.mobile:
		key(KEY_E)
		return
	g.ui.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	for hit in g.ui.hits:
		if hit[0]==id:
			var t=InputEventScreenTouch.new()
			t.position=g.ui.off+g.ui.ratio*hit[1].get_center()
			t.pressed=true
			t.index=2
			g._input(t)
			t.pressed=false
			g._input(t)
			return
	check(false,"touch action missing "+id)

func do_at(k,x,z,photo=""):
	await walk(x,z)
	await use(k,photo)

func use(k,photo=""):
	aim(g.site.p(k))
	await frames(3)
	if photo!="":await shot(photo)
	check(g.focus_id==k,"focus "+k+" / "+g.focus_id+" at "+str(g.hero.position))
	if g.focus_id!=k:return
	while g.barrier>0:await frames()
	await click("use")
	if g.mode=="paper":
		if k=="book":await shot("03_ledger")
		await frames(14)
		if g.mobile:await click("close")
		else:key(KEY_E)
	await frames(12)

func probe(id,pos,at):
	g.ui.hide_ui=true
	g.hero.reset_at(pos,0)
	aim(at)
	g.hero.flashlight=false
	g.site.daylight(true)
	await frames(4)
	await shot(id+"_day")
	g.site.daylight(false)
	g.hero.flashlight=true
	await frames(4)
	await shot(id+"_night")
	g.ui.hide_ui=false

func review():
	g.play("neutral")
	await probe("01_court",Vector3(0,.03,11.9),Vector3(0,1.7,0))
	await probe("02_lobby",Vector3(-1.9,.03,2.04),Vector3(12,1.57,2.04))
	await probe("03_desk",Vector3(.01,.02,-.61),Vector3(0,1.2,-7))
	await probe("04_read",Vector3(-10.27,.02,-1.36),Vector3(-10.27,1.48,-18))
	await probe("05_chairs",Vector3(.01,.02,-11.92),Vector3(0,.88,-18))
	await probe("06_glass",Vector3(8.8,.02,-6),Vector3(3,1.13,-7.8))
	g.ui.hide_ui=true
	g.site.daylight(false)
	await shot("07_glass")

func suite():
	var file=g.legacy.location
	# Standalone checks can also be run in an empty QA directory.
	if not g.legacy.saved and file=="user://qa-night.cfg":
		g.legacy.checkpoint={"stage":1,"code":"218","docs":{},"tapes":{}}
		g.legacy.endings={"returned":true}
		g.legacy.flush()
		g.legacy.read_file()
	var before_ending=g.legacy.endings.duplicate()
	var before_save=g.legacy.checkpoint.duplicate(true)
	var old=FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	for m in ["neutral","absent","called","returned"]:
		g.play(m)
		await frames(3)
		check(g.d.memory==m and g.record.valid(g.d),"memory "+m+" "+g.insight())
		check(g.record.write() and g.record.read() and g.record.run==g.d,"round trip "+m)
		g.record.run=g.d
	for k in g.site.data.doors:
		var a=g.site.data.doors[k]
		var mid=Vector3(a[0],.04,a[1])
		var off=Vector3.RIGHT*1.41 if a[2] else Vector3.BACK*1.41
		check(not g.site.clear(mid+off+Vector3.UP,mid-off+Vector3.UP),k+" collider closed")
		g.rules.open(k)
		await frames(3)
		check(g.site.clear(mid+off+Vector3.UP,mid-off+Vector3.UP),k+" collider open")
		for dir in [-1,1]:
			g.hero.reset_at(mid+off*dir,0.)
			var dest=mid-off*dir
			await walk(dest.x,dest.z)
			check(g.hero.position.distance_to(dest)<.5,k+" walk "+str(dir))
	for k in g.site.data.anchors:
		var p=g.site.safe_point(k)
		check(not g.site.graph.grid.is_point_solid(g.site.graph.index(p)),k+" spawn clear")
	g.d.checkpoint="two"
	g.d.chairs=[2,0,1]
	g.d.proof={"carbon":true}
	g.d.lights=[true,true,true]
	g.d.demo=true
	g.d.doors.erase("cut")
	g.d.attempt=1
	g.record.write()
	g.play()
	await frames(3)
	check(g.d.chairs==[2,0,1] and g.d.attempt==1 and g.d.proof.carbon and g.d.demo,"reload inside latch puzzle")
	g.rules.use("button")
	g.panel("pause")
	var before=g.rules.wait
	await frames(55)
	check(g.rules.wait==before,"pause delay")
	g.panel("play")
	await frames(253)
	check(g.rules.held>0,"hold after resume")
	g.rules.open("cut")
	g.d.number="218"
	g.d.empty=true
	g.rules.decide("signed")
	g.hero.reset_at(g.site.hunter.position,.0)
	g.pursuit=0
	await frames(2)
	check(g.mode=="death","catch")
	g.action("retry")
	await frames(4)
	check(g.mode=="play" and g.d.deaths==1 and g.d.decision=="signed" and g.pursuit>0,"retry keeps decision")
	var tr=g.record.path
	g.record.write()
	var f=FileAccess.open(tr,FileAccess.WRITE)
	f.store_string("[$]")
	f.close()
	check(g.record.read() and g.record.recovered,"fallback to backup")
	g.play("neutral")
	var after=FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	check(old==after,"unchanged legacy profile")
	g.legacy.read_file()
	check(g.legacy.saved and g.legacy.checkpoint==before_save and g.legacy.endings==before_ending,"read old v1.1.1 save unchanged, endings "+str(before_ending))
	check(g.record.run.decision=="" and not g.record.run.moved,"clean replay")
	g.d.printed=2
	g.d.lights=[true,false,true]
	g.d.doors={"entry":true,"read":true,"one":true}
	g.d.proof={"carbon":true,"board":true}
	g.d.chairs=[2,1,0]
	g.d.checkpoint="one"
	g.record.write()
	g.play()
	await frames(4)
	check(g.d.chairs==[2,1,0] and g.d.lights==[true,false,true] and g.region=="one","mid-chair resume")
	g.rules.undo()
	check(g.d.chairs==[1,1,1],"undo after reload is reversible")
	g.d.decision="signed"
	g.d.returned=true
	g.d.outro=3
	g.record.write()
	g.qlog.clear()
	g.play()
	await frames(59)
	check(g.qlog.size()==1 and g.qlog[0][0]=="window","resume after chair, no repeated radio")
	var prev=g.record.volume
	g.hero.rotation.y=PI
	g.update_volume()
	var front_gain=g.speech.volume_db if is_instance_valid(g.speech) else 0.
	g.hero.rotation.y=0
	g.update_volume()
	if is_instance_valid(g.speech):check(g.speech.volume_db<front_gain-3.,"window softer from behind")
	g.action("less" if prev>=10 else "more")
	check(absi(g.record.volume-prev)==10 and g.sub_left>0,"voice volume")
	g.record.volume=prev
	g.play("called")
	await frames(4)
	check(g.site.double_body.visible and g.site.decals.has("stolen"),"card used by another person")
	await frames(4)

func journey(way):
	if not g.host:g.action("absent" if way=="signed" else "returned")
	await frames(11)
	check(g.record.valid(g.d),"initial record")
	await shot("01_yard")
	if g.host:
		if way=="signed":await do_at("locker",-2.21,-1.69)
	else:
		if way=="signed":await do_at("locker",10.1,2.02,"01b_locker")
		await do_at("entry",0,1.65)
	await walk(0,-4.92)
	await shot("02_counter")
	check(g.d.printed==1 and g.d.time<60,"printer before 1 min")
	await walk(0,-1.62)
	check(g.d.printed==2,"second ticket by walking backward")
	await do_at("key",3.2,-2.22)
	await do_at("book",-2.25,-5.3)
	await do_at("card",2.28,-5.25)
	await do_at("schedule",-3.5,-1.53)
	await do_at("read",-4.04,-3.89)
	if way=="signed":
		await do_at("memo",-12.42,-3.62,"03b_memo")
	await do_at("light0",-8,-4.38,"04_switch")
	await do_at("trace0",-13.18,-3.96)
	await do_at("light1",-13,-9.34)
	await do_at("trace1",-8.66,-8.87)
	await do_at("light2",-8,-15.06)
	await do_at("trace2",-13.21,-14.73,"04b_paper")
	await do_at("light2",-8,-15.06)
	check(g.d.dark and not g.d.lights[2],"line hidden")
	await use("light2")
	await do_at("carbon",-12.35,-21.2,"05_carbon")
	await do_at("one",-6.5,-18.)
	await do_at("board",0,-21.91,"06_board")
	if way=="signed":
		await do_at("cabinet",-3.,-12.17)
		await use("cabinet")
		await use("cabinet")
	await do_at("chair0",-2.24,-15.)
	await do_at("chair1",.01,-21.42)
	await use("chair1")
	check(g.rules.aligned(),"seat marks")
	await do_at("tape",1.17,-16.28,"07_tape")
	await do_at("chair2",3.52,-16.33)
	await walk(3.55,-13.92)
	await do_at("empty",0,-13.91,"08_shadow")
	check(g.d.empty and g.d.number==("281" if way=="signed" else "218"),"two proofs")
	await do_at("two",3.58,-18)
	await do_at("demo",7.46,-14.45)
	await frames(252)
	if way=="signed":
		await do_at("errata",12.5,-5.67,"09a_errata")
		check(g.d.proof.has("loop"),"hidden fourth correction")
	await do_at("button",6.89,-9.33,"09_delay")
	await walk(6.47,-7.92)
	aim(Vector3(3.67,1.38,-8.06))
	await frames(224)
	await shot("10_echo")
	await walk(6.24,-4.8)
	aim(Vector3(3.,1.45,-7.6))
	await frames(12)
	await use("cut","11_latch")
	await walk(3.6,-4.8)
	check(g.d.doors.has("cut"),"through shortcut")
	if way=="signed":
		await do_at("book",-2.25,-5.3)
		if g.mode=="sign":
			await shot("12_sign")
			key(KEY_DOWN)
			key(KEY_ENTER)
	else:
		await do_at("printer",0,-5.28)
		if g.mode=="audit":
			if g.mobile:await click("next")
			else:key(KEY_ENTER)
			await frames(4)
			await shot("12_compare")
			if g.mobile:await click("witness")
			else:
				key(KEY_DOWN)
				key(KEY_ENTER)
	check(g.d.decision==way,"decision "+way)
	await frames(16)
	await do_at("key",3.23,-2.24,"13_warning")
	await walk(0,-1.12,true)
	await walk(0,1.1 if g.host else 5.3,true)
	if g.host:
		var host=g.host
		var log=g.qlog
		for i in 1800:
			if not host.library:break
			await frames()
		check(not host.library and host.world.outdoor,"return to Campus")
		check(host.profile.checkpoint.get("signed")== (way=="signed"),"window consequence")
		check(host.mode=="play" and host.relay!=null and host.echo.step=="window","courtyard controls before radio")
		for i in 1100:
			if not host.relay:break
			await frames()
		check(log.size()>=3 and log[-1][0]=="window" and log[-2][0]=="chair" and log[-3][0]=="radio","directional relay in courtyard")
		if log.size()>=3:check(absf(log[-2][1]-log[-3][1]-log[-3][2]-.8)<.045,"radio gap")
		return
	await frames(105)
	check(g.d.returned and g.ending>=0,"escape with key returned")
	check(g.site.model.get_node("WindowGuest").visible==(way=="signed"),"consequence at window")
	aim(Vector3(0,5.35,13.77))
	await frames(82)
	await shot("14_radio")
	if g.ending>=0:
		while g.ending<3:await frames()
		aim(Vector3(0,1,-1))
		await frames(6)
		check(g.direction(Vector3(0,5,13))=="Sau lưng","window behind")
		aim(Vector3(0,5.35,13.77))
		await frames(5)
		check(g.direction(Vector3(0,5,13))=="Phía trước","window ahead")
		while g.ending==3:await frames()
		await frames(24)
		await shot("15_window")
		g.panel("pause")
		var time=g.left
		await frames(10)
		check(time==g.left,"outro paused")
		g.panel("play")
		await frames(385)
	check(g.mode=="finish" and g.record.last.get("decision")==way,"finish and persist "+way)
	if g.qlog.size()>=3:
		var log=g.qlog
		check(log[-3][0]=="radio" and log[-2][0]=="chair" and log[-1][0]=="window","radio then chair then window")
		check(absf(log[-2][1]-log[-3][1]-log[-3][2]-.8)<.045,"0.8 second gap")
	await shot("16_end")
	walked_time=g.d.time
	g.play("neutral")
	check(g.record.last.get("decision")==way and g.d.decision=="","keep last on replay")

func listen():
	# MovieWriter records a stereo mix from the actual AudioStreamPlayer3D.
	# Same window, same listener position, four directions.
	g.play("neutral")
	g.hero.reset_at(Vector3(0,.02,6.15),PI)
	g.d.returned=true
	g.d.decision="witness"
	g.ending=4
	g.left=120.
	g.site.refresh(g.d)
	await frames(60)
	for yaw in [PI,PI*.5,-PI*.5,0.]:
		g.hero.rotation.y=yaw
		var pos=Vector3(0,5.3,13.58)
		g.voice("window","Cửa sổ","…thì ai đang ngồi học với em?",pos)
		check(g.speech is AudioStreamPlayer3D and g.speech.position==pos,"located voice "+g.direction(pos))
		var target_db=g.voice_gain+linear_to_db(g.record.volume*.01)
		check(absf(g.speech.volume_db-target_db+ (3.5 if yaw==0. else 0.))<.03,"spatial gain "+g.direction(pos))
		await frames(228)

func run(game):
	g=game
	begin=Time.get_ticks_msec()
	render=DisplayServer.get_name()!="headless"
	if g.out!="":DirAccess.make_dir_recursive_absolute(g.out)
	g.record.volume=85
	g.sim=true
	await shot("00_memory")
	match g.qa:
		"s2review":await review()
		"s2sound":await listen()
		"s2walk":await journey("signed")
		"s2touch","s2audit":await journey("witness")
		_:await suite()
	var summary={"test":g.qa,"render":render,"checks":trace,"failures":failures,"wall_ms":Time.get_ticks_msec()-begin,"movement_m":walked,"sim_s":walked_time,"waypoints":positions,"dialogue":g.qlog}
	if g.out!="":
		var f=FileAccess.open(g.out+"/"+g.qa+".json",FileAccess.WRITE)
		f.store_string(JSON.stringify(summary,"  "))
		f.close()
	print("S2 FINISH ",g.qa," TESTS ",count," FAILURES ",failures.size()," sim_s ",walked_time," m ",walked)
	g.mix.stop_all()
	await get_tree().create_timer(.24).timeout
	get_tree().quit(0 if not failures else 1)
