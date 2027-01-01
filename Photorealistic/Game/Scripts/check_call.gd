extends RefCounted
# Same isolated profile as check.gd. route() only drives inputs and walking.
# Only frames() and branches() load specific saves to compare outcomes.
var q
var g
var h
var r
var c
var a
var m

func run(suite,name_:String) -> void:
	q=suite
	g=q.g
	h=q.h
	g.profile.unlocked=15
	g.profile.court_unlocked=22
	match name_:
		"tai-call-frames":await frames()
		"tai-call-loan":await loan()
		"tai-call-loan-frames":await loan_frames()
		"tai-call-branches":await branches()
		_:await route()
	if not q.failed:print("CALL PASS ",name_," ",q.steps," checks walked ",snappedf(q.distance,.1)," m, ",Engine.get_physics_frames()," frames")

func refresh() -> void:
	r=g.ritual
	c=r.carbon
	a=c.relay
	m=a.calling

func load_scene(mark:int,extra:Dictionary={}) -> void:
	g.profile.court_unlocked=mark
	var data:Dictionary=g.profile.court_scene_start(11+mark-22)
	data.knocks=[350,620]
	data.merge(extra,true)
	if not q.require(g.profile.record(data),"record scene "+str(mark)):return
	g.command("continue")
	await q.frames(28)
	refresh()

func wait_state(state:String,limit:=1800) -> bool:
	for i in limit:
		if c.state==state:
			await q.frames(12)
			refresh()
			print("  CALL ",state,"  ",h.position,"  save ",r.mark)
			return true
		if g.mode!="play" or q.failed:break
		await q.frames(1)
	return q.require(false,"expected "+state+" from "+c.state)

func settle() -> void:
	for i in 2100:
		if r.remaining<=0. or q.failed:break
		await q.frames(1)
	await q.frames(18)

func saved(mark:int) -> bool:
	return q.require(g.profile.active().get("court",0)==mark and g.profile.valid(g.profile.active()),"valid mark "+str(mark)) and q.check_disk()

func use() -> void:
	q.halt()
	q.look(c.goal())
	await q.frames(16)
	if not q.require(not c.prompt().is_empty(),"E prompt in "+c.state+" goal "+str(c.goal())):return
	await q.press(KEY_E)

func leg(points:Array,fast:=true) -> void:
	for p in points:
		if q.failed:return
		await q.walk(p[0],p[1],fast,.39)
		print("  WALK ",Engine.get_physics_frames()," ",h.position," pace ",h.speed," energy ",h.energy," enemy ",g.enemy.position)

