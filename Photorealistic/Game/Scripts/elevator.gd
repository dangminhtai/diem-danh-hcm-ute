extends RefCounted
# The cab shares its mesh and sliding doors with the level. The ride leads directly
# into the same corridor in which control returns to the player.
var time := 0.
var entering := true
var loaded := false
var eye := Vector3.ZERO
var from_basis := Basis.IDENTITY
var last_event := 0
var skip := false

func start(g, next: int) -> void:
	time=0.
	entering=next==2
	loaded=false
	skip=false
	last_event=0
	eye=g.player.camera.global_position
	from_basis=g.player.camera.global_basis.orthonormalized()
	g.set_mode("transition")
	g.narration_time=0.
	g.stress=0.
	g.shock=0.
	g.audio.play("breaker",-11.4,.83,true)
	if not entering:
		g.menu_eye.position=eye
		g.menu_eye.basis=from_basis
		g.menu_eye.fov=g.player.camera.fov
		g.menu_eye.current=true
		g.player.visual(.0,.0,false)
		g.player.strobe.visible=false
		g.world.in_elevator=true
		g.world.cabin_alarm=true
		g.world.readout.text="↓   00"
		g.audio.play("sliding_door",-12.6,1.12,true)

func advance(g,dt: float) -> void:
	time+=dt
	if skip:
		g.fade=move_toward(g.fade,1.,dt*6.9)
		if g.fade>=.998:finish(g)
		return
	if entering:arrive(g,dt)
	else:depart(g,dt)

func arrive(g,dt: float) -> void:
	if time<.44:
		g.fade=smoothstep(.0,.4,time)
		return
	if not loaded:
		g.fade=1.
		g.install_level(false)
		g.world.sync(2,{},true)
		g.world.in_elevator=true
		g.player.visual(.0,.0,false)
		g.player.strobe.visible=false
		g.menu_eye.current=true
		g.menu_eye.fov=66.
		g.enemy.awake=false
		g.enemy.visible=false
		g.world.readout.text="↑   00"
		g.audio.wind_lift()
		loaded=true
	g.fade=1.-smoothstep(.53,1.14,time)
	var stride:=smoothstep(4.01,5.79,time)
	var jitter:=sin(time*54.1)*.007*(.14 if g.settings.reduced else 1.)*(1.-stride)
	g.menu_eye.position=Vector3(lerpf(-.124,.103,stride),1.646+jitter+.017*sin(time*6.3)*(1.-stride),lerpf(24.534,19.457,stride))
	g.menu_eye.rotation=Vector3(lerpf(.067,-.034,stride)+jitter*.21,lerpf(-.024,.169,smoothstep(4.74,5.77,time)),jitter*.47)
	g.menu_eye.fov=lerpf(66.,69.,stride)
	g.world.slide_lift(smoothstep(3.372,4.344,time))
	if time>1.39 and last_event<1:
		last_event=1
		g.world.readout.text="↑   01"
		g.audio.located("three",Vector3(-1.43,1.718,24.684),-7.7,.81,7.)
	if time>2.23 and last_event<2:
		last_event=2
		g.world.blackout=.24
		g.world.cabin_alarm=true
		g.world.readout.text="  42  "
		g.shock=.178 if not g.settings.reduced else .019
		g.audio.play("static",-17.,.942)
	if time>3.25 and last_event<3:
		last_event=3
		g.world.cabin_alarm=false
		g.world.readout.text="A11"
		g.audio.play("sliding_door",-11.5,1.08,true)
		g.enemy.apparate(Vector3(.18,.008,11.35),g.menu_eye.position,2.)
	if time>4.48 and last_event<4:
		last_event=4
		g.world.blackout=.189
		g.enemy.visible=false
		g.audio.located("knock",Vector3(.719,1.659,10.88),-6.3,.72,22.)
	if time>5.8:
		finish(g)
		return
	if g.enemy.visible:
		g.enemy.elapsed+=dt
		g.enemy.animate(dt)
	g.world.tick(dt,g.menu_eye.position)

func depart(g,dt: float) -> void:
	var k:=smoothstep(.0,.63,time)
	var rush:=smoothstep(.561,1.976,time)
	var a:=Vector3(.036,1.609,20.38)
	var b:=Vector3(-.044,1.628,23.558)
	g.menu_eye.position=eye.lerp(a,k).lerp(b,rush)
	g.menu_eye.basis=from_basis.slerp(Basis(Vector3.UP,PI),k)
	g.menu_eye.fov=lerpf(69.,63.,rush)
	g.world.slide_lift(smoothstep(.04,.896,time))
	if time>1.39 and last_event<1:
		last_event=1
		g.audio.play("whisper",-12.1,.84,true)
	if time>1.83 and last_event<2:
		last_event=2
		g.audio.play("slam",-9.2,.72,true)
		g.world.blackout=.51
	g.fade=smoothstep(1.85,2.29,time)
	g.world.tick(dt,g.menu_eye.position)
	if time>=2.36:finish(g)

func finish(g) -> void:
	g.audio.motor.stop()
	if g.echo.step!="":
		await g.resume_echo()
		return
	g.start_from_save()
	if not skip and entering:
		g.world.slide_lift(1.)
		g.fade=0.
		g.audio.play("click",-14.,.71,true)
