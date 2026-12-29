extends Node

var streams := {}
var rain: AudioStreamPlayer
var motor: AudioStreamPlayer
var drone: AudioStreamPlayer
var danger: AudioStreamPlayer
var sources: Node3D
var last_step := 0
var beat_clock := 1.
var storm_clock := -1.
var event_clock := 23.
var spool := 0.
var is_outside := true
var room_level := 1.
var silent := false
var soft := false

func init() -> void:
	prepare_voices()
	for key in ["drip","glass_break","caster","lift_motor","sliding_door","bell","beat","breaker","breath","click","flash","key","knock","loop_buzz","loop_danger","loop_drone","loop_rain","page","scream","slam","static","three","thunder","whisper","wrong"]:
		streams[key] = load("res://Audio/"+key+".ogg")
	for i in range(6):
		for prefix in ["step","wet"]:
			var key = prefix+str(i)
			streams[key] = load("res://Audio/"+key+".ogg")
	var limiter := AudioEffectLimiter.new()
	limiter.ceiling_db = -1.25
	AudioServer.add_bus_effect(0,limiter)
	if AudioServer.get_bus_index("Wing")<0:
		AudioServer.add_bus()
		var bus := AudioServer.bus_count-1
		AudioServer.set_bus_name(bus,"Wing")
		var echo := AudioEffectReverb.new()
		echo.room_size = .684
		echo.damping = .74
		echo.wet = .19
		echo.dry = .921
		AudioServer.add_bus_effect(bus,echo)
	rain = layer("loop_rain",-24.)
	drone = layer("loop_drone",-23.)
	danger = layer("loop_danger",-70.)
	motor=AudioStreamPlayer.new()
	motor.stream=streams["lift_motor"]
	motor.bus="Wing"
	motor.volume_db=-16.
	add_child(motor)

func wind_lift() -> void:
	if not silent:motor.play()

func volume(amount: int, gentle: bool) -> void:
	soft = gentle
	AudioServer.set_bus_mute(0,amount==0 or silent)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.001,amount*.01)))

func layer(key: String, gain: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = streams[key]
	p.volume_db = gain
	add_child(p)
	if not silent:p.play()
	return p

func install(level) -> void:
	is_outside = level.outdoor
	if is_instance_valid(sources):
		sources.queue_free()
	sources = Node3D.new()
	add_child(sources)
	level.weather.thunder.connect(queue_thunder)
	level.water_hit.connect(water)
	for info in level.room_sources:
		if info[0]=="buzz":
			located("loop_buzz",info[1],-25.,.97,6.)
		elif info[0]=="window" and info[1].x>0:
			located("loop_rain",info[1],-22.,randf_range(.84,1.19),9.)
	storm_clock = -1.
	event_clock = 18.2

func play(key: String, gain: float = -8., pitch: float = 1., hall: bool = false) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = streams[key]
	p.volume_db = gain
	p.pitch_scale = pitch
	if hall:
		p.bus = "Wing"
	add_child(p)
	p.finished.connect(p.queue_free)
	if not silent:p.play()
	elif not key.begins_with("loop_"):p.queue_free()

func located(key: String, pos: Vector3, gain: float=-8., pitch: float=1., span: float=18.) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = streams[key]
	p.volume_db = gain
	p.pitch_scale = pitch
	p.max_distance = span
	p.unit_size = 3.7
	p.max_db = gain+3.0
	p.attenuation_filter_cutoff_hz = 9300
	p.attenuation_filter_db = -12.
	p.position = pos
	if not is_outside:
		p.bus = "Wing"
	sources.add_child(p)
	p.finished.connect(p.queue_free)
	if not silent:p.play()
	elif not key.begins_with("loop_"):p.queue_free()
	return p

func step(strength: float) -> void:
	last_step = (last_step+randi_range(1,5))%6
	play(("wet" if is_outside else "step")+str(last_step),lerpf(-23,-6,strength),randf_range(.91,1.07),not is_outside)

func pursuer_step(pos: Vector3) -> void:
	located("step"+str(randi_range(0,5)),pos,-2.,randf_range(.55,.69),16.)

func warning(pos: Vector3) -> void:
	located("scream",pos,-10. if not soft else -15.,.61,26.)

func water(point: Vector3) -> void:
	located("drip",point,-23.2,randf_range(.83,1.27),8.4)

func queue_thunder() -> void:
	storm_clock = randf_range(.91,2.06)

func tick(dt: float,stress: float,hidden: bool,quiet: bool,eye: Vector3,active: bool) -> void:
	if not rain:
		return
	var bg := -13. if is_outside else -22.
	var muffled := (-8. if quiet else (-4.5 if hidden else 0.))
	rain.volume_db = move_toward(rain.volume_db,bg+muffled,dt*12.)
	drone.volume_db = move_toward(drone.volume_db,(-17. if quiet else -14.3) -stress*4.,dt*7.)
	danger.volume_db = move_toward(danger.volume_db,lerpf(-56.,-11.,sqrt(stress))+muffled,dt*37.)
	if speaker.playing or is_instance_valid(student):
		rain.volume_db=minf(rain.volume_db,-24.)
		drone.volume_db=minf(drone.volume_db,-24.)
		danger.volume_db=minf(danger.volume_db,-27.)
	if quiet or not active:
		return
	if storm_clock>0:
		storm_clock -= dt
		if storm_clock<=0:
			play("thunder",-9.3 if is_outside else -19.,randf_range(.8,1.))
	beat_clock -= dt
	if stress>.19 and beat_clock<=0:
		beat_clock = lerpf(1.09,.474,stress)
		play("beat",lerpf(-18.,-6.,stress),.86+.31*stress)
	event_clock -= dt
	if event_clock<0. and stress<.35 and not hidden:
		event_clock = randf_range(17.,37.)
		var delta := Vector3(randf_range(-4,4),.04,randf_range(-6.,6.))
		located(["knock","three","whisper","slam"].pick_random(),eye+delta,randf_range(-18.,-12.),randf_range(.71,1.11),17.)

func stop_all() -> void:
	silent = true
	for node in get_children():
		if node is AudioStreamPlayer:
			node.stop()
		elif node is Node3D:
			for a in node.get_children():
				if a is AudioStreamPlayer3D:a.stop()

var speaker: AudioStreamPlayer
var student: AudioStreamPlayer3D

func prepare_voices() -> void:
	for id in ["library","rest","class","broken","guard","lift","far","near"]:
		streams["vo_"+id]=load("res://Audio/Voice/"+id+".ogg")
	speaker=AudioStreamPlayer.new()
	add_child(speaker)

func speak(id: String) -> void:
	speaker.stop()
	speaker.stream=streams["vo_"+id]
	speaker.volume_db={"class":-7.,"broken":-3.,"library":1.}.get(id,-1.)
	if not silent:speaker.play()

func answer(place: Vector3, close: bool) -> void:
	if is_instance_valid(student):student.queue_free()
	student=located("vo_near" if close else "vo_far",place,-6. if close else -2.,1.,26.)
	student.unit_size=4.7 if close else 6.5
	student.bus="Wing"

func pause_speech(paused: bool) -> void:
	if speaker:speaker.stream_paused=paused
	if is_instance_valid(student):student.stream_paused=paused

func end_speech() -> void:
	if speaker:speaker.stop()
	if is_instance_valid(student):student.queue_free()
	student=null
