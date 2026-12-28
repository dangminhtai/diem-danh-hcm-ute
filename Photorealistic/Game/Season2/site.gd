extends Node3D
const Routes = preload("res://Scripts/routes.gd")
const FontSet = preload("res://Scripts/finishes.gd")
const TEXTURES = {"plaster":"plaster","tile":"tile","oak":"oak","pine":"oak","wood":"oak","bark":"bark","brick":"brick","felt":"fabric","soil":"ground","silver":"metal"}
const TARGET = [2,0,1]
var graph = Routes.new()
var data
var model
var doors = {}
var blockers = {}
var seats = []
var lamps = {}
var cache = {}
var decals = {}
var ghost
var double_body
var hunter
var marker
var sky
var day = false
var springs = {}
var body
var nav_dirty = true

func p(key):
	var a = data.use[key]
	var v = Vector3(a[1],a[2],a[3])
	if key.begins_with("chair"):
		var base=blockers[int(key[-1])].position
		v=Vector3(base.x,v.y,base.z)
	return v

func seat_pos(i,d):
	var v = Vector3((d.chairs[i]-1)*.66,0,0)
	if d.moved and i==2:v.z+=1.27
	return v

func region(v):
	if v.z>0:return "court"
	if v.x < -5:return "read"
	if v.x > 5:return "two"
	return "one" if v.z < -10 else "desk"

func safe_point(key):
	var a = data.anchors[key]
	return Vector3(a[0],.028,a[1])

func add_shape(parent,d):
	var shape = CollisionShape3D.new()
	var b = BoxShape3D.new()
	b.size=Vector3(d[3],d[4],d[5])
	shape.shape=b
	shape.position=Vector3(d[0],d[1],d[2])
	parent.add_child(shape)
	return shape

func box_for_door(k):
	var a = data.doors[k]
	return [a[0],1.24,a[1],.16 if a[2] else a[3],2.48,a[3] if a[2] else .16,0]

func set_grid():
	graph.origin=Vector2(-16,-24)
	graph.step=.2
	graph.extent=Vector2i(161,191)
	graph.grid=AStarGrid2D.new()
	graph.grid.region=Rect2i(Vector2i.ZERO,graph.extent)
	graph.grid.cell_size=Vector2.ONE*graph.step
	graph.grid.offset=graph.origin
	graph.grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	graph.grid.update()
	for d in data.solid:
		if d[1]+d[4]*.5>.052 and d[1]-d[4]*.5<1.75:graph.block(d,.34,true)
	for k in doors:
		if not doors[k].disabled:graph.block(box_for_door(k),.34,true)
	for i in 3:
		var v = p("chair"+str(i))
		graph.block([v.x,.45,v.z,.46,.9,.46,0],.33,true)
	nav_dirty=false

func surface(m):
	var k = m.resource_name
	if cache.has(k):return cache[k]
	if k in ["plaster","tile","wood","oak","pine"]:
		var coat=ShaderMaterial.new()
		coat.shader=preload("res://Season2/finish.gdshader")
		coat.set_shader_parameter("surface_type",0 if k=="tile" else 1 if k=="plaster" else 2)
		coat.set_shader_parameter("tex",load("res://Materials/"+("glass" if k=="tile" else TEXTURES[k])+"_diff.jpg"))
		coat.set_shader_parameter("tint",m.albedo_color)
		cache[k]=coat
		return coat
	var out = m.duplicate()
	if k in TEXTURES:
		var tex = TEXTURES[k]
		out.albedo_texture=load("res://Materials/"+tex+"_diff.jpg")
		out.uv1_triplanar=true
		out.uv1_world_triplanar=true
		out.uv1_scale=Vector3.ONE*(.66 if k!="tile" else .48)
		out.albedo_color=out.albedo_color.lightened(.19)
		out.roughness=.37 if k=="tile" else .71
	if k=="glass":
		out.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		out.albedo_color=Color(.26,.45,.49,.14)
		out.cull_mode=BaseMaterial3D.CULL_DISABLED
	if k=="shade":
		out.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		out.albedo_color=Color(.025,.042,.058,.69)
	cache[k]=out
	return out

