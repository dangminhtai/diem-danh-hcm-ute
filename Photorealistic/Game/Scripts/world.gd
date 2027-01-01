extends Node3D

const Finishes = preload("res://Scripts/finishes.gd")
const Halo = preload("res://Shaders/halo.gdshader")
const Ripple = preload("res://Shaders/drip.gdshader")
const Trace = preload("res://Shaders/blood.gdshader")
const Weather = preload("res://Scripts/atmosphere.gd")
const TOP := 12.75

var paint = Finishes.new()
var weather := Weather.new()
var outdoor := true
var campus
var outside_grid: AStarGrid2D
var detail := 1
var interact: Dictionary = {}
var props: Dictionary = {}
var fixtures: Array = []
var solids: Array = []
var room_sources: Array = []
var drips: Array = []
signal water_hit(p: Vector3)
var souvenir: Node3D
var static_world: StaticBody3D
var powered := false
var soft := false
var time := 0.0
var blackout := 0.0
var alarm := false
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
var model: Node3D
var data: Dictionary
var detail_scene: Node3D
var chapter: Dictionary
var dorm_door: StaticBody3D
var shutter_body: StaticBody3D
var dorm_leaf: Node3D
var lift_panels: Array = []
var handset:=preload("res://Scripts/handset.gd").new()
var after_hours: Node3D
var wet_prints: MeshInstance3D
var heel: MeshInstance3D
var heel_fill: OmniLight3D
var wall_clock: MeshInstance3D
var second_hand: MeshInstance3D
var hand_basis: Basis
var examinees: Node3D
var seat: MeshInstance3D
var chair: MeshInstance3D
var fingers: MeshInstance3D
var chair_base: Transform3D
var seat_base: Transform3D
var dark_edge := -1.
var tubes := []
var shards := []
var fall := -1.
var door_amount := 0.
var door_unlocked := false
var dark := 0.
var broken_glass := false

# Discard only Field primitives for which this episode supplies walkable geometry.
func replaced(x: float,z: float) -> bool:
	return (x>=15.9 and x<63.2 and z>=-19.4 and z<=19.5) or (x>=2.1 and x<66 and z>=-312.5 and z<=-300.2) or (x>=-6.55 and x<16.945 and z>=-246.3 and z<=-229.6)

func fit_wings(scene: Node3D, field: Dictionary) -> void:
	chapter=JSON.parse_string(FileAccess.get_file_as_string("res://Models/NightCampus.json"))
	for key in chapter.replace:
		var old := scene.get_node(NodePath(key))
		old.free()
	field.solid=field.solid.filter(func(s):return not replaced(s[0],s[2]))
	field.light=field.light.filter(func(s):return not replaced(s[0],s[2]))
	field.sign=field.sign.filter(func(s):return not replaced(s[1],s[3]))
	for k in ["solid","light","sign","prop"]:
		field[k].append_array(chapter[k])
	data.use=chapter.use
	field.cover.append([[17.6,-19.1],[62.4,17.1]])
	field.cover.append([[2.0,-312.0],[66.0,-300.4]])
	field.cover.append([[-6.6,-245.9],[17.1,-230.1]])
	detail_scene=load("res://Models/NightCampus.glb").instantiate()
	add_child(detail_scene)
	var interior=Finishes.new()
	interior.coat(detail_scene)
	for piece in detail_scene.get_children():
		piece.visibility_range_end=155. if piece.name.begins_with("A") or piece.name=="D1_facade" else 94.
		piece.visibility_range_end_margin=9.

