extends Node3D
# The two carts are physical props on the existing campus. Camera 04 borrows
# that same world while the tape is cued, and stops rendering between seeks.
const KIT=preload("res://Models/Relay.glb")
const BOX=Vector3(194.60,.034,-27.37)
const TV=Vector3(31.52,.032,-156.89)
const DESK=Vector3(18.669,.851,-307.654)
const BED=Vector3(18.81,2.03,-305.42)
const DOOR=Vector3(21.22,1.04,-303.21)
const SEAM=Vector3(21.91,1.11,-309.18)
const CLIP=Vector3(51.336,1.722,-111.47)
const TRACE=[DESK,BED,DOOR]
const RUN=[Vector3(34.38,.06,-166.1),Vector3(29.83,.06,-184.46),Vector3(28.83,.06,-201.),Vector3(13.3,.06,-209.5),Vector3(13.37,.06,-228.),Vector3(13.4,.06,-247.),Vector3(13.,.06,-260.),Vector3(13.1,.06,-281.8),Vector3(13.2,.06,-300.7),Vector3(21.3,.06,-301.4)]
var f
var kit:Node3D
var tag:Node3D
var coil:Node3D
var receiver:Node3D
var paper:Node3D
var labels:Array[Label3D]=[]
var lead:StandardMaterial3D
var phone_light:OmniLight3D
var hall_light:OmniLight3D
var screen_light:OmniLight3D
var dorm_light:OmniLight3D
var indicator:Array[OmniLight3D]=[]
var blister:OmniLight3D
var streaks:Node3D
var suspended:Node3D
var stain:Label3D
var pin_glow:OmniLight3D
var room_glow:OmniLight3D
var prop_key:Node3D
var glimpse:Node3D
var clues:Array[Node3D]=[]
var crease:Node3D
var dark_hand:Node3D
var spectral_key:Node3D
var catchlight:OmniLight3D
var camera_feed:SubViewport
var frame:Texture2D

func mesh(id:String,parent:Node3D,at:Vector3) -> Node3D:
	var prop:Node3D=kit.get_node(id).duplicate()
	parent.add_child(prop)
	prop.position=at
	prop.show()
	return prop