func label(t,at,h,tint,yaw=0):
	var l = Label3D.new()
	l.text=t
	l.font=FontSet.BOLD
	l.font_size=64
	l.pixel_size=h/64.
	l.modulate=tint
	l.outline_size=0
	l.position=at
	l.rotation_degrees.y=yaw
	l.double_sided=false
	l.alpha_cut=Label3D.ALPHA_CUT_OPAQUE_PREPASS
	add_child(l)
	return l

func figure():
	var n = load("res://Models/Caller.glb").instantiate()
	add_child(n)
	n.visible=false
	# Caller.glb stores the limbs at their respective joint origins.
	var head=n.get_node("Head")
	head.position=Vector3(0,1.895,.164)
	head.rotation.x=.14
	for side in [-1,1]:
		var suffix="L" if side<0 else "R"
		var upper=n.get_node("Upper"+suffix)
		var lower=n.get_node("Lower"+suffix)
		lower.reparent(upper,false)
		upper.position=Vector3(.208*side,1.664,.016)
		lower.position=Vector3(.103*side,-.486,.025)
		lower.rotation.x=-.18
	var shadow=StandardMaterial3D.new()
	shadow.albedo_color=Color("192326")
	for mesh in n.find_children("*","MeshInstance3D",true,false):
		mesh.material_override=shadow
		if mesh.name.begins_with("Lower"):
			var sleeve=shadow.duplicate()
			sleeve.albedo_color=Color("999e8b")
			mesh.material_override=sleeve
	return n

func build(d,gentle):
	data=JSON.parse_string(FileAccess.get_file_as_string("res://Models/Borrow.json"))
	model=load("res://Models/Borrow.glb").instantiate()
	add_child(model)
	for n in model.find_children("*","MeshInstance3D",true,false):
		for j in n.mesh.get_surface_count():
			n.set_surface_override_material(j,surface(n.mesh.surface_get_material(j)))
	body=StaticBody3D.new()
	add_child(body)
	for a in data.solid:add_shape(body,a)
	for k in data.doors:doors[k]=add_shape(body,box_for_door(k))
	for i in 3:
		var a=data.use["chair"+str(i)]
		seats.append(model.get_node("Chair"+str(i)))
		blockers[i]=add_shape(body,[a[1],.45,a[3],.46,.9,.46])
	for a in data.sign:
		var node=label(a[0],Vector3(a[1],a[2],a[3]),a[4],Color(a[6]),a[5])
		if a[7]!="":decals[a[7]]=node
	for a in data.light:
		var lamp=OmniLight3D.new()
		lamp.position=Vector3(a[0],a[1],a[2])
		lamp.light_color=Color(a[3])
		lamp.light_energy=a[4]
		lamp.omni_range=a[5]
		lamp.omni_attenuation=1.22
		lamp.light_specular=.38
		add_child(lamp)
		if a[6]!="":
			if not lamps.has(a[6]):lamps[a[6]]=[]
			lamps[a[6]].append(lamp)
	var env=WorldEnvironment.new()
	sky=Environment.new()
	env.environment=sky
	sky.background_mode=Environment.BG_COLOR
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	add_child(env)
	daylight(false)
	ghost=figure()
	ghost.scale=Vector3(.88,.68,.85)
	ghost.position=Vector3(1.33,.34,-2.22)
	double_body=figure()
	double_body.scale=Vector3.ONE*.9
	var chime=OmniLight3D.new()
	chime.position=Vector3(3.66,2.53,-8.36)
	chime.light_color=Color("f4b05a")
	chime.light_energy=.89
	chime.omni_range=2.64
	add_child(chime)
	hunter=figure()
	for i in 3:
		var a=p("trace"+str(i))
		var name_tag=label(["GỌI TÊN","KÝ HỘ","MẤT CHỮ"][i],Vector3(a.x,.882,a.z-.054),.071,Color("6a241d"))
		name_tag.rotation_degrees.x=-90.
		decals["trace"+str(i)]=name_tag
	decals.serial=label("",Vector3(2.29,.014,-16.25),.147,Color("6f2119"))
	decals.serial.rotation_degrees.x=-90.
	decals.autograph=label("Ca trực    /    01",Vector3(2.33,1.10,-6.727),.024,Color("19517d"))
	decals.autograph.rotation_degrees.x=-90.
	decals.hand=label("○",Vector3(4.644,1.44,-8.38),.3,Color("ee9955"),90)
	decals.imprint=label("",Vector3(-12.35,1.28,-23.78),.122,Color("ffbb83"))
	decals.window=label("",Vector3(0,4.17,13.68),.18,Color("ffce91"),180)
	marker=label("◇",Vector3.ZERO,.124,Color("ffdb8d"))
	marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	marker.outline_size=9
	refresh(d,true)
	set_grid()

