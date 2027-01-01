extends Node3D
# All props share the campus's metre grid. The route stays outdoors and
# never rebuilds a room. F1 / Viet Duc / pitch / parking roofs / gate F.
const KIT=preload("res://Models/Relay.glb")
const AID=Vector3(98.,.025,-90.1)
const HANDLE=Vector3(94.2,.05,-87.47)
const MIX=Vector3(103.2,.024,-90.47)
const CUT=Vector3(143.,.016,19.2)
const GATE=Vector3(227.36,.026,-25.64)
const GRILLE=Vector3(231.52,.03,-28.03)
const BIKES=[Vector3(160.,.03,14.),Vector3(171.,.03,14.),Vector3(181.,.03,14.)]
const DEAD_PA=4
var rail_hand:Node3D
var wrist:Node3D
var palm:Node3D
var lids_skin:Array[Node3D]=[]
var cut_lip:Node3D
var half_shape:=-1
var full_shape:=-1
var device:Node3D
var motion_age:=1.
const PA=[Vector3(109.,.03,-85.),Vector3(134.8,.03,-85.),Vector3(141.4,.03,-67.),Vector3(147.65,.03,-42.),Vector3(141.3,.03,-22.),Vector3(148.5,.03,-1.),Vector3(140.3,.03,11.5)]
const LEAD=[Vector3(44.3,.03,-65.6),Vector3(59.5,.03,-79.37),Vector3(69.3,.03,-85.23),Vector3(82.,.03,-88.41),Vector3(94.1,.03,-87.5)]
var kit:Node3D
var src
var s
var crew:Node3D
var double:Node3D
var cabinet:Node3D
var crank:Node3D
var pump:Node3D
var pole_lights:Array[OmniLight3D]=[]
var pilot:OmniLight3D
var beacon:OmniLight3D
var plugs:Array[Node3D]=[]
var breaker:Node3D
var cabinet_lamp:OmniLight3D
var keys:Node3D
var lids:Array[Node3D]=[]
var brakes:Array[OmniLight3D]=[]
var receiver:Node3D
var slip:Node3D
var gate_lamp:OmniLight3D
var gate_beam:OmniLight3D
var copy_ink:Node3D
var handprint:Node3D
var rack:Node3D
var rear:Node3D
var grill:Node3D
var flash:OmniLight3D
var feedback_hand:Node3D
var caught_hand:Node3D
var ticket:Node3D
var register:Node3D
var metal:Material
var plastic:Material
var amber:Material
var stripe:Material
var live:Material
var rubber:Material
var moved:=0.
var last_step:=-1
var elapsed:=0.
var pace:=0.

func node(parent:Node3D, pos:=Vector3.ZERO) -> Node3D:
	return src.group(parent,pos)

func mesh(name_:String,parent:Node3D,at:=Vector3.ZERO) -> Node3D:
	var item:Node3D=kit.get_node(name_).duplicate()
	parent.add_child(item)
	item.name=name_
	item.position=at
	item.show()
	return item

func box(parent:Node3D, at:Vector3, size_:Vector3, mat:Material) -> MeshInstance3D:
	return s.block(parent,at,size_,mat)

func label(parent:Node3D, value:String, at:Vector3, size_:float, color:="fce4ae") -> Label3D:
	return src.title(parent,value,at,size_,color)

func bar(parent:Node3D,a:Vector3,b:Vector3,rad:float,mat:Material) -> MeshInstance3D:
	var shape:=CylinderMesh.new()
	shape.height=a.distance_to(b)
	shape.top_radius=rad
	shape.bottom_radius=rad
	shape.radial_segments=9
	var pipe:MeshInstance3D=s.prop(parent,shape,mat,(a+b)*.5)
	pipe.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return pipe

func lead(a:Vector3,b:Vector3) -> void:
	var d:=a.distance_to(b)
	var count:=ceili(d/2.7)
	var prev:=a
	var side:=(a-b).cross(Vector3.UP).normalized()
	for i in range(1,count+1):
		var u:=float(i)/count
		var p:=a.lerp(b,u)+side*.27*sin(2.*TAU*u)
		bar(self,prev,p,.024,rubber)
		bar(self,prev.lerp(p,.23),prev.lerp(p,.42),.026,amber)
		prev=p