func build(field) -> void:
	f=field
	kit=KIT.instantiate()
	add_child(kit)
	f.src.w.paint.coat(kit)
	kit.hide()
	f.gate_beam.light_energy=.48
	f.rear.light_energy=.4
	f.double.hide()
	f.slip.hide()
	f.rail_hand.hide()
	f.cut_lip.show()
	lead=f.s.pigment("a02212",.41)
	tag=mesh("DormTag",f.register,Vector3(-.041,1.395,.22))
	tag.rotation.x=-1.08
	tag.scale=Vector3.ONE*1.32
	prop_key=mesh("DormTag",f.wrist,Vector3(-.014,-.009,.069))
	prop_key.scale=Vector3.ONE*.88
	prop_key.rotation=Vector3(.44,PI,.33)
	prop_key.hide()
	f.label(tag,"D1-104",Vector3(.061,-.042,.011),.021,"231710")
	var previous:=Vector3(227.03,1.35,-25.42)
	for point in [Vector3(226.64,.067,-25.25),Vector3(221.24,.064,-24.63),Vector3(213.2,.068,-24.95),Vector3(206.15,.069,-26.4),Vector3(198.12,.061,-27.09),Vector3(195.2,.062,-27.55),BOX+Vector3(0,.56,0)]:
		f.bar(self,previous,point,.014,lead)
		previous=point
	for p in [BOX,TV]:
		var cart:=mesh("AvCart",self,p)
		cart.rotation.y=PI*.5 if p==BOX else -.84
		f.src.solid(cart,Vector3(0,.58,0),Vector3(1.08,1.16,.63))
		if p==BOX:
			var unit:=mesh("LineUnit",cart,Vector3.UP*1.048)
			receiver=mesh("Receiver",unit,Vector3(-.284,.227,.196))
			receiver.rotation.z=-.16
			coil=mesh("Spool",cart,Vector3(.234,.79,0.))
			for j in 3:
				labels.append(f.label(unit,"0%d"%(j+1),Vector3(.048+.176*(j-1),.288,.135),.041,"311f19"))
			phone_light=f.s.spot(cart,Vector3(.18,1.88,.74),"ffb26e",5.65,2.15)
			f.label(cart,"TRỰC ĐÊM",Vector3(-.265,.77,.227),.044)
		else:
			var monitor:=mesh("ReviewDeck",cart,Vector3.UP*1.046)
			var phosphor:Material=f.s.pigment("28464a",.8)
			f.box(monitor,Vector3(-.055,.368,.25),Vector3(.593,.43,.003),phosphor)
			for j in 13:f.box(monitor,Vector3(-.055,.17+j*.033,.253),Vector3(.593,.004,.002),f.rubber)
			f.label(monitor,"CAM  04",Vector3(-.05,.36,.258),.047,"d8fff0")
			screen_light=f.s.spot(cart,Vector3(-.08,1.65,.54),"8bdccd",6.9,2.3)
	paper=f.node(f.crew.get_node("Chest/Arm-1/Hand"),Vector3(0.,-.303,.089))
	f.box(paper,Vector3.ZERO,Vector3(.228,.162,.003),f.stripe)
	paper.rotation.x=.95
	paper.rotation.z=.2
	f.label(paper,"TÀI",Vector3(0,.011,.004),.042,"391f16")
	hall_light=f.s.spot(self,Vector3(101.97,1.94,-89.31),"ffc38b",4.8,1.11)
	blister=f.s.spot(self,Vector3(61.48,1.65,-109.4),"ffcba6",6.,.0)
	# A clothesline of returned exam slips. One clip is still bare.
	streaks=f.node(self,Vector3(52.77,0,-111.47))
	var left:=Vector3(-5.48,2.2,0)
	for i in [-1,1]:f.bar(streaks,Vector3(5.48*i,0,0),Vector3(5.48*i,2.23,0),.021,f.metal)
	for i in 40:
		var point:=Vector3(-5.2+i*.269,2.18-sin(PI*i/39.)*.35,0)
		f.bar(streaks,left,point,.006,lead)
		left=point
		f.box(streaks,point,Vector3(.016,.064,.026),f.metal)
		if i==14:continue
		var slip:Node3D=f.box(streaks,point-Vector3.UP*.146,Vector3(.199,.28,.004),f.stripe)
		slip.rotation.z=sin(i*6.11)*.076
		slip.rotation.y=sin(i*2.36)*.19
		f.label(slip,"%02d"%(i+1),Vector3(0,.024,.004),.054,"623527")
	f.bar(streaks,left,Vector3(5.48,2.2,0),.006,lead)
	pin_glow=f.s.spot(streaks,Vector3(-1.43,1.56,.91),"f19568",5.45,.93)
	suspended=mesh("StainedSlip",self,CLIP)
	f.label(suspended,"014",Vector3(0,.063,.002),.047,"87332a")
	stain=f.label(suspended,"D1-104",Vector3(0,.003,-.002),.031,"7c1513")
	stain.rotation.y=PI
	suspended.hide()
	for j in RUN.size():
		var pos:Vector3=RUN[j]+Vector3(1.45 if j%2 else -1.45,0.,0.)
		var foot:Node3D=f.node(self,pos)
		f.box(foot,Vector3.UP*.12,Vector3(.135,.243,.144),f.rubber)
		f.box(foot,Vector3.UP*.252,Vector3(.134,.051,.139),f.live)
		indicator.append(f.s.spot(foot,Vector3.UP*.38,"f6bc72",5.74,0.))
	build_dorm()
	kit.queue_free()

func build_dorm() -> void:
	dorm_light=f.s.spot(self,Vector3(20.39,2.42,-306.36),"a2d4d8",5.8,.0)
	catchlight=f.s.spot(self,DESK+Vector3(.38,.33,.23),"89c8ca",2.28,.0)
	dark_hand=f.src.cast.get_node("Reach").duplicate()
	add_child(dark_hand)
	dark_hand.scale=Vector3.ONE*1.28
	dark_hand.hide()
	glimpse=f.node(self,Vector3(21.24,.063,-302.56))
	for j in [-1,1]:
		var shoe:=mesh("WetSlide",glimpse,Vector3(.112*j,.015,0))
		shoe.rotation.y=-.12*j
		shoe.rotation.y+=PI
	for j in 5:
		f.s.imprint(glimpse,Vector3(.112 if j%2 else -.112,.016,.06+j*.354),f.s.SOLE,Vector2(.11,.28),"8cb9baa1",PI)
	glimpse.hide()
	for p in TRACE:
		var clue:Node3D=f.node(self,p)
		clues.append(clue)
		clue.hide()
	f.box(clues[0],Vector3(.08,.025,.179),Vector3(.135,.005,.113),f.stripe)
	for j in 4:
		var point:=Vector3(.04,0,j*.032)
		f.bar(clues[1],point,point+Vector3(.235,-.081,.03),.005,lead)
	f.box(clues[2],Vector3(.12,-.957,-.164),Vector3(.242,.006,.17),f.stripe)
	crease=f.node(self,SEAM)
	mesh("NightDoor",crease,Vector3.ZERO)
	f.label(crease,"D1-104",Vector3(0,.864,.06),.064,"c6c3a4")
	var lit:Material=f.s.pigment("ff9949",.88)
	room_glow=f.s.spot(crease,Vector3(.41,.09,.31),"f99a55",2.65,.5)
	for x in [-.51,.51]:
		f.bar(crease,Vector3(x,-1.05,0),Vector3(x,1.12,0),.009,lit if x>0 else f.rubber)
	f.bar(crease,Vector3(-.51,1.12,0),Vector3(.51,1.12,0),.008,lit)
	f.bar(crease,Vector3(-.51,-1.022,0),Vector3(.51,-1.022,0),.012,lit)
	spectral_key=mesh("DormTag",crease,Vector3(.392,0,.083))
	spectral_key.scale=Vector3.ONE*1.12
	crease.hide()

