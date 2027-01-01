extends Node3D
const Type=preload("res://Scripts/finishes.gd")
const CAST=preload("res://Models/Carbon.glb")
const TABLE=Vector3(49.5,.063,-44.95)
const LAST=Vector3(42.,.063,-65.15)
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
var cast:Node3D
var phase:=0.
var finger:Node3D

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
		if i==9:
			finger=cast.get_node("Hush").duplicate()
			body.add_child(finger)
			finger.hide()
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
	finger.hide()
	for i in s.faces.size():
		var face:Node3D=s.faces[i]
		var body:Node3D=face.get_parent()
		var v:=body.to_local(target)
		var a:=smoothstep(.016*(i%7),.74+.029*(i%8),amount)
		body.rotation.z=.042*sin(i*2.37)+.009*sin(phase*1.34+i)
		face.rotation.x=lerpf(.69+.036*sin(i+phase*3.),-.08,a)
		face.rotation.z=.23*a*sin(.04*phase+i*7.4)
		face.rotation.y=lerp_angle(0.,atan2(v.x,v.z),a)
		# A lone witness looks beside Tài. The red light and mass turn still
		# mark the danger window, so this gesture never changes the rules.
		if i==9 and amount<.01:
			var look:=smoothstep(2.1,2.94,phase)*(1.-smoothstep(4.1,4.7,phase))
			var beside:=body.to_local(target+Vector3.RIGHT*1.32*smoothstep(3.,3.61,phase))
			finger.visible=look>.02
			finger.position=Vector3(.122,1.082,.214).lerp(Vector3(.026,1.371,.153),look)
			finger.rotation=Vector3(-1.28,-.11,-.32+.23*look)
			face.rotation.x=lerpf(face.rotation.x,.02,look)
			face.rotation.y=lerp_angle(0.,atan2(beside.x,beside.z),look)
	for b in bulbs:
		b.light_color=Color("91cbd2").lerp(Color("fd8260"),amount)
		b.light_energy=1.58+.21*sin(phase*5.)+.68*amount