# Stage flight cases stay in the physical world across checkpoint reloads.
# Register them before building either collision or the shared outdoor grid.
const F1_CASES=[Vector3(147.6,0.,-52.),Vector3(141.2,0.,-32.)]
func place_cases() -> void:
	for p in F1_CASES:
		solids.append([p.x,.705,p.z,2.28,1.41,.98,0.])
		var rack:=Node3D.new()
		add_child(rack)
		rack.position=p
		for side in [-1,1]:
			var x:float=side*.57
			box(rack,Vector3(x,.74,0),Vector3(1.115,1.33,.96),"iron")
			for y in [.12,1.04,1.36]:
				box(rack,Vector3(x,y,0),Vector3(1.134,.032,.98),"chrome")
			for z in [-.482,.482]:
				box(rack,Vector3(x,.69,z),Vector3(.32,.118,.019),"chrome")
				box(rack,Vector3(x,.67,z*1.025),Vector3(.24,.057,.023),"iron")
				box(rack,Vector3(x,.94,z),Vector3(.75,.061,.02),"oldpaper")
			for post in [-.49,.49]:
				box(rack,Vector3(x+post,.071,0),Vector3(.082,.142,.783),"iron")

func prepare(preference: int, brightness: float, gentle: bool) -> void:
	outdoor = true
	paint.night_out = true
	detail = preference
	soft = gentle
	var path := "res://Models/Campus"
	data = JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
	model = load(path+".glb").instantiate()
	paint.coat(model)
	add_child(model)
	add_child(weather)
	weather.build(true)
	static_world = StaticBody3D.new()
	add_child(static_world)
	solids = data.solid
	campus = preload("res://Scripts/campus.gd").new()
	campus.build(self)
	place_cases()
	for desc in solids:
		box_collider(static_world,desc)
	box_collider(static_world,[0,.645,27.148,15.212,.243,3.93,0],deg_to_rad(23.05))
	for desc in data.sign:
		var sign_label:=paint.sign(self,desc)
		if desc[0]=="02:15":
			# This text is on the glass, not on the landing.
			sign_label.name="DisplayTime"
			sign_label.reparent(detail_scene.get_node("BrokenPhone"))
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
	for ramp in chapter.ramp:box_collider(static_world,ramp,ramp[7])
	for stamp in chapter.bloody:trace(stamp)
	dorm_door=StaticBody3D.new()
	add_child(dorm_door)
	box_collider(dorm_door,[21.24,1.26,-303.06,1.32,2.52,.135,0])
	dorm_leaf=Node3D.new()
	add_child(dorm_leaf)
	dorm_leaf.position=Vector3(20.598,.05,-303.056)
	box(dorm_leaf,Vector3(.642,1.24,0),Vector3(1.291,2.467,.084),"iron")
	box(dorm_leaf,Vector3(.641,1.612,0),Vector3(1.075,1.417,.099),"glass")
	box(dorm_leaf,Vector3(1.066,1.053,-.094),Vector3(.232,.041,.098),"chrome")
	shutter_body=StaticBody3D.new()
	add_child(shutter_body)
	box_collider(shutter_body,[61.769,1.951,-1.15,.197,3.934,14.01,0])
	for i in range(4):
		for signum_ in [-1.,1.]:
			var part=box(self,Vector3(20.512,1.391+i*4.25,-1.19+signum_*.501),Vector3(.079,2.686,1.002),"lift")
			lift_panels.append([part,signum_,i])
		if i in [0,3]:
			box_collider(static_world,[20.52,1.4+i*4.25,-1.19,.13,2.8,2.1,0])
	place_after_hours()
	# Physical meshes already exist in AfterHours. Aim at the upper edge of each desk.
	interact.papers={"p":Vector3(25.195,TOP+.94,-15.164),"yaw":0.,"radius":2.55}
	interact.search={"p":Vector3(28.84,TOP+.84,-16.185),"yaw":0.,"radius":2.72}
	add_child(handset)
	handset.install(self)
	# Align each pool and strip with an existing housing (geometry.py atrium).
	var corridor_bays:={26:22.,40:32.66,49:43.74}
	for row in fixtures:
		if row[2]!="circuit":continue
		var bulb: Light3D=row[0]
		var strip:=bulb.position
		if strip.z> -8.:
			if not corridor_bays.has(roundi(strip.x)):continue
			bulb.position.x=corridor_bays[roundi(strip.x)]
			bulb.position.z=-6.632
			strip=Vector3(bulb.position.x,TOP+3.756,bulb.position.z)
		elif strip.x>25.:
			strip.y=TOP+3.318
		else:continue # The small lamp over the dial has no fluorescent strip.
		tubes.append(box(self,strip,Vector3(1.484,.041,.143),"lampcold"))
	for row in fixtures:
		var pt: Vector3=row[0].position
		if pt.z< -298 and absf(pt.x-34.)<.01:row[1]=.14
	# Symmetric floor-to-floor body barriers prevent walking out above empty space.
	for j in [1,2,3]:
		box_collider(static_world,[62.307,4.25*j+1.619,-1.13,.182,3.38,14.147,0])
	decorate_story()
	set_progress(0,{})
	weather.env.adjustment_contrast=1.05
	weather.env.adjustment_saturation=.83
	print("Loaded D1-104 — ",solids.size()," colliders, ",interact.size()," interactions, ",paint.cache.size()," materials")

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
		var fall_t:=sqrt(2.*p.y/9.81)
		var close:=eye.distance_squared_to(p)<144.
		pack[1].visible=close and t<fall_t
		if pack[1].visible:pack[1].position=p-Vector3.UP*(4.905*t*t)
		pack[2].visible=close and t>=fall_t and t<fall_t+.724
		if pack[2].visible:
			pack[3].set_shader_parameter("hit",(t-fall_t)/.724)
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
	lamp.distance_fade_begin = 48
	lamp.distance_fade_length = 11
	lamp.distance_fade_shadow = 12
	add_child(lamp)
	if is_equal_approx(desc[1],5.12):
		add_halo(lamp.position,lamp.light_color,Vector2(3.12,3.12),.162)
	elif is_equal_approx(desc[1],.89):
		add_halo(lamp.position-Vector3.UP*.061,lamp.light_color,Vector2(1.45,1.19),.115)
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
		"fan":
			box(pivot,Vector3(0,-.167,0),Vector3(.039,.335,.039),"iron")
			box(pivot,Vector3(0,-.347,0),Vector3(.231,.137,.231),"enamel")
			for i in range(3):
				var wing := Node3D.new()
				wing.rotation.y = i*TAU/3.0
				pivot.add_child(wing)
				box(wing,Vector3(.409,-.364,.012),Vector3(.697,.02,.127),"enamel").rotation.x = .141
			# Q4 stays disconnected when only the lights have power.
			pivot.rotation.y=sin(pivot.position.x*2.+pivot.position.z)

