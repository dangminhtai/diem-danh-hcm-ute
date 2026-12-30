extends Node3D

# The existing CoveredCourt in Tools/field_site.py is 32 x 38 metres.
const CAST = preload("res://Models/Lantern.glb")
const GLYPH = preload("res://UI/seal.svg")
const CIRCLE = preload("res://UI/circle.svg")
const LAND = Vector3(50.343,.06,-22.12)
const TORCH = Vector3(49.76,.12,-24.03)
const MEET = Vector3(48.6,.054,-32.25)
const CENTER = Vector3(46,.063,-56)
const GATE = Vector3(46,.063,-41)
const ALTAR = Vector3(46,.063,-58.64)
const BENCH = Vector3(52,.062,-43.5)
const POSTS = [Vector3(30.28,1.53,-47.857),Vector3(30.28,1.53,-64.143),
	Vector3(61.72,1.53,-64.143),Vector3(61.72,1.53,-47.857)]
var master := Node3D.new()
var head := Node3D.new()
var lamp := Node3D.new()
var fire: OmniLight3D
var red: OmniLight3D
var rim: OmniLight3D
var torch := Node3D.new()
var papers := []
var charms := []
var flames := []
var altar := Node3D.new()
var pupils := Node3D.new()
var faces := []
var girl: Node3D
var reflection := Node3D.new()
var last := Node3D.new()
var down_glow: OmniLight3D
var shadow := Node3D.new()
var behind: Node3D
var ring: MeshInstance3D
var curl: Node3D
var throb := 0.
var ground_lights := []
var darkened := false