func actor(shadow:bool) -> Node3D:
	var root:=node(self)
	var body:=mesh("Coat" if shadow else "Polo",root,Vector3.UP*.863)
	body.name="Chest"
	var head:=mesh("Hood" if shadow else "CrewHead",body,Vector3.UP*.568)
	head.name="Head"
	if not shadow:
		cut_lip=mesh("Bruise",head)
		cut_lip.hide()
		for side in [-1,1]:
			var lid:=mesh("LidSkin",head,Vector3(side*.034,.112,.104))
			lid.rotation.y=side*.45
			lids_skin.append(lid)
	for side in [-1,1]:
		var upper:=mesh("RainArm" if shadow else "Arm",body,Vector3(side*(.208 if shadow else .195),.465,0))
		upper.name="Arm"+str(side)
		var hand:=mesh("RainHand" if shadow else "Hand",upper,Vector3.DOWN*.298)
		hand.name="Hand"
		var thigh:=mesh("Thigh",root,Vector3(.098*side,.86,0))
		thigh.name="Leg"+str(side)
		mesh("Shin",thigh,Vector3(0,-.424,.008))
	return root

func pose(person:Node3D, gait:float, speed:float, seated:float, reach:float, gaze:Vector3) -> void:
	var body:Node3D=person.get_node("Chest")
	var bounce:=.023*absf(sin(gait))*speed
	body.position.y=.859+bounce-.651*seated
	body.rotation=Vector3(.042+.088*speed-.31*seated+.18*reach+.012*sin(elapsed*3.),.11*sin(gait)*speed,.086*seated)
	var toward:=person.to_local(gaze)
	var head:Node3D=body.get_node("Head")
	head.rotation.y=clampf(atan2(toward.x,toward.z),-.69,.69)
	head.rotation.x=clampf((1.58-toward.y)*.32,-.24,.36)+.21*seated+.036*sin(elapsed*1.77)
	for side in [-1,1]:
		var leg:Node3D=person.get_node("Leg"+str(side))
		var a:float=side*sin(gait)*speed
		var bent:=maxf(.0,cos(gait)*side)*speed
		leg.position.y=body.position.y
		leg.rotation=Vector3(lerpf(-.45*a-.4*bent,-1.44 if side<0 else -1.83,seated),0.,side*(.052+.13*seated))
		leg.get_node("Shin").rotation.x=lerpf(.62*bent,.22 if side<0 else .91,seated)
		var arm:Node3D=body.get_node("Arm"+str(side))
		var cue:=reach if side<0 else .0
		arm.rotation=Vector3(.39*a-.17-cue*1.15+seated*(.58 if side>0 else -.58),0,side*(.122+.18*seated))
		arm.get_node("Hand").rotation.x=-.23-.37*speed+.15*seated-.22*cue

func pole(p:Vector3,number:int) -> OmniLight3D:
	var root:=node(self,p)
	for j in 3:
		var d:=Vector3(.44,0,0).rotated(Vector3.UP,TAU*j/3.)
		bar(root,d,Vector3.UP*.61,.027,metal)
	bar(root,Vector3.ZERO,Vector3.UP*2.17,.033,metal)
	bar(root,Vector3.UP*1.41,Vector3.UP*1.64,.047,amber)
	var head:=mesh("Horn",root,Vector3.UP*2.12)
	head.rotation.y=-1.1 if number%2 else 1.1
	head.rotation.x=.19
	box(root,Vector3.UP*1.25,Vector3(.32,.25,.14),plastic)
	label(root,"F  /  %02d"%number,Vector3(0,1.24,.075),.061)
	if number==DEAD_PA+1:
		head.rotation.x=1.19
		box(root,Vector3.UP*1.8,Vector3(.121,.061,.123),rubber)
		for side in [-1,1]:
			box(root,Vector3(0,1.55,-.09),Vector3(.49,.056,.04),stripe).rotation.z=side*.78
	else:box(root,Vector3.UP*1.8,Vector3(.121,.061,.123),live)
	return s.spot(root,Vector3(.0,1.72,.26),"ffb030",4.8,.65)