func daylight(on):
	day=on
	sky.background_color=Color("9dc1da" if on else "112637")
	sky.ambient_light_color=Color("fff5e2" if on else "8aa4bf")
	sky.ambient_light_energy=1.04 if on else .31
	sky.fog_enabled=not on
	sky.fog_density=.013
	sky.fog_light_color=Color("223242")
	sky.fog_light_energy=.62

func slide(node,dest,now):
	if springs.get(node)==dest:return
	springs[node]=dest
	if now:node.position=dest
	else:node.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(node,"position",dest,.47)

func refresh(d,now=false):
	for k in doors:
		var open=d.doors.has(k)
		if doors[k].disabled!=open:nav_dirty=true
		doors[k].disabled=open
		var b=data.doors[k]
		var off=Vector3(0,0,-1) if b[2] else Vector3.RIGHT
		slide(model.get_node("Door_"+k),off*b[3] if open else Vector3.ZERO,now)
	for i in 3:
		var off=seat_pos(i,d)
		if off!=seats[i].position:nav_dirty=true
		slide(seats[i],off,now)
		var a=data.use["chair"+str(i)]
		blockers[i].position=Vector3(a[1],.45,a[3])+off
		var on=d.lights[i]
		for l in lamps["light"+str(i)]:l.visible=on
		model.get_node("Bar"+str(i)).visible=on
		decals["trace"+str(i)].visible=on
	for i in 2:
		var slip=model.get_node("Slip"+str(i))
		slip.visible=d.printed>i
		slide(slip,Vector3(0,i*.011,.18*i if slip.visible else -.35),now)
	model.get_node("OnlyWindow").visible=d.returned
	model.get_node("WindowGuest").visible=d.returned and d.decision=="signed"
	decals.window.text=("NÉT MỰC ĐÃ MẤT" if d.decision=="signed" else "GHẾ 04  •  TRỐNG") if d.returned else ""
	ghost.visible=d.printed==2 and not d.proof.has("book")
	decals.hand.visible=d.doors.has("two") and not d.doors.has("cut")
	decals.serial.text=d.number
	decals.autograph.visible=d.decision!="signed"
	decals.name.visible=not d.proof.has("carbon")
	decals.imprint.text="ĐÃ NHẬN THAY" if d.proof.has("carbon") else ""
	slide(model.get_node("CarbonPen"),Vector3(.34,0,0) if d.proof.has("carbon") else Vector3.ZERO,now)

func clear(a,b):
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1)).is_empty()

func nearest(hero,goal,d):
	var eye=hero.camera.global_position
	var front=-hero.camera.global_basis.z
	var best=INF
	var result=""
	for k in data.use:
		if d.doors.has(k):continue
		var v=p(k)
		var delta=v-eye
		var length=delta.length()
		if length>data.use[k][4]:continue
		var dot=front.dot(delta.normalized())
		if dot<.46 and not (dot>.04 and length<1.4):continue
		if not clear(eye,v-delta.normalized()*.42):continue
		var cost=length*.36+(1.-dot)*1.95-(.09 if goal==k else 0.)
		if cost<best:
			best=cost
			result=k
	return result