func set_quality(preset: int, brightness: float, gentle: bool) -> void:
	detail = preset
	soft = gentle
	weather.soft_fx = soft
	weather.set_quality(preset,brightness)
	for row in fixtures:
		row[0].shadow_enabled = row[3] and detail>0

func trace(desc: Array) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	var plane := QuadMesh.new()
	var shader := ShaderMaterial.new()
	shader.shader=Trace
	shader.set_shader_parameter("offset",float(desc[0])*3.741)
	shader.set_shader_parameter("pattern",["pool","trail","palm","drip","prints","wet"].find(desc[5]))
	plane.material=shader
	plane.size=Vector2(desc[3],desc[4])
	obj.mesh=plane
	obj.rotation=Vector3(-PI/2 if desc[6]==0 else 0.,desc[7],0)
	obj.position=Vector3(desc[0],desc[1],desc[2])
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	obj.visibility_range_end=47.
	add_child(obj)
	return obj

func set_progress(step: int, items: Dictionary) -> void:
	handset.set_screen(step<2)
	powered=step>=7
	alarm=step in [13,14]
	door_unlocked=step>=2
	dorm_door.collision_layer=0 if door_unlocked else 1
	shutter_body.collision_layer=1 if step>=4 else 0
	detail_scene.get_node("Shutter").visible=step>=4
	detail_scene.get_node("IntactPane").visible=step<15
	detail_scene.get_node("PickupTorch").visible=not items.has("torch")
	detail_scene.get_node("PickupCoat").visible=not items.has("coat")
	detail_scene.get_node("PickupPen").visible=not items.has("pen")
	detail_scene.get_node("BrokenPhone").visible=not items.has("broken")
	detail_scene.get_node("PickupHammer").visible=not items.has("hammer")
	broken_glass=step==15
	for tube in tubes:tube.visible=powered
	for row in fixtures:
		if row.size()==6:row.append(row[1])
		match row[2]:
			"circuit":row[1]=row[6] if powered else 0.
			"sealed":row[1]=row[6] if step>=4 else 0.
			"broken":row[1]=row[6] if not items.has("broken") else 0.
			"phone":row[1]=row[6] if step==0 else .08
	if not broken_glass:clear_shards()