func build(base,chosen:int,kept:bool) -> void:
	src=base
	s=base.s
	kit=KIT.instantiate()
	add_child(kit)
	src.w.paint.coat(kit)
	kit.hide()
	metal=s.pigment("626965")
	metal.metallic=.51
	plastic=s.pigment("242f32")
	rubber=s.pigment("17191c")
	amber=s.pigment("ee8b21",.32)
	stripe=s.pigment("d3cca1",.17)
	live=s.pigment("ff9431",2.31)
	pilot=pole(LEAD[0],0)
	for i in range(1,LEAD.size()):
		lead(LEAD[i-1],LEAD[i])
		if i<4:
			var p:Vector3=LEAD[i]
			box(self,p+Vector3.UP*.065,Vector3(.27,.13,.31),rubber)
			box(self,p+Vector3.UP*.14,Vector3(.13,.035,.23),live)
			s.spot(self,p+Vector3.UP*.28,"f6ae53",2.8,1.15)
	crew=actor(false)
	crew.position=AID+Vector3(-.69,0,-.69)
	crew.rotation.y=.67
	flash=s.spot(crew,Vector3(-.58,.47,.35),"bee1f8",5.,1.12)
	pose(crew,0.,0.,1.,0.,HANDLE)
	install_rig()
	wrist=node(self)
	wrist.hide()
	palm=src.cast.get_node("TaiReach").duplicate()
	wrist.add_child(palm)
	var hand:=palm as MeshInstance3D
	half_shape=hand.find_blend_shape_by_name("TaiHalf")
	full_shape=hand.find_blend_shape_by_name("TaiGrip")
	hand.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	device=mesh("Radio",wrist,Vector3(0,-.037,.058))
	device.rotation=Vector3(-1.05,PI,0.)
	device.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in PA.size():
		pole_lights.append(pole(PA[i],i+1))
	install_field()
	install_bikes(chosen)
	install_gate(kept)
	kit.queue_free()

func install_rig() -> void:
	var jack:=node(self,AID)
	cabinet=mesh("Cabinet",jack)
	cabinet.rotation.z=-.17
	cabinet.position=Vector3(.1,.093,0.)
	src.solid(jack,Vector3(.11,.48,0),Vector3(.76,.96,.61))
	box(jack,Vector3(-.29,.034,.33),Vector3(.31,.062,.34),metal)
	bar(jack,Vector3(-.29,.06,.32),Vector3(-.29,.255,.32),.065,amber)
	pump=node(jack,Vector3(-.29,.143,.36))
	bar(pump,Vector3.ZERO,Vector3(0.,0.,.74),.028,metal)
	bar(pump,Vector3(0.,0,.56),Vector3(0,0,.77),.036,amber)
	pump.hide()
	crank=node(self,HANDLE)
	bar(crank,Vector3(-.29,.009,-.24),Vector3(.25,.009,.218),.032,metal)
	bar(crank,Vector3(.17,.009,.152),Vector3(.305,.009,.28),.039,amber)
	for i in 3:
		var ring:=TorusMesh.new()
		ring.inner_radius=.24+i*.052
		ring.outer_radius=.279+i*.052
		s.prop(crank,ring,rubber,Vector3(.49,.0,-.13))
	s.spot(self,HANDLE+Vector3.UP*.34,"ffad4a",1.9,.96)
	beacon=s.spot(self,AID+Vector3(-.57,2.34,1.42),"ffbf7c",7.,2.73)
	rack=node(self,MIX)
	src.solid(rack,Vector3(0,.55,0),Vector3(1.56,1.12,.69))
	box(rack,Vector3(0,.61,0),Vector3(1.55,1.21,.69),rubber)
	box(rack,Vector3(0,1.36,0),Vector3(1.63,.52,.31),plastic)
	for side in [-1,1]:
		box(rack,Vector3(.78*side,.836,.14),Vector3(.047,1.63,.062),metal)
	for j in 11:
		var x:float=(j-5)*.109
		box(rack,Vector3(x,.84,.354),Vector3(.023,.38,.022),metal)
		box(rack,Vector3(x,.84+.11*sin(j*4.),.375),Vector3(.061,.035,.032),stripe)
		box(rack,Vector3(x,1.086,.363),Vector3(.031,.019,.021),live)
	for i in 3:
		var p:=Vector3((i-1)*.353,1.368,.184)
		var plug:=node(rack,p)
		bar(plug,Vector3.ZERO,Vector3.BACK*.135,.044,amber)
		bar(plug,Vector3.BACK*.125,Vector3(.064,-.61,.33),.012,rubber)
		label(rack,str(i+1),p+Vector3(0,.13,0),.073)
		plugs.append(plug)
	label(rack,"F1   /   ĐỘI ÂM THANH",Vector3(0,.484,.353),.099)
	label(rack,"THỬ LOA     •     GIẢI BÓNG ĐÁ",Vector3(0,.339,.354),.063)
	receiver=mesh("Radio",rack,Vector3(.62,1.327,.247))
	label(receiver,"N. 01",Vector3(0,.038,.038),.021)
	s.spot(rack,Vector3(0,1.81,.817),"8bdad8",4.9,1.9)
	lead(MIX+Vector3(.74,0,.54),PA[0])
	for i in range(1,PA.size()):lead(PA[i-1],PA[i])
	lead(PA[-1],CUT)
	# The proctor is visible in the opening between F1 and Việt Đức.
	feedback_hand=s.hand(src.g,self,MIX+Vector3(.26,1.48,.384),1.)
	feedback_hand.hide()