func route() -> void:
	await load_scene(22)
	if not q.require(c.state=="gate" and g.mode=="play","live gate"):return
	await q.press(KEY_R)
	await q.frames(190)
	q.look(h.camera.global_position+Vector3.LEFT*3.)
	if not await wait_state("tray"):return
	if not q.require(m.route=="turn" and r.script_lines.size()==50,"gate turn and script loaded"):return
	await use()
	if not saved(23):return
	if not q.require("dorm_key" in a.inventory(),"keep D1 key"):return
	await leg([[210.,-25.82],[196.45,-26.78]])
	if q.failed:return
	await use()
	if not await wait_state("listen"):return
	for chan in [(m.pole+1)%3,(m.pole+2)%3,m.pole]:
		await q.press(KEY_1+chan)
		await q.frames(34)
	if not q.require(m.listened==7,"three phone circuits"):return
	await q.press(KEY_E)
	if not await wait_state("footsteps"):return
	if not saved(24):return
	await q.press(KEY_R)
	var old:Vector3=h.position
	await leg([[166.,-25.66],[144.18,-25.87]])
	if not q.require(m.hunter.bait.distance_to(old)<.5,"decoy left behind"):return
	await leg([[144.1,-54.68],[144.1,-86.74],[104.,-86.74],[103.24,-88.68]])
	if q.failed or not await wait_state("nhan"):return
	if not saved(25):return
	await use()
	if not await wait_state("note"):return
	await settle()
	await q.press(KEY_1)
	if not saved(26) or not q.require(m.tied,"bound mic"):return
	await leg([[73.,-86.6],[73.,-109.33],[51.46,-109.79]])
	if q.failed:return
	await use()
	if not await wait_state("reverse"):return
	await leg([[51.36,-112.86]],false)
	await use()
	if not await wait_state("imprint"):return
	for i in 3:await q.press(KEY_E)
	if not q.require(m.rubbed>=1.,"read blank carbon"):return
	await q.frames(20)
	await q.press(KEY_E)
	if not await wait_state("monitor") or not saved(26):return
	await leg([[51.36,-109.41],[29.84,-109.33],[29.82,-155.40]])
	if q.failed or not await wait_state("tape"):return
	if not saved(27):return
	await use()
	if not await wait_state("reel"):return
	await q.press(KEY_E)
	if not q.require(c.state=="reel" and m.alert>0.,"bad timestamp recoverable"):return
	for i in 4:await q.press(KEY_A)
	await q.press(KEY_E)
	if not await wait_state("glass"):return
	if not await wait_state("returning"):return
	if not saved(28):return
	await q.press(KEY_R)
	await leg([[29.77,-159.6],[32.96,-164.4],[32.94,-168.05],[29.8,-183.63],[29.83,-200.46],[13.3,-202.6],[13.4,-228.],[13.36,-247.],[13.,-258.8],[13.3,-285.]])
	if q.failed or not await wait_state("hallway"):return
	if not saved(29):return
	await leg([[13.04,-298.55],[21.57,-298.54],[21.38,-301.97],[21.24,-304.2],[20.26,-307.39]])
	if q.failed or not await wait_state("desk_call"):return
	if not saved(30):return
	await use()
	if not await wait_state("handset"):return
	await settle()
	await q.press(KEY_2)
	if not await wait_state("room"):return
	if not q.require(m.answer=="quiet" and m.clue()==1,"respond from under bed"):return
	for pt in [[19.96,-305.64],[21.25,-304.46],[20.22,-307.53]]:
		await settle()
		await leg([pt],false)
		await use()
		if q.failed or not saved(30):return
	if not await wait_state("other_side"):return
	await settle()
	await leg([[21.53,-307.87]],false)
	await use()
	if not q.require(m.visits==1 and m.found==7 and g.mode=="play","second door playable"):return
	await settle()
	await use()
	if not await wait_state("peephole"):return
	await q.frames(21)
	await q.press(KEY_2)
	await q.frames(69)
	if not q.require(m.turns==1 and m.last_message==1 and not m.slip_text().is_empty(),"first written reply"):return
	await q.press(KEY_E)
	if not await wait_state("other_side"):return
	g.command("checkpoint")
	await q.frames(53)
	refresh()
	if not q.require(c.state=="other_side" and m.tied and m.answer=="quiet" and m.route=="turn" and c.intervals==[350,620],"checkpoint rediscovery"):return
	await q.press(KEY_R)
	await q.frames(193)
	await leg([[21.53,-307.87]],false)
	await use()
	if not q.require(m.turns==1 and c.state=="peephole" and g.mode=="play" and g.profile.court_count()==20,"continue after reloading, all marks open"):return
	await q.frames(42)
	for j in 15:
		await q.press(KEY_1+j%2)
		await q.frames(62)
		if not q.require(g.mode=="play" and m.turns==j+2 and m.last_message in range(17),"continued exchange "+str(j)):return
		if j==0 and not q.require(m.last_message==3,"heard silence"):return
		if j==1 and not q.require(m.last_message==4,"heard tied mic"):return
	if not saved(30):return
	g.command("title")

func branches() -> void:
	for mark in range(23,31):
		await load_scene(mark,{"call_route":"flee"})
		if not q.require(c.state==m.MARKS[mark] and m.route=="flee","checkpoint "+str(mark)):return
		if not saved(mark):return
	await load_scene(23)
	await leg([[196.34,-26.94]])
	if q.failed:return
	await use()
	if not await wait_state("listen"):return
	for i in 3:
		await q.press(KEY_1+(m.pole+1)%3)
		await q.frames(38)
		await q.press(KEY_E)
		await q.frames(44)
	await q.frames(90)
	if not q.require(g.mode=="death" and not m.death_tip().is_empty() and r.mark==23,"wrong line catch"):return
	g.command("checkpoint")
	await q.frames(34)
	refresh()
	if not q.require(g.mode=="play" and c.state=="exchange" and m.mistakes==0,"safe restart"):return
	await load_scene(24)
	await q.frames(670)
	if not q.require(g.mode=="death" and r.mark==24,"caught while idle"):return
	g.command("checkpoint")
	await q.frames(36)
	refresh()
	if not q.require(g.mode=="play" and c.state=="footsteps" and m.hunter.grace>0.,"fair chase restart"):return
	await load_scene(25)
	await use()
	await q.frames(95)
	await q.press(KEY_2)
	if not q.require(c.state=="library" and not m.tied,"loose line"):return
	await load_scene(26,{"ticket_read":true,"at":g.Profile.CLIP_ANCHOR.duplicate()})
	if not q.require(c.state=="monitor" and m.ticket_read,"restore rubbed slip"):return
	await load_scene(30)
	await use()
	await settle()
	await q.press(KEY_1)
	if not q.require(m.answer=="voice" and m.clue()==2,"answer detects entry door"):return
	if not saved(30):return
	var original:Dictionary=g.profile.checkpoint.duplicate(true)
	for invalid in [{"found":8},{"turns":1},{"answer":"none"},{"knocks":[0,1]},{"call_route":"invalid"},{"ticket_read":true}]:
		var data:=original.duplicate(true)
		data.merge(invalid,true)
		if not q.require(not g.profile.valid(data),"reject malformed "+str(invalid)):return
	g.command("chapters")
	g.command("scene_35")
	await q.frames(38)
	refresh()
	if not q.require(m.answer.is_empty() and g.profile.checkpoint==original,"scene replay starts before answering"):return
	g.command("title")

