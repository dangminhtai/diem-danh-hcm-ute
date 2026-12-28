extends Node3D

const Finishes = preload("res://Scripts/finishes.gd")
const Halo = preload("res://Shaders/halo.gdshader")
const Ripple = preload("res://Shaders/drip.gdshader")
const Weather = preload("res://Scripts/atmosphere.gd")
var paint = Finishes.new()
var weather := Weather.new()
var outdoor := false
var campus
var outside_grid: AStarGrid2D
var detail := 1
var interact: Dictionary = {}
var props: Dictionary = {}
var fixtures: Array = []
var fans: Array = []
var solids: Array = []
var timings: Array = []
var room_sources: Array = []
var drips: Array = []
signal water_hit(p: Vector3)
var static_world: StaticBody3D
var door_body: StaticBody3D
var door_visual: Node3D
var door_open := false
var powered := false
var soft := false
var time := 0.0
var blackout := 0.0
var alarm := false
var switch_handles: Array = []
var lamps: Array = []
var roll_time := -1.
var wheelchair: Node3D
var fern_material: ShaderMaterial
var prop_cache := {}
# Widths here correspond to furniture, in metres, in the authored scene.
const DRESSING = {
	"radio":["boombox",.748,21.],
	"desk_lamp":["desk_lamp_arm_01",.79,15.],
	"chair":["SchoolChair_01",.888,19.],
	"extinguisher":["korean_fire_extinguisher_01",1.03,22.],
	"alarm_button":["fire_alarm",1.43,17.],
	"fusebox":["power_box_01",1.22,16.],
	"carton":["cardboard_box_01",1.214,18.],
	"wheelchair":["wheelchair_01",.913,24.],
	"bag":["trashbag",1.024,22.],
	"fern":["fern_02",1.23,32.],
	"flashlight":["vintage_flashlight",.93,13.]
}
var terminals := []
var cabin_panels := []
var readout: Label3D
var in_elevator := false
var elevator_open := 0.
var cabin_alarm := false
var door_lift := 0.0
var model: Node3D
var data: Dictionary

func build(outside: bool, preference: int, brightness: float, gentle: bool) -> void:
	outdoor = outside
	paint.night_out = outdoor
	detail = preference
	soft = gentle
	var level := "Campus" if outdoor else "A11"
	var path := "res://Models/"+level
	data = JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
	model = load(path+".glb").instantiate()
	paint.coat(model)
	add_child(model)
	add_child(weather)
	weather.build(outside)
	static_world = StaticBody3D.new()
	add_child(static_world)
	solids = data.solid
	if outdoor:
		campus = preload("res://Scripts/campus.gd").new()
		campus.build(self)
	for desc in solids:
		box_collider(static_world,desc)
	if outdoor:
		box_collider(static_world,[0,.645,27.148,15.212,.243,3.93,0],deg_to_rad(23.05))
	for desc in data.sign:
		paint.sign(self,desc)
	for desc in data.light:
		create_light(desc)
	for desc in data.use:
		interact[desc[0]] = {"p":Vector3(desc[1],desc[2],desc[3]), "yaw":desc[4], "radius":desc[5]}
	for desc in data.prop:
		create_prop(desc)
	for desc in data.fx:
		var point := Vector3(desc[1],desc[2],desc[3])
		room_sources.append([desc[0],point])
		if desc[0]=="drip":add_drip(point)
	set_quality(preference,brightness,gentle)
	if not outdoor:
		# Limit light spilling past room partitions.
		for x in [-7.1,7.1]:
			for z in [-10,0,10]:
				occluder(Vector3(x,1.78,z),Vector3(9.63,3.48,.102))
		for x in [-2.24,2.24]:
			for z in [-15,-5,5,15]:
				occluder(Vector3(x,1.74,z),Vector3(.109,3.46,3.11))
	print("Loaded ",level," — ",solids.size()," colliders, ",interact.size()," interactions, ",paint.cache.size()," materials")

func occluder(p: Vector3, size: Vector3) -> void:
	var occ := OccluderInstance3D.new()
	var box := BoxOccluder3D.new()
	box.size = size
	occ.occluder = box
	occ.position = p
	add_child(occ)

func box_collider(parent: StaticBody3D, desc: Array, slope: float = 0.) -> void:
	var c := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(desc[3],desc[4],desc[5])
	c.shape = shape
	c.position = Vector3(desc[0],desc[1],desc[2])
	c.rotation = Vector3(slope,desc[6],0)
	parent.add_child(c)