func install_field() -> void:
	var root:=node(self,CUT)
	root.rotation.y=PI
	src.solid(root,Vector3(0.,.89,0),Vector3(.81,1.78,.38))
	for side in [-1,1]:bar(root,Vector3(.27*side,0,0),Vector3(.27*side,2.1,0),.043,metal)
	box(root,Vector3(0,1.232,0),Vector3(.843,1.144,.38),plastic)
	box(root,Vector3(0,1.71,.214),Vector3(.71,.061,.037),live)
	label(root,"LOA SÂN",Vector3(0.,1.527,.207),.1)
	label(root,"NGẮT",Vector3(-.22,.907,.22),.052)
	breaker=node(root,Vector3(0.,1.18,.269))
	bar(breaker,Vector3(-.154,0.,0.),Vector3(.154,0.,0.),.067,metal)
	bar(breaker,Vector3.ZERO,Vector3(0,.25,.23),.036,rubber)
	bar(breaker,Vector3(-.212,.25,.23),Vector3(.212,.25,.23),.051,amber)
	cabinet_lamp=s.spot(root,Vector3(0.,2.04,.68),"f9a538",6.,2.31)
	keys=node(root,Vector3(.324,1.205,.267))
	for j in 3:
		var arm:=node(keys)
		arm.rotation.z=(j-1)*.4
		box(arm,Vector3(0,-.074,0),Vector3(.013,.15,.021),metal)
		box(arm,Vector3(.011,-.133,0),Vector3(.044,.02,.021),stripe)
	box(keys,Vector3.ZERO,Vector3(.076,.07,.029),amber)

