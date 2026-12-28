extends CharacterBody3D

const Routes = preload("res://Scripts/routes.gd")
const MODEL = preload("res://Models/Caller.glb")
const PATROL = [Vector3(0,0,-14),Vector3(.73,0,-4),Vector3(0,0,6.7),Vector3(-.5,0,15.9),
	Vector3(.5,0,4.9),Vector3(0,0,-3.3),Vector3(-5.1,0,-7.3),Vector3(.57,0,-13.8)]
var world
var graph = Routes.new()
var rig: Node3D
var head: Node3D
var body: Node3D
var skirt: Node3D
var arms := []
var state := "silent"
var awake := false
var hunting := false
var force_chase := false
var hurt := 0.
var stress := 0.
var observed := false
var seen_grace := 0.
var repath := 0.
var path := PackedVector2Array()
var path_index := 0
var destination := Vector3.ZERO
var memory := Vector3.ZERO
var elapsed := 0.
var gait := .0
var patrol_index := 0
var delay := .0
var footsteps := .0
var bellow := .0
var glimpse := .0
var stuck := .0
var soft_mode := false
var safe := 0.
var speed_scalar := 1.
var distance := 1000.
var body_radius := .215
signal found
signal footsteps_at(p: Vector3)
signal howl_at(p: Vector3)

func install(level) -> void:
	world = level
	collision_layer = 4
	collision_mask = 1
	name = "NguoiGoiTen"
	var shape := CapsuleShape3D.new()
	shape.radius = body_radius
	shape.height = 1.83
	var hitbox := CollisionShape3D.new()
	hitbox.shape = shape
	hitbox.position.y = .92
	add_child(hitbox)
	floor_snap_length = .5
	floor_max_angle = deg_to_rad(52.)
	safe_margin = .004
	rig = MODEL.instantiate()
	add_child(rig)
	world.paint.coat(rig)
	body = rig.get_node("Body")
	skirt = rig.get_node("Skirt")
	head = rig.get_node("Head")
	head.reparent(body,false)
	var idx := 0
	for suffix in ["L","R"]:
		var upper = rig.get_node("Upper"+suffix)
		var lower = rig.get_node("Lower"+suffix)
		upper.reparent(body,false)
		lower.reparent(upper,false)
		var side := -1. if idx==0 else 1.
		upper.position = Vector3(side*.208,1.664,.016)
		lower.position = Vector3(side*.103,-.486,.025)
		arms.append([upper,lower,side])
		idx+=1
	head.position = Vector3(0,1.895,.164)
	visible = false
	if world.has_method("set_grid"):graph=world.graph
	else:graph.prepare(world,.251)
	animate(.01)

func phase(stage: int, player_position: Vector3, resume: bool=false) -> void:
	graph.door(stage>=6)
	if stage<4:
		visible = false
		awake = false
		return
	if stage==8:
		awake = false
		visible = false
		return
	if not awake or resume:
		spawn(Vector3(.05,.085,-17.42 if player_position.z>0 else 17.45),false)
		safe = 3.34 if resume else 1.54
		patrol_index = 1 if position.z<0 else 4
		delay = 1.3
	if stage==7:
		spawn(Vector3(-.08,.1,-19.19),true)
		delay = 2.62

func spawn(p: Vector3, forced: bool) -> void:
	global_position = p
	visible = true
	awake = true
	hunting = forced
	force_chase = forced
	hurt = 0
	stress = 0
	seen_grace = .0
	repath = 0.
	delay = .0
	glimpse = 0.
	path.clear()
	destination = p
	velocity = Vector3.ZERO
	rotation = Vector3.ZERO
	state = "pursuit" if forced else "roam"

func apparate(p: Vector3,focus: Vector3,duration: float) -> void:
	if awake:
		return
	visible = true
	global_position = p
	glimpse = duration
	rotation.y = atan2(focus.x-p.x,focus.z-p.z)
	state = "apparition"
	animate(0)

func stun(origin: Vector3,forward: Vector3) -> bool:
	if not awake or not visible:
		return false
	var target := global_position+Vector3.UP*1.53
	var vec := target-origin
	if vec.length()<12. and forward.dot(vec.normalized())>.65 and world.clear_between(origin,target):
		hurt = 2.61 if not force_chase else 1.53
		seen_grace = 0.
		hunting = false
		state = "stunned"
		velocity = Vector3.ZERO
		repath = 0.
		return true
	return false

func mark_noise(p: Vector3,radius: float) -> void:
	if not awake or force_chase or hurt>0. or safe>0.:
		return
	if global_position.distance_to(p) <= radius and not hunting:
		memory = p
		seen_grace = maxf(3.1,seen_grace)
		state = "search"
		repath = minf(.13,repath)

func update_route(dest: Vector3) -> void:
	destination = dest
	path = graph.path(global_position,dest)
	path_index = 1 if path.size()>=2 else 0
	repath = .36 if hunting else .86