func add_drip(point: Vector3) -> void:
	var drop := MeshInstance3D.new()
	var bead := SphereMesh.new()
	bead.radius=.009
	bead.height=.063
	bead.radial_segments=6
	bead.rings=3
	bead.material=paint.material("chrome")
	drop.mesh=bead
	drop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drop)
	var ring := MeshInstance3D.new()
	var splash := PlaneMesh.new()
	splash.size=Vector2(.52,.52)
	var surface := ShaderMaterial.new()
	surface.shader=Ripple
	splash.material=surface
	ring.mesh=splash
	ring.position=Vector3(point.x,.009,point.z)
	ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	drips.append([point,drop,ring,surface,.23+drips.size()*.783,false])

func water(dt: float,eye: Vector3) -> void:
	for pack in drips:
		var t:=float(pack[4])+dt
		if t>3.82:
			t-=3.82
			pack[5]=false
		pack[4]=t
		var p:Vector3=pack[0]
		var fall:=sqrt(2.*p.y/9.81)
		var close:=eye.distance_squared_to(p)<144.
		pack[1].visible=close and t<fall
		if pack[1].visible:pack[1].position=p-Vector3.UP*(4.905*t*t)
		pack[2].visible=close and t>=fall and t<fall+.724
		if pack[2].visible:
			pack[3].set_shader_parameter("hit",(t-fall)/.724)
			if not pack[5]:
				pack[5]=true
				water_hit.emit(pack[2].position)

func add_halo(pos: Vector3,shade: Color,dim: Vector2,strength: float) -> void:
	var halo := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size=dim
	var tint:=ShaderMaterial.new()
	tint.shader=Halo
	tint.set_shader_parameter("glow_color",shade)
	tint.set_shader_parameter("haze",strength)
	q.material=tint
	halo.position=pos
	halo.mesh=q
	halo.visibility_range_end=59
	halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(halo)

func create_light(desc: Array) -> void:
	var lamp: Light3D
	if desc[8]>0:
		var sp := SpotLight3D.new()
		sp.spot_range = float(desc[5])
		sp.spot_angle = float(desc[8])
		sp.spot_attenuation = .88
		sp.spot_angle_attenuation = 1.52
		sp.rotation = Vector3(deg_to_rad(desc[9]),desc[10],0)
		lamp = sp
	else:
		var omni := OmniLight3D.new()
		omni.omni_range = desc[5]
		omni.omni_attenuation = 1.28
		lamp = omni
	lamp.position = Vector3(desc[0],desc[1],desc[2])
	lamp.light_energy = desc[4]
	lamp.light_color = paint.color(desc[3])
	lamp.light_volumetric_fog_energy = .63
	lamp.light_size = .104
	lamp.shadow_enabled = desc[7]
	lamp.shadow_bias = .042
	lamp.shadow_normal_bias = 1.23
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 48 if outdoor else 24
	lamp.distance_fade_length = 11 if outdoor else 6
	lamp.distance_fade_shadow = 12
	add_child(lamp)
	if outdoor and is_equal_approx(desc[1],5.12):
		add_halo(lamp.position,lamp.light_color,Vector2(3.12,3.12),.162)
	elif outdoor and is_equal_approx(desc[1],.89):
		add_halo(lamp.position-Vector3.UP*.061,lamp.light_color,Vector2(1.45,1.19),.115)
	elif not outdoor and absf(desc[0])<.05 and is_equal_approx(desc[1],3.041):
		add_halo(lamp.position+Vector3.UP*.291,lamp.light_color,Vector2(1.553,1.245),.068)
	fixtures.append([lamp,desc[4],desc[6],desc[7],desc[3],float(fixtures.size())*3.127])

func box(parent: Node3D, pos: Vector3, dim: Vector3, mat: String) -> MeshInstance3D:
	var body := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = dim
	shape.material = paint.material(mat)
	body.mesh = shape
	body.position = pos
	parent.add_child(body)
	return body