func install_bikes(chosen:int) -> void:
	for i in 3:
		var bike:=mesh("Bike",self,BIKES[i])
		src.solid(bike,Vector3(.0,.51,0),Vector3(.545,1.02,1.86))
		var plate:=label(bike,"F1 • 0"+str(i+1),Vector3(0,.601,-.831),.039,"262627")
		plate.rotation.y=PI
		var lid:=mesh("Lid",bike,Vector3(0,1.054,-.516))
		lids.append(lid)
		var badge:=label(lid,"ÂM THANH  /  "+str(i+1),Vector3(0,.08,-.191),.047)
		badge.rotation=Vector3(-PI/2,PI,0)
		brakes.append(s.spot(bike,Vector3(0,.862,-1.12),"ff210d",3.4,.59))
		s.spot(bike,Vector3(-.15,2.27,-.66),"bad9d1",4.3,1.27)
		if i==chosen:
			var handset:=mesh("Radio",bike,Vector3(-.09,.902,-.722))
			handset.rotation=Vector3(-1.36,PI,0.)
			label(handset,"NHÂN",Vector3(0,.037,.038),.018)
			box(bike,Vector3(.092,.886,-.624),Vector3(.097,.044,.154),plastic)
			ticket=box(bike,Vector3(.116,.933,-.821),Vector3(.156,.005,.134),stripe)
			var num:=label(ticket,"CỔNG F  /  014",Vector3(0,.004,0),.024,"641f12")
			num.rotation=Vector3(-PI/2,PI,0)
			handprint=s.hand(src.g,bike,Vector3(-.02,1.02,-.795),.96)
			handprint.hide()
		for j in [-2,-1,1,2]:
			var extra:=mesh("Bike",self,BIKES[i]+Vector3(.95*j,0,.19*sin(j*3.)))
			extra.rotation.y=.14*sin(i*j*3.)
			mesh("Lid",extra,Vector3(0,1.054,-.516))
			src.solid(extra,Vector3(0,.51,0),Vector3(.51,1.02,1.81))

func install_gate(kept:bool) -> void:
	register=node(self,GATE)
	register.rotation.y=-PI/2
	src.solid(register,Vector3(0,.64,0),Vector3(1.,1.28,.68))
	box(register,Vector3(0,.674,0),Vector3(1.1,1.31,.654),plastic)
	box(register,Vector3(0,1.322,0),Vector3(.96,.024,.583),stripe)
	box(register,Vector3(0,1.478,-.25),Vector3(.871,.303,.206),rubber)
	label(register,"KIỂM VÉ     ·     CỔNG F",Vector3(0,1.498,-.142),.071)
	box(register,Vector3(0,1.395,-.122),Vector3(.41,.029,.04),metal)
	slip=box(register,Vector3(0,1.358,-.05),Vector3(.241,.016,.14),stripe)
	copy_ink=s.imprint(register,Vector3(.238,1.348,.078),s.PALM,Vector2(.142,.194),"8c1d11")
	copy_ink.hide()
	gate_lamp=s.spot(register,Vector3(0,1.883,.39),"a0f4dd",4.34,1.65)
	grill=node(self,GRILLE)
	# Temporary crowd barrier inside the actual perimeter at the closed gate.
	grill.rotation.y=-1.825
	for i in range(-14,15):
		var x:=float(i)*.2
		bar(grill,Vector3(x,.096,0),Vector3(x,2.,0),.017,metal)
	for y in [.26,1.89]:bar(grill,Vector3(-2.83,y,0),Vector3(2.83,y,0),.035,metal)
	src.solid(grill,Vector3(0,1.,0),Vector3(5.6,2.,.055))
	rail_hand=s.hand(src.g,grill,Vector3(0,1.32,.05),1.21)
	rail_hand.hide()
	double=actor(true)
	double.rotation.y=grill.rotation.y
	double.position=grill.to_global(Vector3(0,0,-.54))
	if kept:
		var seal:Node3D=s.decal(double.get_node("Chest/Head"),Vector3(0,.156,.241),Vector2(.059,.184),s.GLYPH,Color.WHITE)
		seal.rotation.x=-.11
	else:
		caught_hand=s.hand(src.g,double.get_node("Chest/Arm1/Hand"),Vector3(.0,-.256,.022),.99)
	gate_beam=s.spot(grill,Vector3(.19,1.49,-1.37),"ffd197",6.4,0.)
	rear=s.spot(grill,Vector3(-.73,.49,-.23),"b3e9ed",3.4,0.)
	double.hide()

func touch(with_radio:bool) -> void:
	motion_age=0.
	palm.show()
	device.visible=with_radio

