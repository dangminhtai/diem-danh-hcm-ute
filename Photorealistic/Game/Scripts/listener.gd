extends RefCounted
# The listener may follow a *sound*, a sighting or a prediction. A wall or
# darkness breaks the trail. Never give the pathfinder an unseen player.
const SPEED = [[3.54,4.72,5.31],[3.92,4.98,5.43]]
var last := Vector3.ZERO
var heading := Vector3.ZERO
var destination := Vector3.ZERO
var mode := "listen"
var unseen := 0.
var evaluate_in := 0.
var grace := 0.
var bait := Vector3.INF
var bait_left := 0.
var cooldown := 0.
var pulse := 0.
var tap := 0
var next_tap := 0.
var last_step := -1
var place := -1
var passing := 0
var second := false
var dazzled := false
var warned := false
var habits := 0
var search := 0
var seen := false

func start(ch, across:bool) -> void:
	second=across
	var enemy=ch.g.enemy
	var origin:Vector3=ch.stage.TV if second else ch.stage.BOX
	# The first noise is real: a receiver drops, or the capstan stops.
	last=origin
	destination=origin
	enemy.position=origin+(Vector3(1.88,0,14.6) if second else Vector3(15.1,0,1.82))
	enemy.rotation.y=atan2(last.x-enemy.position.x,last.z-enemy.position.z)
	enemy.show()
	enemy.repath=0.
	seen=false
	grace=2.4 if ch.tied and second else 1.68
	if second and ch.tied:ch.g.audio.play("lift_bell",-7.,.81,true)
	else:ch.g.audio.located("underfloor",enemy.position,-5.,.83,39.)
	passing=1 if ch.route=="flee" else -1
	ch.g.stress=.32

func divert(ch) -> void:
	if cooldown>0.:return
	var pos:Vector3=ch.h.position
	# Repeating the same trick in the same spot no longer buys a full reprieve.
	if bait.is_finite() and bait.distance_to(pos)<6.:habits=mini(2,habits+1)
	else:habits=0
	bait=pos
	cooldown=[6.4,8.1,9.5][ch.g.settings.difficulty]
	bait_left=(5.4 if second and not ch.tied else 4.35)-1.12*habits
	tap=0
	next_tap=.36
	evaluate_in=0.
	ch.a.field.touch(true)
	ch.g.audio.play("click",-9.,.72)
	ch.g.enemy.repath=0.

func decide(ch,distance:float,line:bool) -> void:
	var e=ch.g.enemy
	var p=ch.h
	var delta:Vector3=p.position-e.position
	delta.y=0.
	var in_view:bool=distance<3.8 or e.basis.z.dot(delta.normalized())>.31
	seen=line and in_view and distance<(48. if p.flashlight else 28.)
	var hearing:=3.2
	if p.moving:hearing=41. if p.running else 14.
	if not line:hearing*=.48
	var audible:bool=distance<hearing
	if bait_left>0. and (not seen or distance>3.45) and e.position.distance_to(bait)<57.:
		destination=bait
		mode="echo"
		return
	if seen or audible:
		last=p.position
		unseen=0.
		search=0
		heading=Vector3(p.velocity.x,0,p.velocity.z)
		mode="eyes" if seen else "ears"
		destination=last
		if second and seen and distance>7. and p.running:
			var predicted:=last+heading.limit_length(5.9)*clampf(distance*.074,.44,1.5)
			predicted+=heading.cross(Vector3.UP).normalized()*passing*1.28
			if ch.g.world.clear_between(last+Vector3.UP,predicted+Vector3.UP):
				destination=predicted
				mode="intercept"
		return
	if mode in ["ears","eyes","intercept","echo"]:
		mode="trail"
		destination=last+heading.limit_length(3.5)*.76
	elif e.position.distance_to(destination)<1.42 or unseen>4.+search*2.84:
		# Sweep alternating sides of the last heading, then return to the noise.
		search+=1
		passing=-passing
		var sweep:=Vector3.FORWARD if heading.is_zero_approx() else heading.normalized()
		destination=last if search%3==0 else last+sweep.rotated(Vector3.UP,passing*(.75+.34*(search%3)))*6.4
		mode="search"

func update(ch,dt:float) -> void:
	var g=ch.g
	var e=g.enemy
	var h=ch.h
	var distance:float=ch.r.flat(e.position-h.position)
	grace=maxf(0.,grace-dt)
	cooldown=maxf(0.,cooldown-dt)
	pulse=maxf(0.,pulse-dt)
	bait_left=maxf(0.,bait_left-dt)
	if bait_left>0. and tap<3:
		next_tap-=dt
		if next_tap<=0.:
			g.audio.located("carbon_tap",bait+Vector3.UP,-2.,.92,43.)
			if tap<2:next_tap=clampf(ch.c.intervals[tap]*.001,.13,1.6)
			tap+=1
			pulse=.35
	evaluate_in-=dt
	unseen+=dt
	var line:bool=distance<54. and g.world.clear_between(e.position+Vector3.UP*1.21,h.position+Vector3.UP*1.13)
	dazzled=second and line and distance<20. and ch.r.beam(e.position+Vector3.UP*1.4,.89)
	if evaluate_in<=0.:
		decide(ch,distance,line)
		evaluate_in=.17
		if e.destination.distance_squared_to(destination)>5.6:e.repath=0.
	var speed:float=SPEED[int(second)][g.settings.difficulty]
	if grace>0.:speed=.36
	elif dazzled:speed=.58
	elif mode=="search":speed=2.14
	elif mode=="echo":speed=5.83
	elif mode=="intercept":speed*=1.14
	e.repath-=dt
	var direction:Vector3=e.find_way(destination)
	if ch.r.flat(destination-e.position)>.49 and not direction.is_zero_approx():
		e.position+=direction*speed*dt
		e.rotation.y=lerp_angle(e.rotation.y,atan2(direction.x,direction.z),1.-exp(-dt*10.))
		e.gait+=speed*dt*2.47
		if floori(e.gait/PI)!=last_step:
			last_step=floori(e.gait/PI)
			g.audio.located("heel" if second else "wet%d"%(last_step%6),e.position,-5.,.82+.07*(last_step%3),31.)
	e.elapsed+=dt
	e.animate(dt)
	g.stress=lerpf(.21,.96,1.-smoothstep(.94,16.5,distance))
	if ch.tied and second and distance<10. and not warned:
		warned=true
		g.audio.play("bell",-7.,1.21,true)
	elif distance>16.:warned=false
	if line and grace<=0. and distance<(.76 if dazzled else 1.13):
		g.death_reason="Tiếng chân trong máy"
		g.caught()
