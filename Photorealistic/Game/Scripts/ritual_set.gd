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
const STUDENT_COUNT := 39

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
var girl := Node3D.new()
var girl_head: Node3D
var reflection := Node3D.new()
var last := Node3D.new()
var down_glow: OmniLight3D
var shadow := Node3D.new()
var behind := Node3D.new()
var shard_pane: MeshInstance3D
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
	# Apply Chapter 1 PBR Surface normal/roughness/ORM shaders to all meshes in Lantern.glb.
	g.world.paint.coat(cast)
	add_child(cast)
	add_child(master)
	master.add_child(head)
	master.add_child(lamp)
	head.position.y=1.49
	lamp.position=Vector3(.392,1.3,.36)
	for pair in [["Mantle",master],["Visage",head],["Lantern",lamp]]:
		var part: Node3D=cast.get_node(pair[0])
		part.reparent(pair[1],true)
	curl=cast.get_node("Curl")
	curl.reparent(last,false)
	curl.hide()
	fire=spot(lamp,Vector3(0,-.32,.18),"ffb758",5.8,2.35)
	spot(master,Vector3(-.47,1.97,.86),"ffe0a0",3.,.85)
	master.position=MEET
	# Keep master hidden until Tài picks up his torch and walks toward the path ([04]).
	master.hide()

	# Veiled female university student ghost (long wet hair covering her face).
	add_child(girl)
	var girl_body: Node3D=cast.get_node("GirlSeated")
	girl_body.reparent(girl,false)
	girl_body.position=Vector3.ZERO
	girl_head=Node3D.new()
	girl.add_child(girl_head)
	girl_head.position=Vector3(0,.715,.095)
	var gh_mesh: Node3D=cast.get_node("GirlHead")
	gh_mesh.reparent(girl_head,false)
	gh_mesh.position=Vector3.ZERO
	girl_head.rotation=Vector3(.17,.14,.05)
	girl.hide()

	# 39 students matching the 39 submitted exam sheets & 39 classroom shadows in A5-401.
	add_child(pupils)
	for i in STUDENT_COUNT:
		var student:=Node3D.new()
		pupils.add_child(student)
		student.scale=Vector3.ONE*(.925+.034*(i%5))
		student.rotation.y=TAU*(i+.5)/float(STUDENT_COUNT)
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

	# [01] Jagged window glass shard anchored flush against the left concrete window frame,
	# holding a faint translucent reflection of a pale face right beside Tài's ear.
	add_child(behind)
	behind.position=Vector3(50.343,12.79,-18.89)
	var shard_mesh:=ImmediateMesh.new()
	var glass_mat:=StandardMaterial3D.new()
	glass_mat.albedo_color=Color("a6c6ce2b")
	glass_mat.metallic=.55
	glass_mat.roughness=.05
	glass_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	shard_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,glass_mat)
	shard_mesh.surface_set_normal(Vector3(0.24,-0.08,0.96).normalized())
	shard_mesh.surface_add_vertex(Vector3(-.98,2.18,0.))
	shard_mesh.surface_add_vertex(Vector3(-.18,1.76,.03))
	shard_mesh.surface_add_vertex(Vector3(-.98,.86,0.))
	shard_mesh.surface_add_vertex(Vector3(-.98,.86,0.))
	shard_mesh.surface_add_vertex(Vector3(-.18,1.76,.03))
	shard_mesh.surface_add_vertex(Vector3(-.36,1.02,.02))
	shard_mesh.surface_end()
	shard_pane=MeshInstance3D.new()
	shard_pane.mesh=shard_mesh
	behind.add_child(shard_pane)
	var ghost_face: Node3D=g.enemy.rig.get_node("Body/Head").duplicate()
	behind.add_child(ghost_face)
	ghost_face.position=Vector3(-.58,1.46,-.04)
	ghost_face.rotation=Vector3(.12,.38,-.08)
	ghost_face.scale=Vector3(.72,.72,.14)
	for gm in ghost_face.find_children("*","MeshInstance3D",true,false):
		gm.transparency=.52
	spot(behind,Vector3(-.46,1.56,.22),"9ec4cc",1.2,.38)
	behind.hide()

	make_landing(g)
	make_altar()
	make_ending()

	# [06] Puddle reflection at the 4th pillar uses the veiled female student ghost, not the fanged monster.
	add_child(reflection)
	var wet: Node3D=girl.duplicate()
	reflection.add_child(wet)
	wet.show()
	wet.position=Vector3(.03,.022,.22)
	wet.rotation=Vector3(-.24,-PI*.52,.04)
	wet.scale=Vector3(.68,.16,.68)
	pool(reflection,Vector3.ZERO,Vector2(.72,.64),"142026e6")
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

func make_landing(g) -> void:
	add_child(torch)
	torch.position=TORCH
	torch.rotation=Vector3(.04,-.65,.18)
	# Duplicate the exact cylindrical ribbed PBR flashlight from Tài's hand in Chapter 1, scaled to world metres.
	var real_torch: Node3D=g.player.hand.duplicate()
	real_torch.show()
	real_torch.position=Vector3.ZERO
	real_torch.rotation=Vector3.ZERO
	real_torch.scale=Vector3.ONE*1.45
	torch.add_child(real_torch)
	var beam:=SpotLight3D.new()
	torch.add_child(beam)
	beam.position.z=-.18
	beam.rotation.x=-.082
	beam.spot_range=9.5
	beam.light_color=Color("ffefd4")
	beam.light_energy=5.8
	beam.spot_angle=23.6
	spot(torch,Vector3(0,.22,-.16),"fffed6",2.4,1.35)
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
	pool(last,Vector3(-.44,.524,.065),Vector2(.36,.18),"1f2e36bd")
	down_glow=spot(last,Vector3(-.62,1.48,.92),"b6dde2",4.1,1.38)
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
	if diff.length_squared()>.001:
		master.rotation.y=lerp_angle(master.rotation.y,atan2(diff.x,diff.z),minf(1.,dt*5.2))
	master.position.y=.057+absf(sin(f))*(.043 if following else .003)
	master.rotation.z=sin(f)*(.039 if following else .006)
	head.rotation=Vector3(.045+.067*sin(throb),.17*cos(.86*throb),-.095)
	lamp.rotation.x=.1*sin(f)*(.4 if not following else 2.2)
	fire.light_energy=2.2+.28*sin(throb*12.)+.22*cos(throb*19.)
	if girl_head:
		girl_head.rotation.x=.19+.028*sin(throb*1.35)
		girl_head.rotation.z=.05+.024*cos(throb*1.1)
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
		# Twist head unnaturally over left/right shoulder (~132 deg) while shoulders & backpack stay facing outward.
		var side_dir:float=1. if i%2==0 else -1.
		var k:=smoothstep(.015*(i%8),.82+.015*(i%8),turn)
		faces[i].rotation.y=side_dir*2.31*k
		faces[i].rotation.z=side_dir*.14*k+.07*sin(throb*1.21+i*2.6)

func reveal() -> void:
	master.hide()
	pupils.hide()
	altar.show()
	ignite(0.,0.,0.,0)
	ring.material_override.albedo_color=Color("761c174f")
	last.show()
	girl.show()
	# Seated naturally on the concrete bench top (y=0.518 above BENCH), angled gently toward Tài, face veiled by wet hair.
	girl.position=BENCH+Vector3(-.44,.518,-.015)
	girl.rotation=Vector3(0.,.24,0.)
	girl.scale=Vector3.ONE