func view_hand(dt:float, camera:Camera3D, reduced:bool) -> void:
	motion_age+=dt
	var age:=motion_age/(.84 if device.visible else .49)
	wrist.visible=age<1.
	if not wrist.visible:return
	var reach:=smoothstep(.0,.34,age)*(1.-smoothstep(.56,1.,age))
	var curl:=smoothstep(.03,.36,age)*(1.-smoothstep(.68,.99,age))
	var amount:=curl if device.visible else .42*curl
	var hand:=palm as MeshInstance3D
	if half_shape>=0:hand.set_blend_shape_value(half_shape,1.-absf(2.*amount-1.))
	if full_shape>=0:hand.set_blend_shape_value(full_shape,maxf(0.,amount*2.-1.))
	var at:=Vector3(-.093,-.13,-.118)
	at+=Vector3(.024,.077,-.052)*reach
	if device.visible:
		device.rotation.x=-1.27+.22*curl
		device.position.y=-.051+.014*curl
	var angle:=.38 if device.visible else .17
	var pose:=Basis.from_euler(Vector3(-angle,PI-.21,.18 if reduced else .36-.24*reach))
	wrist.global_transform=camera.global_transform*Transform3D(pose.scaled(Vector3.ONE*.416),at)

func raise_box(amount:float, compression:float) -> void:
	cabinet.position.y=.094+amount*.247
	cabinet.rotation.z=-.17+amount*.207
	pump.rotation.x=-.74+.69*compression

func actor_tick(dt:float, freed:float, focus:Vector3) -> void:
	elapsed+=dt
	var scramble:=smoothstep(0.,.85,freed)
	var crouch:=1.-smoothstep(.51,1.72,freed)
	var start:=AID+Vector3(-.69,0,-.69)
	var standing:=start+Vector3(-.51,0.,-.55)
	var gap:=MIX+Vector3(-1.41,.0,-.23)-standing
	var move:=clampf((freed-1.72)/3.03,0.,1.)
	var old:=crew.position
	crew.position=start.lerp(standing,scramble)+gap*smoothstep(.0,1.,move)
	var d:=crew.position-old
	pace=lerpf(pace,minf(1.,d.length()/maxf(.0001,dt*1.45)),1.-exp(-dt*12.))
	if d.length()<.14:moved+=d.length()
	var step:=floori(moved/.596)
	if step>last_step and pace>.22:
		src.g.audio.located("step"+str(step%6),crew.position,-11.,1.08)
		last_step=step
	var goal:Vector3=crew.position+d*56. if pace>.29 else focus
	if crouch>.1:goal=AID+Vector3.UP
	if move>.97:goal=MIX+Vector3.UP
	crew.rotation.y=lerp_angle(crew.rotation.y,atan2(goal.x-crew.position.x,goal.z-crew.position.z),1.-exp(-dt*6.))
	pose(crew,moved*PI/.596,pace,crouch,.68*smoothstep(.94,1.,move),focus)
	var chest:Node3D=crew.get_node("Chest")
	var breath:=sin(elapsed*4.8+.21*sin(elapsed*1.61))
	chest.rotation.x+=crouch*(.15+.044*breath)
	chest.position.y+=.012*breath*crouch
	chest.rotation.z+=.09*crouch+.065*pace*sin(moved*5.)
	var blink:=fmod(elapsed+.12*sin(elapsed*.87),3.73)
	for lid in lids_skin:lid.scale.y=.01+.99*smoothstep(.0,.06,blink)*(1.-smoothstep(.078,.17,blink))
	var neck:Node3D=chest.get_node("Head")
	neck.rotation.x+=crouch*(.16+.1*breath)
	neck.rotation.y+=.28*sin(elapsed*2.)*crouch
	flash.light_energy=.42 if freed>0. else 1.06+.96*maxf(0.,sin(elapsed*8.))

func mirror(dt:float, depth:float, lateral:float, player:Vector3, point:float) -> void:
	elapsed+=dt
	var prev:=double.position
	var target:=grill.to_global(Vector3(clampf(lateral,-2.28,2.28),0,-depth))
	double.position=prev.move_toward(target,dt*2.66)
	var dist:=prev.distance_to(double.position)
	moved+=dist
	pace=lerpf(pace,minf(1.,dist/maxf(.001,dt*1.5)),1.-exp(-dt*11.))
	pose(double,moved*PI/.568,pace,.0,point,player)
