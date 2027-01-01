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

const PALM=preload("res://UI/print_palm.svg")
const SOLE=preload("res://UI/print_foot.svg")
const HIGH_HEEL=preload("res://UI/print_heel.svg")
const GLASS=Vector3(55.3,.066,-27.4)
const TRAP=Vector3(59.7,.06,-64.14)
const SAFE=Vector3(56.91,.06,-64.14)
const DROP=Vector3(60.68,.079,-47.86)
var master:=preload("res://Scripts/bearer.gd").new()
var lamp:=master.lamp
var shards:=Node3D.new()
var falling:=Node3D.new()
var wrong:MeshInstance3D
var spare:MeshInstance3D
var bells:=Node3D.new()
var fallen:Node3D
var grip:Node3D
var trail:=Node3D.new()
var steps:Array[Node3D]=[]
var prints:=Node3D.new()
var left_clue:MeshInstance3D
var right_clue:MeshInstance3D
var heel_marks:Array[MeshInstance3D]=[]
var page:MeshInstance3D
var stain:MeshInstance3D
var dent:MeshInstance3D
var grasp:Node3D
var scare:Node3D
var legs:=Node3D.new()
var dawn:=DirectionalLight3D.new()
var bend_line:Node3D
var forearm:Node3D
var pursuit:=Node3D.new()
var meeting:=Node3D.new()
var shade_pair:=Node3D.new()
var second_print:MeshInstance3D
var warning_seal:Node3D
var heel_path:=Node3D.new()
var clue_light:OmniLight3D
var water:MeshInstance3D
var warm:OmniLight3D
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
	master.setup(cast,g.audio)
	curl=cast.get_node("Curl")
	curl.reparent(last,false)
	curl.hide()
	fire=spot(lamp,Vector3(0,-.32,.18),"ffb758",5.8,2.35)
	spot(master,Vector3(-.47,1.97,.86),"ffe0a0",3.,.85)
	add_child(bells)
	var loose:=master.bell.duplicate()
	bells.add_child(loose)
	loose.position=Vector3(0,.081,0)
	loose.rotation.z=1.27
	bells.position=TRAP+Vector3(-.77,.022,1.02)
	spot(bells,Vector3(.1,.4,0),"ffb44e",1.6,1.24)
	bells.hide()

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
		var height:=.90+.018*((i*7)%11)
		var width:=.90+.038*((i*11)%7)
		student.scale=Vector3(width,height,width)
		student.rotation.z=.047*sin(i*2.37)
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
			else:
				student.add_child(part)
				if piece=="Exam":part.rotation.z=.063*sin(i*8.17)
			if piece=="StudentHair":part.scale.x=1.+.069*cos(i*3.45)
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
		decal(hint,Vector3.ZERO,Vector2(.224,.318),PALM,Color("db4226"))
		var drip:=block(hint,Vector3(.022,-.196,.004),Vector3(.008,.17,.005),pigment("a91207",.29))
		drip.rotation.z=.045
		spot(hint,Vector3(0,0,.29),"ff9e44",2.4,1.3)
		charms.append(hint)
	make_clues(g)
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
	fallen=lamp.duplicate()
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

func ambience(dt:float) -> void:
	throb+=dt
	fire.light_energy=2.2+.28*sin(throb*12.)+.22*cos(throb*19.)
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
		student.position=CENTER+student.basis.z.normalized()*(radius*(.984+.095*sin(i*92.1)))
		# Twist head unnaturally over left/right shoulder (~132 deg) while shoulders & backpack stay facing outward.
		var side_dir:float=1. if i%2==0 else -1.
		var k:=smoothstep(.015*(i%8),.82+.015*(i%8),turn)
		faces[i].rotation.y=side_dir*2.31*k
		faces[i].rotation.x=.12*sin(throb*(.71+.037*(i%9))+i)-.09*k
		faces[i].rotation.z=side_dir*.14*k+.07*sin(throb*1.21+i*2.6)

func reveal() -> void:
	master.hide()
	trail.show()
	prints.hide()
	fallen.show()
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