func open_feed() -> void:
	if not camera_feed and DisplayServer.get_name()!="headless":
		camera_feed=SubViewport.new()
		camera_feed.size=Vector2i(832,528)
		camera_feed.render_target_update_mode=SubViewport.UPDATE_DISABLED
		add_child(camera_feed)
		camera_feed.world_3d=get_world_3d()
		var cam:=Camera3D.new()
		camera_feed.add_child(cam)
		cam.fov=52.
		cam.global_position=Vector3(21.78,2.53,-305.09)
		cam.look_at(Vector3(18.7,1.2,-306.94))
		cam.current=true
		frame=camera_feed.get_texture()
	dorm_light.light_energy=1.2
	catchlight.light_energy=.84
	seek(8)

func seek(index:int,through:=0.) -> void:
	dark_hand.visible=index in [3,4,5] or through>0.
	var amount:float=clampf(1.-absf(index-4.)*.77,.0,1.)
	dark_hand.position=Vector3(18.56+.44*amount,2.18-.17*amount,-305.33-.25*amount)
	dark_hand.rotation=Vector3(.72,1.49,-.14)
	if through>0. and camera_feed:
		var cam:=camera_feed.get_camera_3d()
		var to_lens:=cam.global_position+cam.global_basis*Vector3(-.024,-.108,-.533)
		dark_hand.position=dark_hand.position.lerp(to_lens,through)
		var base:=Quaternion.from_euler(Vector3(.72,1.49,-.14))
		var pressed:=cam.global_basis*Basis.from_euler(Vector3(-1.39,.02,-.28))
		dark_hand.quaternion=base.slerp(pressed.get_rotation_quaternion(),through)
	if camera_feed:camera_feed.render_target_update_mode=SubViewport.UPDATE_ONCE

func close_feed() -> void:
	f.double.hide()
	dark_hand.hide()
	dorm_light.light_energy=0.
	catchlight.light_energy=0.
	if camera_feed:
		camera_feed.render_target_update_mode=SubViewport.UPDATE_DISABLED
		camera_feed.queue_free()
		camera_feed=null
		frame=null

func road(ch) -> void:
	var p:Vector3=ch.h.position
	var t:float=ch.a.signal_clock
	if p.x>151.:
		phone_light.light_energy=1.73+.65*sin(t*3.)
		receiver.position.y=.227+.093*float(ch.c.state in ["listen","line"])
		coil.rotation.x=t*.66
	if p.distance_to(f.MIX)<15.:
		var turn:=atan2(p.x-f.crew.position.x,p.z-f.crew.position.z)
		f.crew.rotation.y=lerp_angle(f.crew.rotation.y,turn,.28)
		f.pose(f.crew,.0,.0,.0,.41+.05*sin(t*3.2),ch.h.camera.global_position)
		var body:=f.crew.get_node("Chest") as Node3D
		body.rotation.z=.094+.009*sin(t*4.)
		body.rotation.x=.21+.018*sin(t*3.5)
		body.get_node("Head").rotation.z=-.16
		body.get_node("Head").rotation.x-=.21
		body.get_node("Arm1").rotation=Vector3(-.39,.12,.23)
		body.get_node("Arm1/Hand").rotation=Vector3(-1.73,-.52,-.44)
		body.get_node("Arm-1").rotation.x=-.77
		body.get_node("Arm-1/Hand").rotation.x=-.89
		f.crew.get_node("Leg1").rotation.x=-.17
		f.crew.get_node("Leg1/Shin").rotation.x=.37
		paper.visible=ch.r.mark<=25
	if ch.c.state in ["library","reverse","imprint","monitor"] and p.distance_to(streaks.position)<16.:
		streaks.rotation.x=-.045+sin(t*3.14)*.036
		blister.light_energy=1.27
		pin_glow.light_energy=.81+.29*sin(t*3.)
		suspended.rotation.z=.07*sin(t*2.88)
		suspended.rotation.x=-.18+.08*sin(t*1.4)
	if p.distance_to(TV)<25.:
		screen_light.light_energy=1.59+(.0 if ch.g.settings.reduced else .31*sin(t*13.1))
	if ch.r.mark>=28:
		for j in RUN.size():
			var energy:=1.-smoothstep(13.,36.,p.distance_to(RUN[j]))
			indicator[j].light_energy=energy*(1.47+.32*sin(t*2.+j))

