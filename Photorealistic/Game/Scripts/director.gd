extends RefCounted
# All timers use game time. A fresh instance is made when loading a checkpoint.
# The session only persists the cues the player has already experienced.
const TOP := 12.75
const COURT := Vector3(10.86,.05,-246.42)
var court_time := -1.
var watching := 0.
var inspect_time := 0.
var phone_wait := -1.
var phone_queue := []
var since_event:=20.
var sight_time:=0.
var guard_wait := -1.
var ring_from := Vector3.ZERO
var second_ring := -1.
var echoing := false
var pauses:=0
var tracking:=false
var pass_step:=-1
var pass_origin:=Vector3.ZERO
var idle := 0.
var echo_delay := -1.
var echo_tail := 0
var stride := .42
var behind := Vector3.ZERO
var quiet := 0.
var class_wait := -1.
var scrape_wait := -1.
var scrape_time := -1.
var plea_wait := -1.
var shadow_time := -1.
var panel_step := 0
var panel_time := 0.
var clock_time := -1
var stair_delay := -1.
var landing_step := -1.
var lecture: AudioStreamPlayer3D
var outside: AudioStreamPlayer3D
var lift_time := 0.
var variant := 0
var after_turn := 0.
var wet_steps := 0
var fast_steps := 0

func close_listening(g) -> bool:
	return (g.reply_wait>0. or g.reply_cooldown>0. or court_time>=0. or shadow_time>=0.
		or landing_step>0. or scrape_wait>0. or scrape_time>=0.)

func mute_world(g,dt: float) -> void:
	quiet=maxf(0.,quiet-dt)
	var target:=1. if quiet>0. else 0.
	if g.resting>0.:target=smoothstep(.15,2.1,g.REST_DURATION-g.resting)
	g.audio.hush=move_toward(g.audio.hush,target,dt*(3.1 if target>0. else .86))

func courtyard(g) -> void:
	var p: Vector3=g.player.position
	if since_event<6. or p.z< -259. or p.z> -248.4 or absf(p.x-13.2)>7. or g.memory.seen.has("courtyard"):return
	var camera: Camera3D=g.player.camera
	var head := COURT+Vector3.UP*1.51
	if g.enemy.visible or not camera.is_position_in_frustum(head) or not g.world.clear_between(camera.global_position,head):return
	g.story_once("courtyard")
	court_time=0.
	g.early_ghost_dir=Vector3.ZERO
	g.enemy.apparate(COURT,COURT+Vector3.BACK,9.)
	g.audio.located("drip",COURT+Vector3.UP*1.16,-4.,.76,21.)

func watch(g,dt: float) -> void:
	if court_time<0.:return
	court_time+=dt
	var camera: Camera3D=g.player.camera
	var facing: Vector3=-camera.global_basis.z
	var ray:=COURT+Vector3.UP*1.52-camera.global_position
	var focus:=facing.dot(ray.normalized())
	if focus>.905:watching+=dt
	var lit: bool=g.player.flashlight and focus>.966 and ray.length()<6.8
	var turn:=smoothstep(.18,1.41,watching)
	g.enemy.head.rotation.y=turn*1.61
	g.enemy.head.rotation.z+=turn*.38
	g.enemy.rotation.y=smoothstep(1.39,2.97,watching)*1.42
	if (lit and watching>.44) or ray.length()<2.8 or (court_time>.88 and focus<.24) or court_time>7.2:
		g.enemy.hide()
		court_time=-1.
		g.world.wet_prints.show()
		g.audio.located("wet3",COURT,-7.,.84,19.)
		quiet=.43

func footfall(g,strength: float) -> void:
	if g.mode!="play":return
	if strength>.85:fast_steps=mini(12,fast_steps+1)
	else:fast_steps=maxi(0,fast_steps-1)
	if g.stage==2 and echoing and strength>.35 and after_turn<=0.:
		# Match the stops twice, then let the invisible runner overtake Tài.
		# Keep the source on the path, even when the camera turns or looks up.
		tracking=true
		wet_steps+=1
		if pass_step<0 and (wet_steps<=12 or pauses>0):
			stride=.305 if strength>.85 else .508
			echo_delay=.136 if fast_steps>2 else .202
			echo_tail=2
			behind=-Vector3(g.player.velocity.x,0.,g.player.velocity.z).normalized()
	if g.stage==8 and g.player.position.x>53. and g.player.position.z< -8. and g.player.position.y>2.84 and strength>.32:
		stair_delay=.173 if strength>.85 else .274