func set_dressing(pivot: Node3D, key: String) -> void:
	var config: Array = DRESSING[key]
	var id: String = config[0]
	if not prop_cache.has(id):prop_cache[id]=load("res://Props/"+id+"/"+id+".gltf")
	var unit: Node3D = prop_cache[id].instantiate()
	pivot.add_child(unit)
	unit.scale = Vector3.ONE*float(config[1])
	if key=="fern":
		unit.position = Vector3(-.611,.0,-.613)
		if not fern_material:
			fern_material=ShaderMaterial.new()
			fern_material.shader=Finishes.Canopy
			fern_material.set_shader_parameter("leaves_tex",load("res://Props/fern_02/textures/fern_02_diff_1k.jpg"))
			fern_material.set_shader_parameter("normals",load("res://Props/fern_02/textures/fern_02_nor_gl_1k.jpg"))
			fern_material.set_shader_parameter("cutout",paint.scan("fern","alpha"))
	if key=="wheelchair" and not outdoor:wheelchair=pivot
	for mesh in unit.find_children("*","MeshInstance3D",true,false):
		mesh.visibility_range_end=config[2]
		mesh.visibility_range_end_margin=2.
		if key=="fern":
			mesh.material_override=fern_material
		if key in ["fern","alarm_button","bag","flashlight"]:
			mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func create_prop(desc: Array) -> void:
	var key: String = desc[0]
	var p := Vector3(desc[1],desc[2],desc[3])
	var pivot := Node3D.new()
	pivot.position = p
	pivot.rotation.y = desc[4]
	add_child(pivot)
	if DRESSING.has(key):
		set_dressing(pivot,key)
		return
	match key:
		"crt":
			var screen := paint.sign(pivot,["> 02:17",-.023,0,.006,.041,"mint",0,0,"bold",true])
			terminals.append(screen)
			for row in range(7):
				box(pivot,Vector3(.0,.12-row*.04,.001),Vector3(.394,.0015,.002),"file")
		"lift_left","lift_right":
			var dir:=signf(pivot.position.x)
			cabin_panels.append([pivot,dir])
			box(pivot,Vector3.ZERO,Vector3(1.054,2.534,.11),"lift")
			box(pivot,Vector3(dir*.511,0,0),Vector3(.023,2.534,.119),"iron")
			box(pivot,Vector3(0,-1.097,0),Vector3(1.05,.179,.12),"iron")
			box(pivot,Vector3(-dir*.443,0,0),Vector3(.012,2.467,.118),"chrome")
		"lift_display":
			readout=paint.sign(pivot,["↑   01",0,0,0,.19,"signal",0,0,"bold",true])
		"handle":
			var bar := box(pivot,Vector3.ZERO,Vector3(.23,.089,.121),"redink")
			switch_handles.append(bar)
			var led := box(pivot,Vector3(0,-.388,-.074),Vector3(.047,.047,.032),"lit_red")
			lamps.append(led)
		"card":
			props["card"]=pivot
			box(pivot,Vector3.ZERO,Vector3(.185,.012,.117),"sheet")
			box(pivot,Vector3(.041,.009,-.002),Vector3(.062,.006,.071),"file")
			box(pivot,Vector3(-.041,.008,-.025),Vector3(.07,.004,.014),"redink")
			for j in range(3):box(pivot,Vector3(-.041,.008,.001+j*.013),Vector3(.071,.004,.005),"ink")
		"tree":
			var t: Node3D = load("res://Models/RainTree.glb").instantiate()
			paint.coat(t)
			pivot.add_child(t)
			pivot.position.y = 0
			pivot.scale = Vector3.ONE*float(desc[2])
			for part in t.get_children():
				if part is MeshInstance3D:
					part.visibility_range_end = 68
					part.visibility_range_end_margin = 9
		"door107":
			door_body = StaticBody3D.new()
			pivot.add_child(door_body)
			box_collider(door_body,[0,1.23,0,1.51,2.47,.15,0])
			door_visual = Node3D.new()
			pivot.add_child(door_visual)
			box(door_visual,Vector3(0,1.238,0),Vector3(1.532,2.477,.113),"door")
			box(door_visual,Vector3(0,1.727,.057),Vector3(1,.362,.027),"black")
			box(door_visual,Vector3(.51,1.166,.112),Vector3(.18,.041,.128),"chrome")
			paint.sign(door_visual,["PHÒNG THU",0,1.718,.085,.115,"ivory",0,0,"bold",false])
		"fan":
			box(pivot,Vector3(0,-.167,0),Vector3(.039,.335,.039),"iron")
			box(pivot,Vector3(0,-.347,0),Vector3(.231,.137,.231),"enamel")
			for i in range(3):
				var wing := Node3D.new()
				wing.rotation.y = i*TAU/3.0
				pivot.add_child(wing)
				box(wing,Vector3(.409,-.364,.012),Vector3(.697,.02,.127),"enamel").rotation.x = .141
			fans.append(pivot)
		_:
			if key.begins_with("tape"):
				props[key] = pivot
				pivot.rotation.x = -.24
				pivot.position.y += .031
				box(pivot,Vector3.ZERO,Vector3(.31,.069,.195),"rubber")
				box(pivot,Vector3(0,.037,0),Vector3(.277,.005,.164),"oldpaper")
				box(pivot,Vector3(0,.041,-.066),Vector3(.272,.006,.027),"redink")
				for side in [-1,1]:
					var spool := MeshInstance3D.new()
					var disc := CylinderMesh.new()
					disc.top_radius = .032
					disc.bottom_radius = .032
					disc.height = .009
					disc.material = paint.material("black")
					spool.mesh = disc
					spool.position = Vector3(side*.067,.042,.008)
					pivot.add_child(spool)
					box(pivot,Vector3(side*.067,.048,.008),Vector3(.018,.004,.022),"chrome")

