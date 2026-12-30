extends CharacterBody3D

var view := Node3D.new()
var camera := Camera3D.new()
var torch := SpotLight3D.new()
var spill := SpotLight3D.new()
var strobe := OmniLight3D.new()
var hand := Node3D.new()
var flashlight := true
var hidden := false
var standing := true
var running := false
var moving := false
var exhausted := false
var energy := 1.0
var charge := 1.0
var flash_timer := 0.0
var pitch := 0.0
var speed := 0.0
var stride := 0.0
var head_time := 0.0
var step_clock := .2
var weight := 0.0
var breath := 0.0
var sense := 1.0
var sway := Vector2.ZERO
var shake := 0.0
var preference := 1
var reduced := false
var hide_heading := 0.0
var motion := Vector2.ZERO
var outdoor_rush := false
var pocket_reach:=0.
var beam_material: StandardMaterial3D
signal step(intensity: float)
signal breathe

func setup() -> void:
	name = "NguoiTruc"
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = .41
	floor_max_angle = deg_to_rad(49)
	floor_constant_speed = true
	safe_margin = .003
	var shape := CapsuleShape3D.new()
	shape.height = 1.75
	shape.radius = .265
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = .881
	add_child(collider)
	add_child(view)
	view.position.y = 1.645
	view.add_child(camera)
	camera.fov = 69
	camera.near = .033
	camera.far = 156
	camera.current = true
	camera.add_child(torch)
	torch.position = Vector3(.153,-.127,-.138)
	torch.spot_range = 23
	torch.spot_angle = 23.6
	torch.spot_attenuation = 1.17
	torch.spot_angle_attenuation = 1.62
	torch.shadow_enabled = true
	torch.shadow_bias = .041
	torch.shadow_normal_bias = .817
	torch.light_volumetric_fog_energy = .58
	torch.light_color = Color("ffefd4")
	torch.light_size = .025
	camera.add_child(spill)
	spill.position = Vector3(.115,-.091,.026)
	spill.spot_range = 9.01
	spill.spot_angle = 49
	spill.spot_attenuation = 1.111
	spill.spot_angle_attenuation = 1.174
	spill.light_volumetric_fog_energy = .14
	spill.light_color = Color("dbecff")
	camera.add_child(strobe)
	strobe.position = Vector3(.015,-.14,-.216)
	strobe.omni_range = 14.5
	strobe.light_color = Color("d7eaff")
	strobe.light_volumetric_fog_energy = .33
	strobe.visible = false
	camera.add_child(hand)
	assemble_torch()
	var cookie := Image.create(256,256,false,Image.FORMAT_L8)
	for j in range(256):
		for i in range(256):
			var d := Vector2(i-127.5,j-127.5)/127.5
			var r := d.length()
			var hotspot := 1.-smoothstep(.06,.52,r)
			var spill_cone := 1.-smoothstep(.46,.985,r)
			var asym := .012*sin(d.x*3.1+d.y*2.4)*(1.-smoothstep(.65,.98,r))
			var radial := clampf((.54+.41*hotspot)*spill_cone+asym,0.,1.)
			cookie.set_pixel(i,j,Color(radial,radial,radial))
	cookie.generate_mipmaps()
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		torch.light_projector = ImageTexture.create_from_image(cookie)
	reset_at(Vector3(-30.67,.131,123.27),-.028,.086)

func assemble_torch() -> void:
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("1d2326")
	rubber.metallic = .36
	rubber.roughness = .48
	var metal := rubber.duplicate() as StandardMaterial3D
	metal.albedo_color = Color("474e50")
	metal.metallic = .76
	metal.roughness = .27
	var rim := metal.duplicate() as StandardMaterial3D
	rim.albedo_color = Color("ab8c5e")
	beam_material = StandardMaterial3D.new()
	beam_material.emission_enabled = true
	beam_material.emission = Color("efc288")
	cylinder(.041,.041,.29,.11,rubber)
	cylinder(.075,.047,.086,-.063,metal)
	cylinder(.077,.077,.052,-.128,rubber)
	for i in range(8):
		cylinder(.047+i*.004,.05+i*.004,.0045,-.023-i*.011,rubber)
	for i in range(14):
		cylinder(.043,.044,.003,.016+i*.007,metal)
	cylinder(.078,.078,.009,-.112,rim)
	cylinder(.078,.078,.005,-.148,metal)
	cylinder(.074,.074,.006,-.153,beam_material)
	cylinder(.043,.043,.012,.017,rim)
	var clip := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(.021,.013,.042)
	shape.material = metal
	clip.mesh = shape
	clip.position = Vector3(0,.045,.058)
	clip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hand.add_child(clip)
	for i in range(3):
		var light := MeshInstance3D.new()
		var led := BoxMesh.new()
		led.size = Vector3(.006,.003,.004)
		led.material = beam_material
		light.mesh = led
		light.position = Vector3(0,.052,.05+i*.008)
		light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hand.add_child(light)

func cylinder(top: float,bottom: float,h: float,z: float,m: Material) -> void:
	var p := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.radial_segments = 32
	c.rings = 1
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.material = m
	p.mesh = c
	p.rotation.x = -PI/2
	p.position.z = z
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hand.add_child(p)

func reset_at(p: Vector3,yaw: float,looking: float=0.) -> void:
	position = p
	rotation.y = yaw
	pitch = looking
	view.rotation = Vector3(pitch,0,0)
	camera.rotation = Vector3.ZERO
	camera.position = Vector3.ZERO
	velocity = Vector3.ZERO
	view.position = Vector3(0,1.645,0)
	energy = 1.
	breath = 0.
	charge = 1.
	exhausted = false
	flash_timer = 0.
	shake = 0.
	moving = false
	running = false
	hidden = false
	standing = true
	weight = 0.
	flashlight = true
	head_time = 0.
	sway = Vector2.ZERO
	visual(0,0,true)

