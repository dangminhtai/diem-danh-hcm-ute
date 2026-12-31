extends Node3D
# The copied room is built in court coordinates. Walking over its sill never
# cuts the camera or moves the player, even when loading the other side.
const Type=preload("res://Scripts/finishes.gd")
const CAST=preload("res://Models/Carbon.glb")
const Handset=preload("res://Scripts/handset.gd")
const TABLE=Vector3(49.5,.063,-44.95)
const LAST=Vector3(42.,.063,-65.15)
const SILL=Vector3(42.,.063,-68.45)
const SHIFT=SILL-Vector3(21.24,.035,-303.06)
const PHONE=Handset.DESK+SHIFT
const BUNK=Vector3(18.81,.084,-304.996)+SHIFT
const GLASS=SILL+Vector3(0,1.49,0)
const INK="6e1917"
var s
var w
var g
var near_lamp:OmniLight3D
var far_lamp:OmniLight3D
var lapis:Node3D
var last_page:Node3D
var claw:Node3D
var aisle:=Node3D.new()
var rim:OmniLight3D
var watch:OmniLight3D
var bulbs:Array[OmniLight3D]=[]
var seats:Array[Vector3]=[]
var room:Node3D
var door:Node3D
var latch:Node3D
var barrier:StaticBody3D
var outside:Node3D
var hand:Node3D
var grip:Node3D
var cast:Node3D
var palms:Node3D
var cell:Node3D
var screen:OmniLight3D
var cold:OmniLight3D
var bedside:OmniLight3D
var handle:Node3D
var neon:OmniLight3D
var phase:=0.

func group(parent:Node3D, at:Vector3) -> Node3D:
	var node:=Node3D.new()
	parent.add_child(node)
	node.position=at
	return node

func title(parent:Node3D, text:String, pos:Vector3, height:float, ink:String, font:Font=Type.BOLD) -> Label3D:
	var label:=Label3D.new()
	parent.add_child(label)
	label.position=pos
	label.text=text
	label.font=font
	label.font_size=72
	label.pixel_size=height/72.
	label.modulate=Color(ink)
	label.outline_size=0
	label.double_sided=false
	label.alpha_cut=Label3D.ALPHA_CUT_OPAQUE_PREPASS
	return label

func solid(parent:Node3D,pos:Vector3,dim:Vector3) -> StaticBody3D:
	var body:=StaticBody3D.new()
	parent.add_child(body)
	w.box_collider(body,[pos.x,pos.y,pos.z,dim.x,dim.y,dim.z,0.])
	return body

func model(key:String, parent:Node3D, at:Vector3) -> MeshInstance3D:
	var copy:=w.detail_scene.get_node(key).duplicate() as MeshInstance3D
	parent.add_child(copy)
	copy.position=at
	copy.show()
	return copy

func build(ritual) -> void:
	g=ritual.g
	s=ritual.stage_set
	w=g.world
	add_child(aisle)
	cast=CAST.instantiate()
	add_child(cast)
	cast.hide()
	make_table(TABLE,false)
	make_table(LAST,true)
	claw=cast.get_node("Reach").duplicate()
	add_child(claw)
	claw.position=TABLE+Vector3(-.37,.66,.26)
	claw.rotation=Vector3(-1.28,-.04,-.27)
	claw.hide()
	# A narrow passage between the examinees. No invisible blockers across the exits.
	for i in s.faces.size():
		var row:=int(i/3)
		var f:=float(row)/12.
		var spot:=TABLE.lerp(LAST,.117+f*.759)
		var side:float=-1. if (i%3==0 or (i%3==2 and row%2==1)) else 1.
		spot+=Vector3(.937,0,-.348)*side*(1.61+(.98 if i%3==2 else 0.)+.09*sin(i*1.74))
		seats.append(spot)
		var body:Node3D=s.faces[i].get_parent()
		if not body.has_node("Exam"):
			body.add_child(s.pupils.get_child(0).get_node("Exam").duplicate())
		body.position=spot
		body.rotation.y=-side*1.215+.13*cos(i*42.)
		s.faces[i].rotation=Vector3(.69,0,0)
		if i%3!=2:
			s.pool(aisle,spot+Vector3.UP*.015,Vector2(.36,.18),"11171bd1")
	for i in 4:
		var at:=TABLE.lerp(LAST,.14+i*.24)
		var glow:OmniLight3D=s.spot(aisle,at+Vector3.UP*2.75,"91cbd2",6.4,1.47)
		bulbs.append(glow)
		# Damp paper marks a route even with the flashlight off.
		for k in 3:
			var leaf:MeshInstance3D=w.box(aisle,at+Vector3(.39*sin(i*3+k),.023,-.91*k),Vector3(.206,.002,.29),"oldpaper")
			leaf.rotation.y=i*.47+k*.39
	rim=s.spot(aisle,LAST+Vector3(0,2.7,-1.3),"e9c090",8.9,2.6)
	watch=s.spot(aisle,Vector3.ZERO,"e54a28",5.6,0.)
	aisle.hide()