func phone_dialogue(g,reading_phone: bool) -> void:
	# A quick close lets Tài finish speaking as he puts the handset down.
	if g.narration_time>0. or (reading_phone and g.interface.anim<.38):return
	if not phone_queue.is_empty():
		g.say(phone_queue.pop_front())
	elif reading_phone and not g.phone_seen and g.interface.anim>4.9 and g.once("apology"):
		g.say("sorry")

func road(g,dt: float,p: Vector3) -> void:
	var camera: Camera3D=g.player.camera
	if is_instance_valid(outside):
		outside.stop()
		outside.queue_free()
		outside=null
	if phone_wait>0.:
		phone_wait-=dt
		if phone_wait<=0.:
			ring_from=Vector3(p.x-5.8,1.58,p.z+1.86)
			g.audio.located("vibration",ring_from,-1.5,1.,23.)
			second_ring=5.65
	if second_ring>0.:
		second_ring-=dt
		if idle>.68 and second_ring<3.65 and g.once("second_vibration"):
			g.audio.located("vibration",ring_from+Vector3(1.6,0,4.33),-2.,1.,26.)
			second_ring=-1.
	if not echoing:return
	if p.z> -62. or p.z< -158.:
		echoing=false
		return
	if tracking and not g.player.moving and pass_step<0:
		tracking=false
		pauses+=1
		echo_delay=-1.
		if pauses>=3:
			pass_step=0
			pass_origin=p
			echo_delay=.02
	if pass_step>=0:
		echo_delay-=dt
		if echo_delay<=0.:
			var at:=pass_origin+behind*(2.3-1.15*pass_step)+behind.cross(Vector3.UP)*.79
			g.audio.located("wet"+str(pass_step%6),at,-6.,1.07,13.)
			pass_step+=1
			echo_delay=.24
			if pass_step==6:echoing=false
		return
	if echo_delay>0.:
		echo_delay-=dt
		if echo_delay<=0.:
			var first:=echo_tail==2
			var source:=p+behind*(2.86 if first else 2.26)
			g.audio.located("wet2" if first else "step4",source,-9. if first else -5.,.83,14.)
			if tracking and (wet_steps<=12 or pauses>0):return
			if echo_tail>0:
				echo_tail-=1
				echo_delay=stride
			else:after_turn=2.8
	if after_turn>0.:
		after_turn-=dt
		if behind.dot(-camera.global_basis.z)>.55:
			after_turn=0.
			g.audio.located("heel",p-behind*2.38,-3.,.9,14.)
			if g.narration_time<=0.:g.say("who")
			quiet=.65
		elif after_turn<=0.:quiet=.42
		if after_turn<=0.:echoing=false

func enter_class(g) -> void:
	if is_instance_valid(lecture):
		lecture.stop()
		lecture.queue_free()
		lecture=null
	if g.spoken_id=="teacher":g.dialogue.cancel(g)
	quiet=1.58