func aim(delta: Vector2) -> void:
	rotation.y -= delta.x*.00208*sense
	if hidden:
		rotation.y = hide_heading+clampf(wrapf(rotation.y-hide_heading,-PI,PI),-.57,.57)
	pitch = clampf(pitch-delta.y*.00208*sense,-1.38,1.37)
	if hidden:
		pitch = clampf(pitch,-.32,.32)
	view.rotation.x = pitch
	sway = (sway+delta*.00042).limit_length(.062)

func fire() -> bool:
	if charge < .999 or hidden:
		return false
	charge = 0
	flash_timer = .29
	shake = .024
	return true

func tick(dt: float, fear: float, can_move: bool, simulated=false, vector=Vector2.ZERO, fast=false, low=false, pace:=1.) -> void:
	var direction := Vector2.ZERO
	var want_sprint := false
	var crouch := false
	if can_move and not hidden:
		if simulated:
			direction = vector.limit_length()
			want_sprint = fast
			crouch = low
		else:
			direction = Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))).limit_length()
			want_sprint = Input.is_key_pressed(KEY_SHIFT)
			crouch = Input.is_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_C)
	standing = not crouch
	motion = direction
	charge = minf(1.,charge+dt/15.)
	if energy>.32:
		exhausted = false
	running = want_sprint and not exhausted and direction.length_squared()>.01 and standing
	if running:
		var drain := .071 if outdoor_rush else .129
		energy = maxf(0.,energy-dt*drain)
		if energy <= .014:
			exhausted = true
	else:
		var regen := (.22 if not moving else .165) if outdoor_rush else (.139 if not moving else .104)
		energy = minf(1.,energy+dt*regen)
	var sprint_speed := 6.18 if outdoor_rush else 5.72
	speed = (sprint_speed if running else (3.21 if standing else 1.44))*pace
	var wish := transform.basis*Vector3(direction.x,0,direction.y)*speed
	velocity.x = move_toward(velocity.x,wish.x,dt*24.)
	velocity.z = move_toward(velocity.z,wish.z,dt*24.)
	velocity.y = -1. if is_on_floor() else maxf(-16.,velocity.y-dt*21.)
	if not hidden:
		move_and_slide()
	else:
		velocity = Vector3.ZERO
	var actual := Vector2(velocity.x,velocity.z).length()
	moving = actual>.25 and not hidden and direction.length_squared()>.01
	weight = move_toward(weight,1. if moving else 0.,dt*7.)
	if moving:
		stride += dt*actual*(2.127 if running else 2.42)
		step_clock -= dt*actual
		if step_clock<0. and is_on_floor():
			step_clock = 1.68 if running else (1.446 if standing else 1.133)
			step.emit(1. if running else (.6 if standing else .16))
	breath -= dt
	if energy<.53 and breath<0:
		breath = lerpf(1.59,2.62,energy/.53)
		breathe.emit()
	visual(dt,fear,can_move)

func visual(dt: float,fear: float,show_gear: bool) -> void:
	head_time += dt
	sway = sway.lerp(Vector2.ZERO,minf(1.,10.*dt))
	shake = maxf(0.,shake-dt*.135)
	flash_timer = maxf(0.,flash_timer-dt)
	var bob := weight*(1.26 if running else 1.)*(.14 if reduced else 1.)
	var f := fear*(.2 if reduced else 1.)
	var jitter := (shake+f*.004)*(.22 if reduced else 1.)
	var y := (1.638 if standing else 1.085) if not hidden else 1.55
	view.position.y = lerpf(view.position.y,y,minf(1.,dt*9.))
	view.rotation.x = pitch
	camera.position = Vector3(sin(stride)*.034*bob,sin(stride*2.)*.027*bob+.006*sin(head_time*1.83),0)
	camera.rotation.z = sin(stride)*.009*bob+f*.011*sin(head_time*6.4)+jitter*cos(head_time*65.1)
	camera.rotation.x = jitter*sin(head_time*58.4)
	camera.fov = lerpf(camera.fov,69.+(4.5 if running and not reduced else 0.)+1.32*f,dt*6.)
	torch.rotation = Vector3(sway.y*.42+sin(stride)*.019*bob,.017+sway.x*.42+cos(stride)*.021*bob,0)
	var lift := 0. if flashlight else -.097
	# Keep the hand inside the collision capsule even when leaning close to a wall.
	hand.scale = Vector3.ONE*.772*.427
	hand.position = Vector3(.297+.019*bob*sin(stride)+sway.x*.38,-.242+lift-.014*bob*cos(stride*2.)+sway.y*.27,-.292)*.427
	hand.rotation = Vector3(.112+.058*bob*sin(stride)+lift*3.+sway.y,.36+cos(stride)*.072*bob+sway.x,.06*sin(stride))
	# Absent-minded reach for the phone, without changing the player’s aim.
	if pocket_reach>0.:
		hand.position+=Vector3(-.036,-.107,.016)*pocket_reach
		hand.rotation.x-=.39*pocket_reach
		torch.rotation.x-=.43*pocket_reach
		if not reduced:camera.rotation.x-=.074*pocket_reach
	hand.visible = show_gear and not hidden
	torch.visible = flashlight and show_gear and not hidden
	spill.visible = torch.visible
	torch.light_energy = 6.74*(1.-.077*f*sin(head_time*34.))
	spill.light_energy = .7
	beam_material.emission_energy_multiplier = 1.55 if flashlight else .03
	strobe.visible = flash_timer>0 and not hidden
	strobe.light_energy = (7. if reduced else 21.)*pow(flash_timer/.29,2.1)