func stage_frame(mark:int,extra:Dictionary={}) -> void:
	g.profile.court_unlocked=mark
	var data:Dictionary=g.profile.court_scene_start(11+mark-22)
	data.knocks=[350,620]
	data.merge(extra,true)
	if not q.require(g.profile.record(data),"visual mark "+str(mark)):return
	g.command("checkpoint")
	refresh()
	advance(39)
	g.fade=0.
	g.objective_time=0.
	g.save_clock=0.

func advance(count:int) -> void:
	for i in count:r.tick(1./60.)

func frames() -> void:
	g.simulation_active=false
	stage_frame(22)
	a.reaction="turn"
	a.continue_call(0)
	refresh()
	q.look(m.TRAY)
	advance(69)
	await q.photo("call-tray")
	r.use()
	r.place(Vector3(196.34,.05,-26.92),PI*.5,-.13)
	q.look(m.BOX_FACE)
	advance(33)
	await q.photo("call-exchange")
	r.use()
	advance(29)
	await q.photo("call-listen")
	stage_frame(25)
	q.look(m.F1)
	await q.photo("call-nhan")
	r.use()
	advance(53)
	await q.photo("call-note")
	stage_frame(26)
	r.place(Vector3(53.84,.05,-106.55),0.,-.05)
	q.look(m.stage.streaks.position+Vector3.UP*1.68)
	advance(30)
	await q.photo("call-papers")
	r.place(Vector3(51.34,.05,-109.85),0.,0.)
	q.look(m.Stage.CLIP)
	advance(18)
	r.use()
	r.place(Vector3(51.38,.05,-112.89),PI,0.)
	q.look(m.Stage.CLIP)
	advance(20)
	r.use()
	advance(18)
	m.rub(1.)
	advance(10)
	await q.photo("call-imprint")
	stage_frame(27)
	await q.photo("call-cart")
	r.use()
	advance(24)
	for i in 4:m.key(KEY_A)
	advance(28)
	await q.photo("call-reel")
	r.use()
	advance(247)
	await q.photo("call-glass")
	stage_frame(28)
	q.look(g.enemy.position+Vector3.UP*1.31)
	advance(23)
	await q.photo("call-hunt")
	stage_frame(30)
	q.look(m.Stage.DESK)
	await q.photo("call-desk")
	r.use()
	advance(630)
	await q.photo("call-screen")
	m.choose(1)
	advance(85)
	q.look(m.Stage.BED)
	await q.photo("call-bed")
	stage_frame(30,{"answer":"voice","found":7})
	r.place(Vector3(21.45,.06,-307.44),.0,.0)
	q.look(m.Stage.SEAM)
	advance(14)
	await q.photo("call-seam")
	m.try_key()
	advance(13)
	await q.photo("call-hand")
	advance(564)
	r.use()
	advance(47)
	await q.photo("call-eye")
	m.exchange(true)
	advance(81)
	await q.photo("call-reply")
	m.leave_eye()
	g.command("journal")
	await q.photo("call-journal")
	g.command("chapters")
	await q.photo("call-marks")
	g.command("title")

func shoot(id:String) -> void:
	if q.test_name=="tai-call-loan-frames":await q.photo("loan-"+id)