func classroom(g,dt: float,p: Vector3) -> void:
	var eye: Vector3=g.player.camera.global_position
	if class_wait>0.:
		class_wait-=dt
		if class_wait<=0. and g.stage==4:g.say("class")
	if scrape_wait>0. and g.narration_time<=0.:
		scrape_wait-=dt
		if scrape_wait<=0. and g.in_class() and g.story_once("scrape"):
			scrape_time=0.
			g.audio.located("caster",g.world.seat.position,-2.5,.83,22.)
	if scrape_time>=0.:
		scrape_time+=dt
		g.world.move_seat(smoothstep(.0,.77,scrape_time))
		if scrape_time>=.8:scrape_time=-1.
	if g.stage==6 and g.in_class() and g.narration_time<=0. and g.dialogue.queue.is_empty():
		if plea_wait>0.:
			plea_wait-=dt
			if plea_wait<=0.:
				g.audio.located("pen_drop",g.world.interact.search.p,-8.,1.,16.)
				if g.story_once("answer"):g.say("answer")
		elif g.memory.seen.has("search") and not g.memory.seen.has("crossing"):
			# Only consume the apparition on a clear view of the aisle above the coat.
			var cam:Camera3D=g.player.camera
			var at:Vector3=g.world.interact.search.p
			var point:=at+Vector3.UP*.43
			if eye.distance_to(point)<5. and cam.is_position_in_frustum(point) and (-cam.global_basis.z).dot(eye.direction_to(point))>.74 and g.world.clear_between(eye,point):
				g.story_once("crossing")
				g.glimpse_figure(Vector3(at.x,TOP+.05,at.z),p,Vector3(2.93,0,0),.94)
				g.audio.located("whisper",point,-8.,.761,12.)
				g.marker_timer=0.
				g.objective_time=6.
				g.save_memory()
				quiet=.74
				since_event=0.
	if g.stage==6 and g.in_class() and p.x>27. and g.narration_time<=0. and g.memory.seen.has("crossing") and not g.enemy.visible:
		var chair: Vector3=g.world.chair.position
		if not g.player.camera.is_position_in_frustum(chair+Vector3.UP*.75) and g.story_once("empty_seat"):
			g.world.chair.rotate_y(-1.31)
			g.audio.located("caster",chair,-7.,.56,20.)
	if g.stage==7:
		# They only materialize in the doorway. Never spawn on top of the player.
		if p.x>23.27 and p.z> -8.21 and p.x<36.54 and not g.memory.seen.has("class_return"):
			var focus:=Vector3(27.51 if p.x<30. else 34.12,TOP+1.25,-10.59)
			if g.player.camera.is_position_in_frustum(focus) and g.world.clear_between(eye,focus):
				g.story_once("class_return")
				shadow_time=0.
				g.world.examinees.show()
				react_to_sight(g)
				quiet=1.18
				g.audio.located("page",focus,-10.,.71,18.)
	if shadow_time>=0.:
		shadow_time+=dt
		if g.stage!=7 or g.in_class() or shadow_time>1.51:
			shadow_time=-1.
			g.world.examinees.hide()
			g.world.blackout=.19
			g.audio.located("breaker",Vector3(26.36,TOP+3.2,-13.63),-10.,.72,16.)
	if g.stage>=7 and eye.distance_to(g.world.wall_clock.position)<7.6 and clock_time!=floori(g.world.time):
		clock_time=floori(g.world.time)
		g.audio.located("clock_tick",g.world.wall_clock.position,-11.,1.,9.)

func reading(g,dt: float) -> void:
	if g.mode=="note" and g.note_key=="register" and g.note_return=="play" and g.in_class():
		if g.interface.anim>1.15 and g.story_once("desk_slide"):
			g.audio.located("caster",g.world.chair.position,-14.,.72)
		if g.memory.seen.has("desk_slide") and not g.memory.seen.has("empty_seat"):
			g.world.chair.position.x=maxf(g.world.chair.position.x,g.world.chair_base.origin.x+.19*smoothstep(1.15,2.4,g.interface.anim))
		if g.interface.anim>3.1 and g.story_once("next_page"):
			g.audio.located("page",g.player.camera.global_position+g.player.camera.global_basis.x*.51,-7.,.83)
	if g.mode=="note" and g.note_key=="plea":
		g.audio.hush=move_toward(g.audio.hush,.75,dt*2.)
	if g.mode!="switch" and not (g.note_key=="diagram" and g.note_return=="play"):return
	if g.memory.seen.has("approach") or g.narration_time>0.:return
	panel_time+=dt
	if panel_time>1.14+.74*panel_step:
		var d:=5.89-panel_step*1.179
		var ear: Vector3=g.player.camera.global_position
		var behind_ear: Vector3=ear+g.player.camera.global_basis.z*.86
		var place:=Vector3(ear.x+d,TOP+.09,-6.39) if panel_step<4 else behind_ear
		g.audio.located("heel",place,-12.+panel_step*1.8,.933,16.)
		panel_step+=1
		if panel_step>=5:
			g.story_once("approach")
			g.save_memory()