func make_table(at:Vector3, far:bool) -> void:
	var bench:=group(self,at)
	solid(bench,Vector3(0,.398,0),Vector3(1.52,.79,.565))
	for side in [-1.,1.]:
		for z in [-.197,.197]:
			w.box(bench,Vector3(side*.666,.39,z),Vector3(.041,.76,.041),"locker")
		w.box(bench,Vector3(side*.666,.08,0),Vector3(.043,.057,.496),"iron")
	w.box(bench,Vector3(0,.362,-.203),Vector3(1.34,.048,.044),"locker")
	w.box(bench,Vector3(0,.603,-.025),Vector3(1.45,.022,.462),"table")
	w.box(bench,Vector3(0,.685,-.236),Vector3(1.475,.192,.026),"rust")
	w.box(bench,Vector3(0,.777,0),Vector3(1.53,.047,.571),"table")
	w.box(bench,Vector3(0,.759,.28),Vector3(1.531,.011,.013),"rust")
	for i in 16:
		var stain:MeshInstance3D=s.pool(bench,Vector3(-.394+.145*sin(i*41.),.804,.127+.123*cos(i*3.41)),Vector2(.009+.02*(i%3),.012+.009*(i%4)),INK)
		stain.rotation.y=i*.21
	var lamp:=group(bench,Vector3(.56,.801,-.14))
	w.box(lamp,Vector3(0,.017,0),Vector3(.155,.034,.142),"iron")
	w.box(lamp,Vector3(0,.241,0),Vector3(.018,.477,.018),"chrome")
	w.box(lamp,Vector3(-.149,.47,0),Vector3(.311,.022,.025),"chrome")
	var shade:=CylinderMesh.new()
	shade.top_radius=.057
	shade.bottom_radius=.159
	shade.height=.126
	s.prop(lamp,shade,w.paint.material("locker"),Vector3(-.31,.415,0))
	w.box(lamp,Vector3(-.31,.349,0),Vector3(.176,.013,.127),"lampwarm")
	var light:OmniLight3D=s.spot(bench,Vector3(.195,1.085,-.062),"ffd592",3.4,1.06)
	var stack:=group(bench,Vector3(.008,.805,0))
	stack.rotation.y=-.176
	for i in (7 if far else 2):
		var page:MeshInstance3D=w.box(stack,Vector3(0,i*.002,0),Vector3(.29,.002,.384),"paper" if i%2==0 else "manila")
		page.rotation.y=.08*cos(i*3.4)
	var y:=.016 if far else .006
	for row in 9:
		w.box(stack,Vector3(0,y,-.066+.025*row),Vector3(.224,.001,.0015),"binder")
	title(stack,"A5-401" if not far else "LIÊN  2",Vector3(0,y+.002,-.128),.029,"3f3530").rotation.x=-PI/2.
	if far:
		far_lamp=light
		last_page=stack
		s.imprint(bench,Vector3(-.077,.826,.025),s.PALM,Vector2(.117,.194),"7f261acc",-.33)
	else:
		near_lamp=light
		lapis=group(bench,Vector3(-.256,.822,.092))
		model("PickupPen",lapis,-Vector3(31.126,13.363,-13.841))
		lapis.hide()

func seat_row(show_row:bool) -> void:
	aisle.visible=show_row
	s.pupils.visible=show_row
	near_lamp.light_energy=.27 if show_row else 1.02
	far_lamp.light_energy=1.04 if show_row else .52