func set_quality(preset: int, brightness: float, gentle: bool) -> void:
	detail = preset
	soft = gentle
	weather.soft_fx = soft
	weather.set_quality(preset,brightness)
	for row in fixtures:
		row[0].shadow_enabled = row[3] and detail>0
		if not outdoor:
			row[0].distance_fade_shadow = 12. if detail==2 else 5.65
			row[0].distance_fade_length = 5.2 if detail==2 else 3.4
			row[0].distance_fade_begin = 25. if detail==2 else 20.

func slide_lift(amount: float) -> void:
	elevator_open=clampf(amount,.0,1.)
	for panel in cabin_panels:
		panel[0].position.x=panel[1]*(.526+elevator_open*1.061)

func sync(stage: int,tapes: Dictionary,immediate: bool=false) -> void:
	if immediate:
		in_elevator=false
		cabin_alarm=false
		slide_lift(0.)
	powered = stage>=4
	alarm = stage>=7
	if door_body:
		door_open = stage>=6
		door_body.collision_layer = 0 if door_open else 1
		if immediate:
			door_lift = 1.0 if door_open else 0.0
	for key in props:
		props[key].visible = (stage==0) if key=="card" else not tapes.has(key)
	sync_breakers([true,false,true,false] if powered else [false,true,false,true])
	for screen in terminals:
		screen.text="> CÓ MẶT" if tapes.has("tape103") else ("> DÒNG 42" if powered else "> 02:17")
		screen.modulate=paint.color("signal" if tapes.has("tape103") else "mint")
	if immediate and wheelchair and not outdoor:
		roll_time=-1.
		wheelchair.position=Vector3(1.38,.001,-18.53) if stage>=5 else Vector3(4.326,.001,-17.4)
		wheelchair.rotation.y=-1.95 if stage>=5 else -PI*.5
	for row in fixtures:
		if row[2]=="power":
			row[0].light_color = paint.color("teal" if powered else "red")

func sync_breakers(state: Array) -> void:
	for i in range(switch_handles.size()):
		switch_handles[i].position.y=.122 if state[i] else -.122
		switch_handles[i].rotation.x=-.23 if state[i] else .23
		lamps[i].material_override=paint.material("terminal" if state[i] else "lit_red")

func roll() -> void:
	if wheelchair and roll_time<0. and wheelchair.position.x>4.:
		roll_time=0.

func tick(dt: float,eye: Vector3) -> void:
	weather.tick(dt,eye)
	if not drips.is_empty():water(dt,eye)
	if wheelchair and roll_time>=0. and roll_time<2.42:
		roll_time+=dt
		var q := smoothstep(0.,2.4,roll_time)
		wheelchair.position=Vector3(4.326-2.946*q,.001,-17.4-1.13*smoothstep(.69,1.,q))
		wheelchair.rotation.y=-PI*.5-.38*smoothstep(.52,1.,q)
	if not in_elevator and elevator_open>0.:slide_lift(move_toward(elevator_open,0.,dt*1.17))
	time += dt
	blackout = maxf(0,blackout-dt)
	var pulse := .632+.368*sin(time*3.8)
	for row in fixtures:
		var bulb: Light3D = row[0]
		if outdoor:
			bulb.visible=bulb.position.distance_squared_to(eye)<4900.
			if not bulb.visible:continue
		var amount: float = row[1]
		var phase: float = row[5]
		if row[2]=="cabin":
			amount*=.22 if cabin_alarm else .96
		elif row[2]=="emergency":
			amount*=pulse if cabin_alarm else .0
		elif row[2]=="pulse" or row[2]=="power" and not powered:
			amount *= pulse
		elif row[2]=="blink":
			var cycle := fmod(time+phase,6.7)
			if cycle<.46:
				amount *= (.81 if soft else .19) + .15*sin(time*23.+phase)
		if row[4]!="red":
			if blackout>0:
				amount *= .09 if not soft else .47
			elif alarm:
				amount *= .48
		elif alarm:
			amount *= 1.44
		bulb.light_energy = amount
	if door_visual:
		door_lift = move_toward(door_lift,1. if door_open else 0.,dt*1.37)
		door_visual.position.x = smoothstep(0.,1.,door_lift)*1.611
	for fan in fans:
		fan.rotation.y += dt*(1.224 if powered else .152)

func clear_between(a: Vector3,b: Vector3) -> bool:
	var hit := PhysicsRayQueryParameters3D.create(a,b,1)
	hit.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(hit).is_empty()