func inspect_clock(g,dt: float) -> void:
	# Insert cut to the actual hands. Both the lamp and the seconds gear keep ticking.
	inspect_time=maxf(0.,inspect_time-dt)
	if inspect_time<=0.:
		g.player.camera.current=true
		g.objective_time=5.8
		return
	var centre: Vector3=g.world.wall_clock.global_position
	var focus: Camera3D=g.menu_eye
	focus.current=true
	# Begin on the impact and settle on the hands as Tài reads the time.
	var settle:=1. if g.settings.reduced else smoothstep(0.,1.72,2.65-inspect_time)
	focus.global_position=centre+Vector3(1.46,-.062,lerpf(.19,.07,settle))
	focus.look_at(centre+Vector3(0.,-.064,lerpf(.082,0.,settle)))
	focus.fov=lerpf(56.,49.,settle)

func inspect_heel(g,dt: float) -> void:
	# The player can miss this object completely. It is never the route marker.
	inspect_time=maxf(0.,inspect_time-dt)
	g.world.heel_fill.visible=inspect_time>0.
	if inspect_time<=0.:
		g.player.camera.current=true
		landing_step=maxf(.34,g.narration_time+.22)
		return
	var centre: Vector3=g.world.interact.heel.p
	var focus: Camera3D=g.menu_eye
	focus.current=true
	focus.global_position=centre+Vector3(.17,.252,.059)
	focus.look_at(centre)
	focus.fov=43. if g.settings.reduced else lerpf(48.,41.,smoothstep(0.,1.83,2.72-inspect_time))

func react_to_sight(g) -> void:
	if g.memory.seen.has("first_fright"):return
	g.say("gasp")
	since_event=0.

func walk(g,dt: float) -> void:
	since_event+=dt
	if not g.memory.seen.has("first_fright") and g.enemy.visible and g.stage in [2,3,6]:
		var cam:Camera3D=g.player.camera
		var point:Vector3=g.enemy.global_position+Vector3.UP*1.45
		var looking:=(-cam.global_basis.z).dot(cam.global_position.direction_to(point))>.78
		var clear:bool=looking and cam.is_position_in_frustum(point) and g.world.clear_between(cam.global_position,point)
		sight_time=sight_time+dt if clear else 0.
		if sight_time>.075:react_to_sight(g)
	else:sight_time=0.
	if g.stage<=2 and not phone_queue.is_empty():phone_dialogue(g,false)
	if inspect_time>0.:
		if g.stage==9:inspect_heel(g,dt)
		else:inspect_clock(g,dt)
	if landing_step>0.:
		landing_step-=dt
		if landing_step<=0. and g.stage==9:
			quiet=.76
			g.audio.located("heel",Vector3(58.01,4.27,-9.12),-2.,.91,14.)
	var p: Vector3=g.player.position
	var v: Vector3=g.player.velocity
	idle=idle+dt if Vector2(v.x,v.z).length()<.19 else 0.
	mute_world(g,dt)
	match g.stage:
		0,1:
			if g.alarm_on and g.once("vibrate"):
				g.audio.located("vibration",Vector3(18.57,.993,-307.24),-7.,1.,8.)
			elif g.phone_seen and g.story_once("outside_room"):
				outside=g.audio.located("murmur",Vector3(21.22,1.51,-302.6),-11.,.93,9.)
		2:road(g,dt,p)
		3:
			if p.y>6. and p.z< -8. and g.story_once("lecture"):
				lecture=g.audio.located("murmur",Vector3(56.36,TOP+1.12,-10.36),-5.,1.07,24.)
			if p.y>TOP-.31 and p.x<49.2 and p.x>41. and g.story_once("pen_heard"):
				g.audio.located("pen_drop",Vector3(40.3,TOP+.11,-7.21),-2.5,.89,19.)
			if p.y>TOP-.3 and p.x<41. and p.x>32.8 and p.z> -8.2 and g.story_once("teacher"):
				g.say("teacher",Vector3(34.48,TOP+1.72,-9.44))
		4,5,6,7,8:
			classroom(g,dt,p)
			if stair_delay>0.:
				stair_delay-=dt
				if stair_delay<=0.:
					g.audio.located("heel",p+g.player.camera.global_basis.z*2.61+Vector3.UP*.41,-6.5,1.,12.)
			if g.stage==8 and p.y<6.2 and p.y>3.75 and p.z< -8. and g.story_once("impact"):
				g.audio.located("underfloor",Vector3(56.88,2.21,-15.),-4.,.87,18.)
				quiet=.84
		10:
			if g.spoken_id=="guard" and g.narration_time<=0.:
				guard_wait+=dt
				if guard_wait>=0. and g.story_once("guard_answer"):
					g.audio.located("vibration",Vector3(22.9,1.38,-4.31),-5.,.86,12.)
		13,14:
			g.world.dark_edge=maxf(g.world.dark_edge,g.enemy.position.x+1.45)
		15:
			g.world.dark_edge=-1.