func watch_class(amount:float, target:Vector3, dt:float) -> void:
	phase+=dt
	for i in s.faces.size():
		var face:Node3D=s.faces[i]
		var body:Node3D=face.get_parent()
		var v:=body.to_local(target)
		var a:=smoothstep(.016*(i%7),.85,amount)
		face.rotation.x=lerpf(.69+.036*sin(i+phase*3.),-.08,a)
		face.rotation.z=.23*a*sin(.04*phase+i*7.4)
		face.rotation.y=lerp_angle(0.,atan2(v.x,v.z),a)
	for b in bulbs:
		b.light_color=Color("91cbd2").lerp(Color("fd8260"),amount)
		b.light_energy=1.58+.21*sin(phase*5.)+.68*amount

func make_room() -> void:
	if room:return
	room=group(self,SHIFT)
	for piece in ["D1_room","D1_desk_props","PickupCoat"]:
		model(piece,room,Vector3.ZERO)
	var walls:=StaticBody3D.new()
	room.add_child(walls)
	for desc in w.chapter.solid:
		if desc[0]>17. and desc[0]<24. and desc[2]<-302.95 and desc[2]>-310. and desc[1]<3.:
			w.box_collider(walls,desc)
	for desc in w.chapter.sign:
		if desc[1]>17. and desc[1]<24. and desc[3]<-302.95:w.paint.sign(room,desc)
	# The original D1 facade stays at the dorm. Only its room has been copied.
	var trim:=group(self,SILL)
	for x in [-.697,.697]:
		w.box(trim,Vector3(x,1.274,0),Vector3(.08,2.558,.197),"locker")
	w.box(trim,Vector3(0,2.52,0),Vector3(1.47,.083,.199),"locker")
	w.box(trim,Vector3(0,2.688,.157),Vector3(1.024,.294,.041),"binder")
	title(trim,"D1-104",Vector3(0,2.68,.182),.172,"eadebe",Type.CONDENSED)
	w.box(trim,Vector3(0,3.06,.211),Vector3(.984,.091,.164),"metal")
	w.box(trim,Vector3(0,3.036,.264),Vector3(.83,.069,.082),"lampcold")
	neon=s.spot(trim,Vector3(.09,2.94,.58),"abd9d8",6.82,2.35)
	cold=s.spot(trim,Vector3(-.34,2.56,-2.1),"9dc4c8",6.1,1.43)
	bedside=s.spot(self,BUNK+Vector3(.4,.42,0),"ffb064",2.45,.18)
	door=group(trim,Vector3(-.651,0,0))
	barrier=solid(door,Vector3(.651,1.24,0),Vector3(1.289,2.48,.089))
	for x in [.103,1.199]:
		w.box(door,Vector3(x,1.249,0),Vector3(.201,2.489,.081),"locker")
	for edge in [[.529,1.057],[2.235,.507]]:
		w.box(door,Vector3(.65,edge[0],0),Vector3(.898,edge[1],.081),"locker")
	for y in [.192,.854,1.042,1.992,2.29]:
		w.box(door,Vector3(.65,y,0),Vector3(.953,.032,.103),"iron")
	var pane:StandardMaterial3D=s.pigment("52686164")
	pane.roughness=.87
	pane.metallic_specular=.04
	pane.cull_mode=BaseMaterial3D.CULL_DISABLED
	s.block(door,Vector3(.651,1.52,0),Vector3(.912,.952,.012),pane)
	for i in 11:
		w.box(door,Vector3(.237+i*.083,1.51,.018),Vector3(.004,.942,.005),"metal")
		w.box(door,Vector3(.649,1.091+i*.084,.018),Vector3(.895,.004,.005),"metal")
	handle=group(door,Vector3(1.162,.976,0))
	w.box(handle,Vector3.ZERO,Vector3(.053,.053,.22),"chrome")
	for side in [-1.,1.]:
		w.box(handle,Vector3(-.089,0,.118*side),Vector3(.206,.034,.039),"chrome")
	latch=group(door,Vector3(1.24,1.16,-.081))
	w.box(latch,Vector3(0,0,.013),Vector3(.18,.073,.028),"iron")
	w.box(latch,Vector3(.048,.0,-.019),Vector3(.195,.021,.024),"chrome")
	w.box(latch,Vector3(-.026,.0,-.047),Vector3(.021,.024,.058),"chrome")
	cell=Handset.PHONE.instantiate()
	room.add_child(cell)
	cell.position=Handset.DESK
	cell.rotation=Vector3(-PI/2.,1.45,0.)
	cell.get_node("Display").material_override=w.handset.display
	screen=s.spot(self,PHONE+Vector3.UP*.15,"9dc9ff",2.32,.96)
	# A second yellow coat presses against the wire glass. Keep the face occluded.
	outside=group(trim,Vector3(0,0,.49))
	outside.rotation.y=PI
	outside.add_child(cast.get_node("Visitor").duplicate())
	hand=cast.get_node("Knocker").duplicate()
	outside.add_child(hand)
	hand.position=Vector3(.164,1.391,.475)
	hand.rotation=Vector3(-PI/2.,.03,.12)
	hand.scale=Vector3.ONE*1.13
	s.spot(outside,Vector3(-.21,1.39,.309),"ffbb69",1.37,.44)
	s.spot(outside,Vector3(-.3,1.96,-.57),"abcdcf",2.38,2.01)
	outside.hide()
	palms=group(self,BUNK)
	palms.rotation.y=PI*.5
	palms.scale=Vector3.ONE*1.22
	palms.add_child(cast.get_node("Reach").duplicate())
	grip=cast.get_node("Grip").duplicate()
	palms.add_child(grip)
	w.box(room,Vector3(20.5,.019,-306.20),Vector3(5.891,.042,6.217),"tile")
	solid(room,Vector3(20.5,.013,-306.20),Vector3(5.89,.054,6.22))
	palms.hide()
	s.imprint(room,Vector3(19.54,.067,-305.53),s.SOLE,Vector2(.138,.276),"561c1bcc",-.16)
	s.imprint(room,Vector3(19.39,.067,-305.96),s.SOLE,Vector2(.138,.276),"511818d5",.25)
	for i in 6:
		var drip:MeshInstance3D=s.pool(self,BUNK+Vector3(.07+.078*i,-.041,.023*i+.072*sin(i*4.)),Vector2(.018+i*.01,.033),INK)
		drip.rotation.y=i*.72