func move_lift(floor_index: int,amount: float) -> void:
	for item in lift_panels:
		item[0].position.z=-1.19+item[1]*(.502+(.968*amount if item[2]==floor_index else 0.))

func clear_shards() -> void:
	for shard in shards:shard[0].queue_free()
	shards.clear()
	fall=-1.

func shatter() -> void:
	clear_shards()
	fall=0.
	var rng:=RandomNumberGenerator.new()
	rng.seed=241015
	for i in 68:
		var mesh:=ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,paint.material("chrome"))
		mesh.surface_set_normal(Vector3.BACK)
		mesh.surface_add_vertex(Vector3(-rng.randf_range(.02,.146),-.027,0))
		mesh.surface_add_vertex(Vector3(rng.randf_range(.023,.128),.007,.008))
		mesh.surface_add_vertex(Vector3(.03,rng.randf_range(.041,.295),0))
		mesh.surface_end()
		var obj:=MeshInstance3D.new()
		obj.mesh=mesh
		add_child(obj)
		obj.position=Vector3(50.33+rng.randf_range(-1.041,1.041),TOP+rng.randf_range(1.137,2.958),-18.905)
		shards.append([obj,obj.position,Vector3(rng.randf_range(-.76,.76),rng.randf_range(-1.676,1.83),rng.randf_range(-3.166,.891))])

func tick(dt: float,eye: Vector3) -> void:
	weather.tick(dt,eye)
	if not drips.is_empty():water(dt,eye)
	time += dt
	blackout = maxf(0,blackout-dt)
	if powered and eye.distance_squared_to(wall_clock.position)<144.:
		# The seconds gear tries to advance, then springs back to the same second.
		var phase_ := fmod(time,1.)
		# Three damped half-swings. Hold exactly on the notch for the rest
		# of each second, independent of the time the close-up is entered.
		second_hand.basis=hand_basis
		if phase_<.45:
			var offset:=.083*sin(phase_*PI/.15)*exp(-phase_*7.)
			second_hand.basis=hand_basis*Basis(Vector3.FORWARD,offset)
	# The luminous strip must go out with the pool of light behind the pursuer.
	for tube in tubes:
		var behind: bool=dark_edge>=0. and tube.position.z> -8.05 and tube.position.x<dark_edge
		tube.visible=powered and (soft or (blackout<=0. and not behind))
	var pulse := .632+.368*sin(time*3.8)
	for row in fixtures:
		var bulb: Light3D = row[0]
		bulb.visible=bulb.position.distance_squared_to(eye)<4900.
		if not bulb.visible:continue
		var amount: float = row[1]
		var phase: float = row[5]
		if row[2]=="pulse" or row[2]=="power" and not powered:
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
		if dark_edge>=0. and bulb.position.y>TOP and bulb.position.z> -8.05 and bulb.position.z< -3.:
			amount*=lerpf(.36 if soft else .025,1.,smoothstep(dark_edge-.75,dark_edge+.75,bulb.position.x))
		bulb.light_energy = amount
	var inside: bool=eye.z< -301.28 and eye.z> -311.4 and eye.x>2.4 and eye.x<65.6 or eye.x>17.58 and eye.x<62.39 and eye.z> -19. and eye.z<17.1
	dark=move_toward(dark,1. if inside else 0.,dt*1.86)
	weather.env.ambient_light_energy=lerpf(.187,.069,dark)
	weather.env.fog_density=lerpf(.0176,.0076,dark)
	weather.env.volumetric_fog_density=lerpf(.026,.012,dark)
	weather.moon.light_energy*=lerpf(.82,.109,dark)
	door_amount=move_toward(door_amount,1. if door_unlocked else 0.,dt*1.62)
	dorm_leaf.rotation.y=-smoothstep(0.,1.,door_amount)*1.57
	if fall>=0.:
		fall+=dt
		for item in shards:
			var part: MeshInstance3D=item[0]
			part.position=item[1]+item[2]*fall-Vector3.UP*(4.905*fall*fall)
			if part.position.z> -18.93 and part.position.y<=TOP+.025:
				part.position.y=TOP+.025
				part.rotation.x=-PI*.5
			else:part.rotation+=Vector3(6.,3.,2.)*dt
		if fall>2.73:clear_shards()