func imprint(parent:Node3D, at:Vector3, icon:Texture2D, size2:Vector2, color:String, yaw:=0.) -> MeshInstance3D:
	var item:=decal(parent,at,size2,icon,Color(color))
	item.material_override.render_priority=2
	item.rotation=Vector3(-PI/2.,yaw,0)
	return item

func hand(g,parent:Node3D, at:Vector3, k:float) -> Node3D:
	var part:Node3D=g.world.fingers.duplicate()
	parent.add_child(part)
	part.position=at
	part.scale=Vector3.ONE*k
	part.rotation=Vector3(.21,.33,1.38)
	part.show()
	return part

func make_clues(g) -> void:
	for node in [shards,falling,meeting,legs,trail,prints,heel_path,pursuit,dawn]:add_child(node)
	dawn.rotation_degrees=Vector3(-19,-34,0)
	dawn.light_color=Color("ffdbb0")
	dawn.light_energy=0.
	shards.position=GLASS
	var mirror:=pigment("dbeffe88",.26)
	mirror.roughness=.08
	mirror.metallic=.77
	for i in 18:
		var debris:=PrismMesh.new()
		debris.size=Vector3(.083+i*.009,.021,.122)
		var chip:=prop(shards,debris,mirror,Vector3(.57*sin(i*13.),0.,.51*cos(i*8.6)))
		chip.rotation=Vector3(0.,i*3.872,.039)
		if i<9:
			var shard:=chip.duplicate()
			falling.add_child(shard)
			shard.scale*=.62
	falling.hide()
	make_bare_feet(legs)
	meeting.hide()
	meeting.add_child(shade_pair)
	shade_pair.position=Vector3(0,.012,1.07)
	for side in [-1,1]:
		var shadow:=Node3D.new()
		shade_pair.add_child(shadow)
		shadow.rotation.y=side*.39
		for leg in [-1,1]:
			pool(shadow,Vector3(.074*leg,0,-.29),Vector2(.055,.32),"030609e9")
			pool(shadow,Vector3(.213*leg,0,-.81),Vector2(.042,.242),"030609ea")
		pool(shadow,Vector3(0,0,-.804),Vector2(.187,.376),"030609f6")
		pool(shadow,Vector3(0,0,-1.198),Vector2(.118,.163),"030609f6")
	warning_seal=imprint(meeting,Vector3(.48,.029,-.22),GLYPH,Vector2(.14,.394),"f0b756",.32)
	for i in 2:
		var step:=imprint(meeting,Vector3(-.09+.19*i,.038,-.39*i),SOLE,Vector2(.149,.28),"bbd9d4bf",-.18)
		if i:
			second_print=step
			step.scale.x=-1.
	for i in 7:
		var foot:=imprint(self,TORCH+Vector3(.33-.63*i+.22*(i%2),-.035,-.64-.68*i),SOLE,Vector2(.12,.246),"89bab4b9",.33)
		if i%2:foot.scale.x=-1.
		foot.hide()
		steps.append(foot)
	# The false print occupies the neighbouring face of the same post.
	wrong=decal(self,POSTS[1]+Vector3(0,-.06,.202),Vector2(.223,.313),PALM,Color("db4226"))
	wrong.hide()
	bend_line=block(self,SAFE+Vector3(.5,.017,0),Vector3(.037,.012,3.17),pigment("b4341d",.66))
	grip=hand(g,self,TRAP,1.68)
	forearm=hand(g,self,TRAP,1.34)
	grip.hide()
	forearm.hide()
	bend_line.hide()
	var cloth:=pigment("2a322f")
	for i in 2:
		var streak:=block(self,LAND+Vector3(-.16+.32*i,.023,-.31),Vector3(.092,.003,1.064),cloth)
		streak.rotation.y=.082
	spare=imprint(self,DROP+Vector3(.0,.024,.16),GLYPH,Vector2(.149,.446),"fad77b",.31)
	spare.hide()
	stain=imprint(self,DROP+Vector3(-.19,.022,.07),PALM,Vector2(.209,.287),"b31d0d",1.12)
	stain.hide()
	dent=imprint(self,DROP+Vector3(-.18,.035,.064),HIGH_HEEL,Vector2(.126,.325),"221211",.15)
	dent.hide()
	# Crossing the four radial lines from the broken ring leaves short-lived prints.
	for i in 17:
		var v:=float(i)/16.
		var pt:=bells.position.lerp(CENTER,v)+Vector3(.18*(i%2),0.,.19*(i%2))
		pt.y=.097
		imprint(pursuit,pt,HIGH_HEEL,Vector2(.112,.28),"9b190e",.99)
	pursuit.hide()
	prints.position=CENTER
	# Interrupt the red pattern with a leak. Keep the two prints legible
	# when torch, lamp and ring overlap on the tile.
	leak(Vector3(1.98,.024,-1.02),Vector2(3.42,1.09),.35,Color("8a7a6b"))
	leak(Vector3(-1.45,.024,-.81),Vector2(1.38,1.12),-.56,Color("391717"))
	left_clue=imprint(prints,Vector3(-1.42,.05,-.83),PALM,Vector2(.373,.49),"dc351f",.63)
	right_clue=imprint(prints,Vector3(1.43,.055,-.76),HIGH_HEEL,Vector2(.183,.53),"1a0f0d",-.61)
	for i in 4:
		heel_marks.append(imprint(prints,Vector3(1.88+.396*i,.041,-.85-.193*i),HIGH_HEEL,Vector2(.146,.342),"4e0c04",-.72))
	page=imprint(prints,Vector3(1.43,.063,-.76),GLYPH,Vector2(.436,.626),"e7d7c5",-.61)
	page.material_override.albedo_texture=null
	page.material_override.render_priority=4
	for i in 6:
		var ink:=block(page,Vector3(-.035,.202-i*.042,.005),Vector3(.28,.009,.001),pigment("443425"))
		ink.rotation.z=.012*i
	grasp=hand(g,prints,Vector3(-1.124,.134,-.77),1.4)
	clue_light=spot(prints,Vector3(-1.46,.52,-.82),"ffecd9",2.1,.41)
	prints.hide()
	scare=g.enemy.rig.duplicate(0)
	add_child(scare)
	scare.scale=Vector3.ONE*.91
	scare.hide()
	for i in 18:
		var quiet:=i%2
		var pt:=BENCH+Vector3(1.05+.67*i+.19*quiet,.031,.43+1.07*i)
		var m:=imprint(trail,pt,SOLE,Vector2(.13,.298),"8eaea36f" if quiet else "11191ede",2.62)
		if quiet:m.scale.x=-1.
	trail.hide()
	for i in 15:
		var item:=imprint(heel_path,CENTER+Vector3(.52+i*.886+.253*(i%2),.052,1.38+i*.96),SOLE,Vector2(.151,.272),"9ccfcaaf",-.63)
		if i%2:item.scale.x=-1.
	heel_path.hide()
	water=pool(self,POSTS[0]+Vector3(.39,-1.443,0.),Vector2(.06,.06),"b3c7d2d1")
	water.hide()
	# Later the player can pick up the actual lantern off the floor.
	warm=spot(last,Vector3(-.31,.32,.47),"73cdd9",1.1,.73)
	warm.hide()

func leak(at:Vector3, extent:Vector2, yaw:float, tone:Color) -> void:
	var patch:=QuadMesh.new()
	patch.size=extent
	var m:=ShaderMaterial.new()
	m.shader=preload("res://UI/son_leak.gdshader")
	m.set_shader_parameter("pigment",tone)
	m.render_priority=1
	var shape:=prop(prints,patch,m,at)
	shape.rotation=Vector3(-PI/2.,yaw,0.)

func make_bare_feet(parent:Node3D) -> void:
	var skin:=pigment("726960")
	for i in 2:
		var ankle:=Node3D.new()
		parent.add_child(ankle)
		var ball:=SphereMesh.new()
		ball.height=.086
		ball.radius=.049
		var shoe:=prop(ankle,ball,skin,Vector3(0,.056,-.05))
		shoe.scale.z=2.31
		var shin:=CylinderMesh.new()
		shin.height=.42
		shin.bottom_radius=.042
		shin.top_radius=.061
		prop(ankle,shin,skin,Vector3(0,.284,.024))
		for j in 5:
			var toe:=prop(ankle,ball,skin,Vector3((j-2)*.018,.033,-.149+.004*j))
			toe.scale=Vector3(.217,.362,.443)
	parent.hide()