func bench(g,elapsed: float) -> void:
	if elapsed>5.36 and g.narration_time<=0. and g.once("whispered_reply"):
		g.say("reply",Vector3(23.94,TOP+1.146,-6.018))
	if elapsed>6.38 and g.once("bench_first"):
		g.enemy.apparate(Vector3(18.13,TOP+.014,-6.635),g.player.position,3.5)
		g.world.dark_edge=19.
		g.audio.located("breaker",Vector3(18.7,TOP+2.3,-6.33),-9.,.73,13.)
	if elapsed>6.68 and g.once("bench_second"):
		g.world.blackout=.26
		g.world.dark_edge=21.85
		g.audio.located("step4",Vector3(20.7,TOP+.12,-6.64),-4.,.58,13.)
	if elapsed>6.86 and g.once("bench_closer"):
		g.enemy.position=Vector3(20.183,TOP+.016,-6.43)
		g.enemy.rotation.y=PI*.5
	if elapsed>7.49 and g.once("bench_last"):
		g.world.dark_edge=24.4
		g.world.blackout=.27
		g.audio.located("step2",Vector3(21.64,TOP+.1,-6.24),-1.5,.5,12.)
	if elapsed>7.65 and g.once("bench_face"):
		g.enemy.position=Vector3(21.648,TOP+.017,-6.34)

func lift(g,dt: float,opening: float) -> float:
	var t: float=g.lift_time
	if lift_time==0.:
		variant=g.lift.anomaly
	if variant==0 and lift_time<1.69 and t>=1.69:
		g.say("hold_door",Vector3(21.97,1.57,-1.2))
	elif variant==2 and lift_time<3.85 and t>=3.85 and g.story_once("inside"):
		g.say("inside",Vector3(18.65,g.menu_eye.position.y,-1.08))
	if variant==2 and lift_time<3.19 and t>=3.19:
		g.audio.play("overload",-14.,1.,true)
	elif variant==3 and lift_time<2.14 and t>=2.14:
		g.audio.located("murmur",Vector3(18.49,TOP+1.56,-1.26),-5.,.81,9.)
	elif variant==4:
		if lift_time<.27 and t>=.27:
			g.enemy.apparate(Vector3(18.216,TOP+.02,-1.962),Vector3(17.62,TOP,-2.71),2.39)
		if t>=.27 and t<2.73:
			g.enemy.animate(dt)
			g.enemy.head.rotation.y+=smoothstep(.91,1.68,t)*1.3
		if t>=2.73:g.enemy.hide()
	elif variant==5:
		if lift_time<1.865 and t>=1.865:
			g.audio.play("knock",-6.,.6,true)
		if t>1.73 and t<2.92:
			# Local +X along the edge of one of two real sliding panels.
			opening=maxf(opening,.079*(1.-smoothstep(2.49,2.77,t)))
			var fingers: Node3D=g.world.fingers
			fingers.visible=t<2.69
			fingers.position=Vector3(20.321+.13*smoothstep(2.28,2.69,t),TOP+1.43,-1.19+opening*.85)
			fingers.rotation.y=-PI/2
	lift_time=t
	return opening

func exit_lift(g) -> void:
	lift_time=0.
	g.world.fingers.hide()
	g.enemy.hide()
	g.enemy.glimpse=0.