func clear_between(a: Vector3,b: Vector3) -> bool:
	var hit := PhysicsRayQueryParameters3D.create(a,b,1)
	hit.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(hit).is_empty()

# Local +Z is the printed face. Neither the photograph nor the strokes create a target.
func print_plane(parent: Node3D, tex: Texture2D, size: Vector2, pos: Vector3, ink:=false) -> MeshInstance3D:
	var plane:=QuadMesh.new()
	plane.size=size
	var paper:=StandardMaterial3D.new()
	paper.albedo_texture=tex
	paper.roughness=.85
	paper.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if ink:
		paper.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	else:
		paper.emission_enabled=true
		paper.emission_texture=tex
		paper.emission=Color.WHITE
		paper.emission_energy_multiplier=.19
	plane.material=paper
	var pic:=MeshInstance3D.new()
	pic.mesh=plane
	pic.position=pos
	pic.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pic.visibility_range_end=14.
	parent.add_child(pic)
	return pic

func decorate_story() -> void:
	souvenir=Node3D.new()
	souvenir.name="Keepsake"
	add_child(souvenir)
	souvenir.position=Vector3(19.474,1.604,-309.271)
	souvenir.rotation.z=-.066
	box(souvenir,Vector3.ZERO,Vector3(.295,.325,.007),"oldpaper")
	print_plane(souvenir,preload("res://UI/keepsake.png"),Vector2(.269,.269),Vector3(0,.013,.0048))
	box(souvenir,Vector3(.012,.154,.01),Vector3(.016,.016,.014),"redink")
	var mark:=print_plane(self,preload("res://UI/last_line.svg"),Vector2(1.21,.403),Vector3(30.935,TOP+.806,-13.54),true)
	mark.name="LastLine"
	mark.rotation=Vector3(-PI/2,PI/2,0.)
	# Mount to the corridor side of the pillar between the two classroom doors.
	var x:=29.98
	box(self,Vector3(x,TOP+1.54,-7.933),Vector3(.72,.55,.04),"file")
	box(self,Vector3(x,TOP+1.54,-7.91),Vector3(.67,.49,.012),"oldpaper")
	for row in [["SƠ ĐỒ DÂY",1.702,.064],["Q4          Đ4",1.568,.058],["Q4   •   DỘT",1.392,.041]]:
		paint.sign(self,[row[0],x,TOP+row[1],-7.896,row[2],"ink",0,0,"bold",true])
	interact["diagram"]={"p":Vector3(x,TOP+1.54,-7.882),"yaw":0.,"radius":2.38}

# The nearby desk has a generous controller cone. It must stay silent over the print.
func looking_at_print(camera: Camera3D) -> bool:
	var eye:=souvenir.to_local(camera.global_position)
	var ray:=souvenir.global_basis.inverse()*(-camera.global_basis.z)
	if ray.z>=-.001 or eye.z<=0.:return false
	var hit:=eye-ray*(eye.z/ray.z)
	return absf(hit.x)<.164 and absf(hit.y)<.179