func find_way(dest: Vector3) -> Vector3:
	if repath<=0. or (hunting and destination.distance_squared_to(dest)>2.31):
		update_route(dest)
	var current := Vector2(position.x,position.z)
	while path_index<path.size() and current.distance_squared_to(path[path_index]) < .053:
		path_index += 1
	if path_index>=path.size():
		if current.distance_to(Vector2(dest.x,dest.z))<.7:
			return Vector3(dest.x-position.x,0,dest.z-position.z).normalized()
		return Vector3.ZERO
	var next := path[path_index]
	return Vector3(next.x-position.x,0,next.y-position.z).normalized()

func tick(dt: float,player, stage: int, tape_count: int) -> void:
	elapsed += dt
	if not awake:
		if visible:
			glimpse -= dt
			animate(dt)
			if glimpse<=0:
				visible = false
		stress = move_toward(stress,0,dt)
		return
	var pos: Vector3 = player.global_position
	distance = position.distance_to(pos)
	bellow -= dt
	safe -= dt
	repath -= dt
	delay -= dt
	hurt -= dt
	seen_grace -= dt
	var delta_p := pos-position
	var eyes := position+Vector3.UP*1.62
	var look: Vector3 = pos+Vector3.UP*(1.4 if player.standing else .9)
	var near := distance<3.24
	var view_angle := global_transform.basis.z.dot(delta_p.normalized())
	var reach := (17.4 if player.flashlight else (11.6 if player.standing else 6.38))
	if hunting:
		reach += 3.8
	var los: bool = not player.hidden and distance<(32. if world.outdoor else 24.) and world.clear_between(eyes,look)
	observed = los and distance<reach and (view_angle>-.06 or near or hunting)
	if hurt>0. or delay>0. or safe>0.:
		if hurt>0.:
			state = "stunned"
		velocity = Vector3.ZERO
		stress = move_toward(stress,.34,dt)
		animate(dt)
		return
	if force_chase or (observed and not player.hidden):
		if not hunting and bellow<0:
			bellow = 6.97
			howl_at.emit(eyes)
		hunting = true
		seen_grace = 2.51
		memory = pos
	elif player.hidden:
		hunting = false
		if seen_grace<=0.01:
			seen_grace = -1.
	elif hunting and seen_grace<.88:
		hunting = false
	var desired := memory
	var move_speed := 1.375
	if hunting:
		state = "pursuit"
		move_speed = (3.18+.138*tape_count) if not force_chase else (4.26 if stage==7 else 4.321)
	elif seen_grace>0.:
		state = "search"
		move_speed = 2.03
	elif not force_chase:
		state = "roam"
		desired = PATROL[patrol_index]
		if position.distance_to(desired)<.868 or (player.hidden and pos.distance_to(desired)<3.21):
			patrol_index = (patrol_index+1)%PATROL.size()
			desired = PATROL[patrol_index]
			repath = 0.
	var dir := find_way(desired)
	if los and distance<1.31 and hunting:
		dir = Vector3(delta_p.x,0,delta_p.z).normalized()
	if dir.length_squared()>.03:
		rotation.y = lerp_angle(rotation.y,atan2(dir.x,dir.z),minf(1.,dt*(10.2 if hunting else 4.2)))
	velocity = dir*move_speed*speed_scalar
	velocity.y = -1.8
	var before := position
	move_and_slide()
	var traveled := position.distance_to(before)
	if dir.length_squared()>.03 and traveled<dt*.23:
		stuck += dt
	else:
		stuck = 0.
	if stuck>.79:
		stuck = 0.
		repath = 0.
		if state=="roam":
			patrol_index = (patrol_index+1)%PATROL.size()
	gait += traveled*2.974
	footsteps -= traveled
	if footsteps<=0:
		footsteps = 1.133 if hunting else 1.35
		footsteps_at.emit(position+Vector3.UP*.21)
	var target := clampf(1.-distance/13.,0.,1.)*(.44 if player.hidden else 1.)
	if hunting:
		target = maxf(.57,target)
	stress = move_toward(stress,target,dt*(1.41 if target>stress else .52))
	animate(dt)
	if distance<1.014 and los and not player.hidden:
		found.emit()

func animate(dt: float) -> void:
	var attack := 1. if hunting else 0.
	var dazed := 1. if hurt>0. else 0.
	var crawl := sin(gait)
	var twist := sin(elapsed*1.43)
	var jerk := pow(maxf(0,sin(elapsed*3.1)),14.)*sin(elapsed*47.)*.19
	if soft_mode:
		jerk *= .21
	rig.position = Vector3(.014*crawl,.027*sin(elapsed*1.82)+.027*absf(crawl),0)
	skirt.rotation = Vector3(.039*twist,.064*crawl,.027*crawl)
	body.rotation = Vector3(.026*twist+.115*attack-.097*dazed,.085*crawl,.036*crawl)
	body.position = Vector3(.009*twist,.014*twist,-.088*attack+.077*dazed)
	head.rotation = Vector3(.159+.071*twist+.329*attack+jerk-.726*dazed,.113*twist+jerk,.19+.089*twist+jerk*2.+dazed*.57)
	for pair in arms:
		var side: float = pair[2]
		pair[0].rotation = Vector3(side*crawl*.382-.54*attack-.046+1.28*dazed,side*.041,side*(.15+.021*twist+.157*attack))
		pair[1].rotation = Vector3(-.144-side*.091*twist-.584*attack-.63*dazed,.11*crawl,-.217*side)