func room(ch) -> void:
	var t:float=ch.a.signal_clock
	var end:bool=ch.found==7
	var triggered:bool=ch.pulse_left>.0
	dorm_light.light_energy=.56+.08*sin(t*2.1)
	catchlight.light_energy=.56 if not end else .0
	crease.visible=end
	glimpse.visible=ch.answer!="" and (not end or ch.visits%2==0)
	for j in 3:clues[j].visible=ch.found&(1<<j)!=0 or (triggered and ch.clue()==j)
	if end:
		room_glow.light_energy=.53+.58*ch.pulse_left+.11*sin(t*4.12)
		spectral_key.visible=ch.visits>0
		spectral_key.rotation.z=.14*sin(t*1.86)+.94*ch.pulse_left
		f.double.visible=ch.visits%3==2
		if f.double.visible:
			f.double.position=Vector3(21.23,.04,-301.46)
			f.double.rotation.y=PI
			f.pose(f.double,0.,0.,0.,.38, ch.h.camera.global_position)
		dark_hand.visible=ch.visits%3==1
		dark_hand.position=SEAM+Vector3(.456,.123,.09+ch.pulse_left*.065)
		dark_hand.rotation=Vector3(-.3,-.81,-.13)
	else:
		dark_hand.visible=ch.answer=="quiet" and ch.found&2==0
		dark_hand.position=BED+Vector3(.167,-.038+.018*sin(t*2.),-.18)
		dark_hand.rotation=Vector3(.89,1.47,.08)

func open_eye(ch) -> void:
	open_feed()
	dark_hand.hide()
	if camera_feed:
		var cam:=camera_feed.get_camera_3d()
		cam.global_position=Vector3(21.24,1.62,-303.58)
		cam.fov=65.
		cam.look_at(Vector3(20.49,1.25,-307.31))
		camera_feed.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	reposition(ch)

func reposition(ch) -> void:
	glimpse.hide()
	var seat:int=ch.turns%4
	f.double.visible=seat!=3
	f.double.position=[Vector3(19.63,.05,-307.49),Vector3(21.37,.05,-307.14),Vector3(20.82,.04,-305.46),Vector3.ZERO][seat]
	f.double.rotation.y=[-1.67,2.92,.49,.0][seat]
	dark_hand.visible=seat==3
	dark_hand.position=BED+Vector3(.183,-.07,-.16)
	dark_hand.rotation=Vector3(.82,1.47,.08)
	spectral_key.show()

func watch(ch,_dt:float) -> void:
	var t:float=ch.c.t
	var seat:int=ch.turns%4
	var observer:=Vector3(21.24,1.62,-303.58)
	var gaze:Vector3=observer if seat==2 or ch.last_given else DESK
	var sink:=.74 if seat==0 else .0
	f.pose(f.double,.0,.0,sink,.16+.14*sin(t*1.42),gaze)
	f.double.get_node("Chest/Head").rotation.z=.12+.016*sin(t*1.96)
	if seat==3:
		dark_hand.position.y=BED.y-.12+.052*sin(t*2.24)
	catchlight.light_energy=.58+.17*sin(t*2.)
	dorm_light.light_energy=.78 if ch.g.settings.reduced else .81+.14*sin(t*2.1)-.54*ch.reply_hold
	if ch.reply_hold>0. and ch.reply_hold<=_dt:
		f.src.g.audio.located("page",SEAM,-3.,.8)