func place_after_hours() -> void:
	after_hours=preload("res://Models/AfterHours.glb").instantiate()
	add_child(after_hours)
	heel=after_hours.get_node("Heel")
	var centre:=heel.to_global(heel.get_aabb().get_center())
	interact.heel={"p":centre,"radius":2.52,"yaw":0.}
	heel_fill=OmniLight3D.new()
	heel_fill.light_color=Color("e4f4f2")
	heel_fill.position=centre+Vector3(-.12,.29,.11)
	heel_fill.omni_range=.73
	heel_fill.light_energy=.115
	heel_fill.light_volumetric_fog_energy=0.
	heel_fill.hide()
	add_child(heel_fill)
	wall_clock=after_hours.get_node("WallClock")
	var glass := preload("res://Models/ClockGlass.glb").instantiate()
	glass.name="ClockGlass"
	wall_clock.add_child(glass)
	var crystal: MeshInstance3D=glass.get_node("Crystal")
	crystal.visibility_range_end=16.
	crystal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	second_hand=after_hours.get_node("SecondHand")
	hand_basis=second_hand.basis
	seat=after_hours.get_node("Scrape")
	seat_base=seat.transform
	chair=after_hours.get_node("EmptySeat")
	chair_base=chair.transform
	fingers=after_hours.get_node("Fingers")
	for item in after_hours.get_children():
		item.visibility_range_end=45.
		item.visibility_range_end_margin=4.
	examinees=Node3D.new()
	add_child(examinees)
	var student: MeshInstance3D=after_hours.get_node("Examinee")
	student.reparent(examinees)
	# Reconstruct the class before the chairs fell. Source/tai/geometry.py desk()
	# stores each desk's yaw in its collider. Two places at the stained desk
	# are empty, and the hanging coat already occupies one more place.
	var jacket: Vector3=after_hours.get_node("LeftBehind").position
	var pen: Vector3=interact.pen.p
	var occupied:=0
	for box in chapter.solid:
		if box[3]!=1.531 or box[4]!=.79 or box[5]!=.56:continue
		var desk:=Vector3(box[0],TOP,box[2])
		if desk.distance_squared_to(Vector3(pen.x,TOP,pen.z))<.6:continue
		for side in [-1,1]:
			var spot:=desk+Vector3(.392*side,0.,.545).rotated(Vector3.UP,box[6])
			if spot.distance_squared_to(jacket)<.09:continue
			var shadow:=student if occupied==0 else student.duplicate() as MeshInstance3D
			if occupied>0:examinees.add_child(shadow)
			shadow.position=spot
			shadow.rotation.y=box[6]-PI+.09*sin(spot.x*43.+spot.z)
			shadow.scale.y=.98+.045*cos(spot.x+spot.z)
			shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			occupied+=1
	wet_prints=trace([10.86,.013,-246.42,.716,.485,"wet",0,.054])
	reset_apparitions()

func move_seat(amount: float) -> void:
	seat.transform=seat_base
	seat.position+=Vector3(.326,0.,-.176)*amount
	seat.rotate_y(.31*amount)

func restore_traces(seen: Dictionary) -> void:
	# A checkpoint remembers the result, never the animation or its sound.
	wet_prints.visible=seen.has("courtyard")
	if seen.has("scrape"):move_seat(1.)
	if seen.has("desk_slide"):chair.position=chair_base.origin+Vector3.RIGHT*.19
	if seen.has("empty_seat"):chair.rotate_y(-1.31)

func reset_apparitions() -> void:
	wet_prints.hide()
	heel_fill.hide()
	seat.transform=seat_base
	chair.transform=chair_base
	examinees.hide()
	fingers.hide()
	dark_edge=-1.
	second_hand.basis=hand_basis