func loan() -> void:
	await load_scene(30,{"answer":"quiet","found":7,"turns":1,"message":1,"given":true})
	await leg([[21.53,-307.87]],false)
	await use()
	if not await wait_state("peephole"):return
	await q.frames(45)
	await q.press(KEY_F)
	if not await wait_state("porter") or not saved(31):return
	await leg([[21.24,-304.2],[21.34,-301.47]],false)
	await use()
	if not await wait_state("hold_desk"):return
	await shoot("hall")
	await q.press(KEY_E)
	if not q.require(m.borrower.pushes==0,"wait for the lift"):return
	for j in 3:
		for i in 200:
			if m.borrower.lifted():break
			await q.frames(1)
		await q.press(KEY_E)
	if not await wait_state("index") or not saved(32):return
	if not q.require("duty" in a.inventory(),"duty card"):return
	await leg([[20.3,-301.2],[20.22,-298.59],[13.22,-298.56],[13.31,-282.],[13.36,-247.],[13.3,-202.6],[29.83,-200.46],[29.83,-194.]])
	if q.failed:return
	await use()
	if not await wait_state("register"):return
	await shoot("register")
	await q.press(KEY_E)
	if not q.require(c.state=="register" and m.borrower.cooldown>0.,"wrong seat"):return
	await q.press(KEY_D)
	await q.press(KEY_E)
	if not await wait_state("crossing") or not saved(33):return
	if h.flashlight:await q.press(KEY_F)
	await leg([[29.81,-184.4],[29.77,-181.8]])
	await shoot("watch")
	for i in 1500:
		if q.failed or g.mode!="play" or c.state!="crossing":break
		var aim:=Vector3(29.8,0,-155.43)
		if h.position.z< -171.:aim=Vector3(29.77,0,-170.)
		elif h.position.z< -167.8:aim=Vector3(33.4,0,-167.36)
		elif h.position.z< -164.4:aim=Vector3(32.94,0,-163.95)
		if fmod(c.t,6.4)<3.56:await q.step_toward(aim,true)
		else:
			q.halt()
			await q.frames(1)
	q.halt()
	if not await wait_state("receipt",45) or not saved(34):return
	await leg([[29.8,-155.4]],false)
	await use()
	if not await wait_state("expose"):return
	await q.press(KEY_E)
	if not q.require(not m.borrower.clamped,"misaligned holes"):return
	for i in 3:await q.press(KEY_A)
	await q.press(KEY_E)
	await shoot("stamp")
	await q.press(KEY_E)
	if not await wait_state("trail") or not saved(35):return
	await leg([[29.84,-113.4],[51.34,-113.12]])
	if q.failed:return
	await use()
	if not await wait_state("chat"):return
	await q.frames(244)
	await shoot("chat")
	await q.press(KEY_E)
	if not await wait_state("follow"):return
	await leg([[73.,-113.1],[73.,-86.6],[103.24,-86.74],[103.24,-88.68]])
	if q.failed:return
	await use()
	if not await wait_state("motor") or not saved(36):return
	g.command("checkpoint")
	await q.frames(38)
	refresh()
	if not q.require(c.state=="motor" and m.answer=="quiet","motor restored"):return
	await leg([[103.24,-86.74],[144.1,-86.74],[144.1,-25.87],[143.,17.49],[148.,17.35],[155.,12.22],[160.,11.81],[a.BIKES[a.correct].x,11.91]])
	if q.failed:return
	await use()
	if not q.require(a.field.handprint.visible and g.mode=="play","live bike"):return
	g.command("title")

func loan_frames() -> void:
	g.simulation_active=false
	stage_frame(31)
	r.place(Vector3(21.31,.03,-301.76),PI,-.1)
	q.look(m.borrower.HALL)
	r.use()
	advance(95)
	await shoot("hall")
	stage_frame(32)
	r.place(Vector3(29.87,.04,-194.),0.,-.1)
	q.look(m.borrower.INDEX)
	r.use()
	advance(34)
	await shoot("register")
	stage_frame(33)
	r.place(Vector3(29.9,.04,-179.2),PI,0.)
	q.look(m.borrower.WATCH+Vector3.UP)
	advance(65)
	await shoot("watch")
	stage_frame(34)
	r.use()
	m.borrower.offset=0
	advance(22)
	r.use()
	await shoot("stamp")
	stage_frame(35)
	r.use()
	advance(280)
	await shoot("chat")
	g.command("chapters")
	await shoot("marks")
	g.command("title")