func swing(open:float) -> void:
	door.rotation.y=1.57*open
	latch.position.x=1.24-minf(1.,open*10.)*.12
	handle.rotation.z=.53*sin(open*PI)

func phone_pulse(time:float) -> void:
	screen.light_energy=.62+1.35*maxf(0.,cos(time*4.))
	cold.light_energy=1.18+.042*sin(time*2.1)

func beyond(t:float, beat:float, held:float) -> void:
	outside.show()
	if not s.pupils.visible:outside.position.z=.546+.013*sin(t*1.2)-beat*.026
	hand.rotation.x=-1.35-.21*beat
	hand.position.z=.468+beat*.011
	handle.rotation.z=.33*held
	palms.visible=held>0.
	palms.position.x=BUNK.x+.029+.196*held
	palms.position.y=BUNK.y+.004*sin(t*3.)
	grip.position.z=-.126*(1.-held)+.004*cos(t*7.)
	bedside.light_energy=.33+held*.55
	neon.light_energy=1.16+.3*sin(t*2.1)

func crowd_at_glass(dt:float, listener:Vector3, ringing:float) -> void:
	# The same students have left the aisle. No extra clones or second scene load.
	if not s.pupils.visible:
		s.pupils.show()
		for i in s.faces.size():
			var body:Node3D=s.faces[i].get_parent()
			var j:int=i%7
			var row:=int(i/7)
			var side:float=ceilf(j*.5)*(1. if j%2 else -1.)
			body.position=SILL+Vector3(.511*side+.112*sin(row*1.2),0.,.91+.68*row)
			if row==0:
				body.position.z=.322 if j<2 else .63
				if j==0:body.position.x=-.237
				if j==1:body.position.x=.236
			body.rotation.y=PI+.04*sin(i*2.2)
			body.scale=Vector3.ONE*(1.+.048*sin(i*4.)+.024*row)
			if i==1:body.scale=Vector3.ONE*1.086
			if i==2:body.position.x=-.687
			s.faces[i].rotation=Vector3.ZERO
		outside.position.x=.12
		outside.position.z=4.32
	phase+=dt
	for i in s.faces.size():
		var head:Node3D=s.faces[i]
		var v:Vector3=head.get_parent().to_local(listener)
		head.rotation.y=clampf(atan2(v.x,v.z),-.82,.82)
		head.rotation.x=-.12+.038*sin(phase*1.61+i)+ringing*.19
		head.rotation.z=.26*sin(i*9.1+2.)+.029*sin(phase+i)
	neon.light_color=Color("c08775")
	neon.light_energy=2.01+.36*sin(phase*.84)