func prop(parent: Node3D, shape: PrimitiveMesh, mat: Material, p: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh=shape
	m.material_override=mat
	m.position=p
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m

func pigment(hex: String, light:=0.) -> StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(hex)
	mat.emission_enabled=light>0.
	if light>0.:
		mat.emission=Color(hex)
		mat.emission_energy_multiplier=light
	if mat.albedo_color.a<1.:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat

func block(parent: Node3D, at: Vector3, size_: Vector3, mat: Material) -> MeshInstance3D:
	var cube:=BoxMesh.new()
	cube.size=size_
	return prop(parent,cube,mat,at)

func spot(parent: Node3D, p: Vector3, col: String, radius: float, energy: float) -> OmniLight3D:
	var light:=OmniLight3D.new()
	parent.add_child(light)
	light.position=p
	light.light_color=Color(col)
	light.light_energy=energy
	light.omni_range=radius
	light.omni_attenuation=1.23
	light.light_volumetric_fog_energy=.24
	return light

func decal(parent: Node3D, p: Vector3, size_: Vector2, tex: Texture2D, tint: Color) -> MeshInstance3D:
	var quad:=QuadMesh.new()
	quad.size=size_
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=tex
	mat.albedo_color=tint
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	return prop(parent,quad,mat,p)

func pool(parent: Node3D, p: Vector3, radius: Vector2, color: String) -> MeshInstance3D:
	var dot:=CylinderMesh.new()
	dot.top_radius=1.
	dot.bottom_radius=1.
	dot.height=.002
	dot.radial_segments=24
	var mat:=pigment(color)
	mat.roughness=.14
	var m:=prop(parent,dot,mat,p)
	m.scale=Vector3(radius.x,1.,radius.y)
	return m

func build(g) -> void:
	var cast:=CAST.instantiate()
	add_child(cast)
	add_child(master)
	master.add_child(head)
	master.add_child(lamp)
	head.position.y=1.49
	lamp.position=Vector3(.392,1.3,.36)
	for pair in [["Mantle",master],["Visage",head],["Lantern",lamp]]:
		var part: Node3D=cast.get_node(pair[0])
		part.reparent(pair[1],true)
	curl=cast.get_node('Curl')
	curl.reparent(last,false)
	fire=spot(lamp,Vector3(0,-.32,.18),"ffb758",5.5,2.35)
	spot(master,Vector3(-.47,1.97,.86),"ffe0a0",3.,.92)
	master.position=MEET
	add_child(pupils)
	for i in 32:
		var student:=Node3D.new()
		pupils.add_child(student)
		student.scale=Vector3.ONE*(.918+.038*(i%5))
		student.rotation.y=TAU*(i+.5)/32.
		var neck:=Node3D.new()
		student.add_child(neck)
		neck.position.y=1.44
		faces.append(neck)
		var outfit:=["Student","StudentHead"]
		outfit.append("Schoolbag" if i%3 else "Exam")
		if i%2:outfit.append("StudentHair")
		if i%6==2:outfit.append("Exam")
		for piece in outfit:
			var part: Node3D=cast.get_node(piece).duplicate()
			if piece in ["StudentHead","StudentHair"]:
				neck.add_child(part)
				part.position.y-=1.44
			else:student.add_child(part)
	cast.free()
	pupils.hide()
	for source in g.world.fixtures:
		if source[0].position.distance_to(Vector3(46,8.6,-56))<13.3:ground_lights.append(source[0])
	# Separate copies keep the hunter and the classroom scares intact for replay.
	girl=g.enemy.rig.duplicate(0)
	add_child(girl)
	girl.hide()
	behind=girl.duplicate(0)
	add_child(behind)
	behind.position=Vector3(50.34,12.74,-17.10)
	behind.scale=Vector3.ONE*.89
	behind.rotation.y=PI
	behind.hide()
	make_landing()
	make_altar()
	make_ending()
	add_child(reflection)
	var wet: Node3D=girl.duplicate(0)
	reflection.add_child(wet)
	wet.show()
	wet.position=Vector3(.04,.02,.27)
	wet.rotation=Vector3(-.38,-PI/2,.05)
	wet.scale=Vector3(.54,.17,.56)
	pool(reflection,Vector3.ZERO,Vector2(.69,.62),"18242a")
	reflection.position=Vector3(61.01,.066,-47.94)
	reflection.hide()
	for i in 4:
		var side:=1 if i<2 else -1
		var point:Vector3=POSTS[i]+Vector3(side*.205,0,0)
		var paper:=decal(self,point,Vector2(.221,.666),GLYPH,Color.WHITE)
		paper.rotation.y=side*PI*.5
		paper.rotation.z=.068*sin(i*3.17+.37)
		papers.append(paper)
		var hint:=Node3D.new()
		add_child(hint)
		hint.position=point
		hint.rotation.y=side*PI*.5
		for s in [-1,1]:
			block(hint,Vector3.ZERO,Vector3(.195,.023,.01),pigment("fc5332",1.5)).rotation.z=s*1.03
		spot(hint,Vector3(0,0,.29),"ff9e44",2.4,1.3)
		charms.append(hint)
	marks(0,false)

func make_landing() -> void:
	add_child(torch)
	torch.position=TORCH
	torch.rotation.y=-.65
	var metal:=pigment("27272c")
	var brass:=pigment("997950")
	block(torch,Vector3.ZERO,Vector3(.077,.076,.29),metal)
	for i in 5:block(torch,Vector3(0,0,.044+i*.019),Vector3(.08,.08,.007),brass)
	block(torch,Vector3(0,0,-.122),Vector3(.116,.114,.135),metal)
	block(torch,Vector3(0,0,-.192),Vector3(.096,.096,.012),pigment("fffcdc",3.))
	var beam:=SpotLight3D.new()
	torch.add_child(beam)
	beam.position.z=-.21
	beam.rotation.x=-.082
	beam.spot_range=9.
	beam.light_energy=6.
	beam.spot_angle=22.
	spot(torch,Vector3(0,.26,-.18),"fffed6",2.55,1.45)
	for i in 12:
		var p:=LAND+Vector3(.19*cos(i)+.011*i,-.051,-.18-i*.105)
		pool(self,p,Vector2(.3-i*.019,.18),"690911dd")
	# A third outline leaning on the two long shadows in the lamplight.
	add_child(shadow)
	shadow.position=MEET+Vector3(0,-.045,1.43)
	for i in 3:
		var x:float=[-.66,.19,.49][i]
		pool(shadow,Vector3(.72*x,.001*i,0),Vector2(.19,1.),"030407cc").rotation.y=.31*x
		pool(shadow,Vector3(x-.16*int(i==2),.002,.95),Vector2(.159,.26),"030407ee")
	shadow.hide()

func make_altar() -> void:
	add_child(altar)
	altar.position=CENTER
	var red_ink:=pigment("ae271c",.65)
	for post in POSTS:
		var end:Vector3=(post-CENTER)*Vector3(1,0,1)
		var link:=block(altar,end*.5,Vector3(.033,.006,end.length()),red_ink)
		link.rotation.y=atan2(end.x,end.z)
	ring=decal(altar,Vector3.UP*.009,Vector2(22.3,22.3),CIRCLE,Color("b42e1e"))
	ring.rotation.x=-PI/2
	var inner:=decal(altar,Vector3.UP*.015,Vector2(5.9,5.9),CIRCLE,Color.WHITE)
	inner.material_override=ring.material_override
	inner.rotation.x=-PI/2
	red=spot(altar,Vector3(0,1.04,-1),"ff341e",13.,0.)
	rim=spot(altar,Vector3(0,3.1,-5.5),"f5422d",13.,0.)
	for i in 16:
		var a:=TAU*(i+.5)/16.
		var p:=Vector3(sin(a),0,cos(a))*(2.14 if i%2 else 3.64)
		block(altar,p+Vector3.UP*.151,Vector3(.057,.302,.057),pigment("9d2614"))
		var flame:=Node3D.new()
		altar.add_child(flame)
		flame.position=p+Vector3.UP*.349
		var wax:=SphereMesh.new()
		wax.radius=.023
		wax.height=.092
		prop(flame,wax,pigment("ffc056",4.),Vector3.ZERO)
		if i%4==1:spot(flame,Vector3.UP*.11,"ffa431",2.7,1.4)
		flames.append(flame)
	altar.hide()

func make_ending() -> void:
	add_child(last)
	last.position=BENCH
	var concrete:=pigment("586463")
	block(last,Vector3(0,.468,0),Vector3(2.24,.106,.55),concrete)
	for side in [-1,1]:
		block(last,Vector3(.8*side,.21,0),Vector3(.16,.42,.448),concrete)
		block(last,Vector3(.8*side,.672,-.204),Vector3(.127,.725,.082),concrete)
	block(last,Vector3(0,.931,-.204),Vector3(2.24,.282,.076),concrete)
	pool(last,Vector3(-.48,.527,.069),Vector2(.347,.164),"23323bab")
	down_glow=spot(last,Vector3(-.79,1.32,1.08),"99d6dc",3.9,1.46)
	spot(last,Vector3(.97,.411,.61),"ffac4a",2.,.39)
	var fallen:=lamp.duplicate()
	last.add_child(fallen)
	fallen.get_child(1).light_energy=.23
	fallen.get_child(1).omni_range=1.6
	fallen.rotation.z=PI/2
	fallen.position=Vector3(.572,.105,.73)
	for i in 16:
		var slip:=decal(last,Vector3(3.4*sin(i*7.),.018,-.92+i*.241),Vector2(.178,.526),GLYPH,Color("9e7745"))
		slip.rotation=Vector3(-PI/2,.732*i,.0)
	last.hide()

func marks(count: int, guide: bool) -> void:
	for i in 4:
		papers[i].visible=i<count
		charms[i].visible=guide and i==count
	darkened=count>=2
	altar.visible=count==4

func pose(dt: float, focus: Vector3, following: bool) -> void:
	throb+=dt
	var f:=throb*(7.7 if following else 1.57)
	var diff:=focus-master.position
	master.rotation.y=lerp_angle(master.rotation.y,atan2(diff.x,diff.z),minf(1.,dt*5.2))
	master.position.y=.057+absf(sin(f))*(.043 if following else .003)
	master.rotation.z=sin(f)*(.039 if following else .006)
	head.rotation=Vector3(.045+.067*sin(throb),.17*cos(.86*throb),-.095)
	lamp.rotation.x=.1*sin(f)*(.4 if not following else 2.2)
	fire.light_energy=2.2+.28*sin(throb*12.)+.22*cos(throb*19.)
	girl.get_node("Body/Head").rotation.z=.145+.062*cos(2.*throb)
	if darkened:
		for fixture in ground_lights:fixture.visible=false

func ignite(power:float, turn:float, radius:float, lit:int) -> void:
	var tinta:=Color("b42e1e").lerp(Color(3.5,.15,.038),power)
	ring.material_override.albedo_color=tinta
	red.light_energy=power*(2.38+.21*sin(throb*5.))
	rim.light_energy=power*8.
	for i in flames.size():
		flames[i].visible=i<lit
		flames[i].scale.y=.94+.21*sin(throb*9.+i)
	pupils.visible=radius>0.
	if not pupils.visible:return
	for i in faces.size():
		var student:Node3D=faces[i].get_parent()
		student.position=CENTER+student.basis.z*(radius*(.984+.095*sin(i*92.1)))
		faces[i].rotation.y=PI*smoothstep(.018*(i%8),.81+.018*(i%8),turn)
		faces[i].rotation.z=.12*sin(throb*1.21+i*2.6)

func reveal() -> void:
	master.hide()
	pupils.hide()
	altar.show()
	ignite(0.,0.,0.,0)
	ring.material_override.albedo_color=Color("761c174f")
	last.show()
	girl.show()
	curl.position=Vector3(-.41,.524,-.023)
	girl.position=BENCH+Vector3(-.41,-.076,-.028)
	girl.scale=Vector3(.72,.684,.68)
	girl.get_node("Skirt").hide()
	girl.get_node("Body").rotation.x=.135
	girl.get_node("Body/Head").rotation.x=.17
	for s in ["L","R"]:
		var side:=1 if s=="L" else -1
		girl.get_node("Body/Upper"+s).rotation=Vector3(-.61,0,.116*side)
		girl.get_node("Body/Upper"+s+"/Lower"+s).rotation=Vector3(-.76,side*.83,.23*side)
