extends Node

var streams := {}
var rain: AudioStreamPlayer
var motor: AudioStreamPlayer
var drone: AudioStreamPlayer
var danger: AudioStreamPlayer
var alarm_source: AudioStreamPlayer3D
var sources: Node3D
var last_step := 0
var beat_clock := 1.
var storm_clock := -1.
var spool := 0.
var is_outside := true
var room_level := 1.
var silent := false
var soft := false
var zone:="room"
var hush := 0.
var duck_db := 0.
var voice_id := ""
var door_filter: AudioEffectLowPassFilter
const PROJECTED = ["class","room","guard","run"]
var level_ref: Node3D
var ambience := []
const Case = preload("res://Scripts/case.gd")

func init() -> void:
	prepare_voices()
	for key in ["trunk_scratch","snap_wet","alarm_pulse","lift_bell","carbon_tap","carbon_glass","carbon_rub"]:
		streams[key]=load("res://Audio/"+key+".ogg")
	for key in ["murmur","vibration","heel","clock_tick","overload","pen_drop","underfloor","drip","glass_break","caster","lift_motor","sliding_door","bell","beat","breaker","breath","click","flash","key","knock","loop_buzz","loop_danger","loop_drone","loop_rain","page","scream","slam","static","three","thunder","whisper","wrong"]:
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

func ring_alarm() -> void:
	if is_instance_valid(alarm_source) and alarm_source.playing:return
	alarm_source=located("alarm_pulse",Vector3(18.56,.93,-307.33),-22. if speaking() else -16.,1.,14.)

func stop_alarm() -> void:
	if is_instance_valid(alarm_source):
		alarm_source.stop()
		alarm_source.queue_free()
	alarm_source=null

func volume(amount: int, gentle: bool, voice_level: int) -> void:
	var voice_bus := AudioServer.get_bus_index("Dialogue")
	AudioServer.set_bus_mute(voice_bus,voice_level==0)
	AudioServer.set_bus_volume_db(voice_bus,linear_to_db(maxf(.001,voice_level*.01)))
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
	level_ref = level
	ambience.clear()
	is_outside = level.outdoor
	if is_instance_valid(sources):
		sources.queue_free()
	sources = Node3D.new()
	add_child(sources)
	level.weather.thunder.connect(queue_thunder)
	level.water_hit.connect(water)
	for info in level.room_sources:
		if info[0]=="buzz":
			ambience.append([located("loop_buzz",info[1],-25.,.97,6.),-25.])
		elif info[0]=="window" and info[1].x>0:
			ambience.append([located("loop_rain",info[1],-22.,randf_range(.84,1.19),9.),-22.])
	storm_clock = -1.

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
	if not key.begins_with("loop_") and not key.begins_with("vo_") and level_ref and not silent:
		var camera := get_viewport().get_camera_3d()
		if camera and camera.global_position.distance_to(pos)>1.2 and not level_ref.clear_between(camera.global_position,pos):
			p.volume_db-=5.
			p.max_db-=5.
			p.attenuation_filter_cutoff_hz=1900
			p.attenuation_filter_db=-22.
	if key.begins_with("vo_"):
		p.bus="HallVoice"
	elif not is_outside:
		p.bus = "Wing"
	sources.add_child(p)
	p.finished.connect(p.queue_free)
	if not silent:p.play()
	elif not key.begins_with("loop_"):p.queue_free()
	return p

func step(strength: float) -> void:
	last_step = (last_step+randi_range(1,5))%6
	var pitch:float={"dorm":1.18,"stairs":.83,"class":.94}.get(zone,1.)
	play(("wet" if is_outside else "step")+str(last_step),lerpf(-23,-6,strength)-(5. if zone=="dorm" else 0.),randf_range(.97,1.04)*pitch,not is_outside)

func pursuer_step(pos: Vector3) -> void:
	located("step"+str(randi_range(0,5)),pos,-2.,randf_range(.55,.69),16.)

func warning(pos: Vector3) -> void:
	located("scream",pos,-10. if not soft else -15.,.61,26.)

func water(point: Vector3) -> void:
	located("drip",point,-23.2,randf_range(.83,1.27),8.4)

func queue_thunder() -> void:
	storm_clock = randf_range(.91,2.06)

func set_space(next:String) -> void:
	if zone==next:return
	zone=next
	var fx:=AudioServer.get_bus_effect(AudioServer.get_bus_index("Wing"),0) as AudioEffectReverb
	if fx:
		fx.room_size={"dorm":.21,"yard":.13,"stairs":.93,"class":.53,"car":.18}.get(zone,.74)
		fx.wet={"dorm":.09,"yard":.04,"stairs":.34,"class":.19,"car":.13}.get(zone,.23)
	# Only projected lines get reflections. Tài's inner voice stays at the listener.
	var room:=AudioServer.get_bus_effect(AudioServer.get_bus_index("HallVoice"),0) as AudioEffectReverb
	room.room_size={"dorm":.23,"yard":.34,"stairs":.85,"class":.62,"car":.38}.get(zone,.74)
	room.wet={"dorm":.06,"yard":.035,"stairs":.27,"class":.21,"car":.13}.get(zone,.23)

func lift_door(opening:float) -> void:
	if voice_id!="hold_door" or not is_instance_valid(student):return
	# The call remains on the landing. The last words come through the metal doors.
	door_filter.cutoff_hz=lerpf(1750.,14500.,opening*opening)
	student.volume_db=lerpf(-6.,-2.,opening)

func duck_ambience(dt:float) -> void:
	var target:=0.
	if recall.playing:target=-6.
	elif speaking():
		if voice_id in ["gasp","winded"]:target=-1.5
		elif voice_id in PROJECTED:target=-3.
		elif voice_id in ["plea","inside","reply","window","near"]:target=-7.
		else:target=-5.
	# Let the rain return between sentences, never between two syllables.
	duck_db=move_toward(duck_db,target,dt*(47. if target<duck_db else 9.))

func tick(dt: float,stress: float,hidden: bool,quiet: bool,eye: Vector3,active: bool) -> void:
	if not rain:
		return
	var bg:float={"dorm":-24.,"yard":-13.,"stairs":-25.,"class":-20.,"car":-33.}.get(zone,-22.)
	var muffled := (-8. if quiet else (-4.5 if hidden else 0.))
	duck_ambience(dt)
	var duck:=duck_db
	motor.volume_db=move_toward(motor.volume_db,-16.+duck*1.5,dt*52.)
	rain.volume_db = move_toward(rain.volume_db,bg+muffled+duck-hush*47.,dt*39.)
	drone.volume_db = move_toward(drone.volume_db,-36.+stress*12.+duck-hush*35.,dt*22.)
	danger.volume_db = move_toward(danger.volume_db,lerpf(-63.,-11.,stress)+muffled+duck-hush*32.,dt*37.)
	for layer_data in ambience:
		layer_data[0].volume_db=layer_data[1]+duck-hush*42.
	if quiet or not active:
		return
	if hush>.35:return
	if storm_clock>0:
		storm_clock -= dt
		if storm_clock<=0:
			play("thunder",-9.3 if is_outside else -19.,randf_range(.8,1.))
	beat_clock -= dt
	if stress>.19 and beat_clock<=0:
		beat_clock = lerpf(1.09,.474,stress)
		play("beat",lerpf(-18.,-6.,stress),.86+.31*stress)

func stop_all() -> void:
	silent = true
	for node in get_children():
		if node is AudioStreamPlayer:
			node.stop()
		elif node is Node3D:
			for a in node.get_children():
				if a is AudioStreamPlayer3D:a.stop()

var speaker: AudioStreamPlayer
var recall: AudioStreamPlayer
var student: AudioStreamPlayer3D
var lungs: AudioStreamPlayer

func effort(key:String,gain:float) -> void:
	if silent or speaking() or recall.playing:return
	if lungs.playing and key=="breath":return
	lungs.stream=streams[key]
	lungs.volume_db=gain
	lungs.play()

func prepare_voices() -> void:
	for take in range(1,13):
		var id:="call%02d"%take
		streams["vo_"+id]=load("res://Audio/Voice/"+id+".ogg")
	for id in Case.LINES:
		streams["vo_"+id]=load("res://Audio/Voice/"+id+".ogg")
	for name_ in ["Dialogue","HallVoice","DoorVoice"]:
		if AudioServer.get_bus_index(name_)>=0:continue
		AudioServer.add_bus()
		var idx := AudioServer.bus_count-1
		AudioServer.set_bus_name(idx,name_)
		if name_=="HallVoice":
			AudioServer.set_bus_send(idx,"Dialogue")
			var reverb := AudioEffectReverb.new()
			reverb.room_size=.77
			reverb.damping=.69
			reverb.wet=.29
			reverb.dry=.94
			AudioServer.add_bus_effect(idx,reverb)
		elif name_=="DoorVoice":
			AudioServer.set_bus_send(idx,"HallVoice")
			AudioServer.add_bus_effect(idx,AudioEffectLowPassFilter.new())
	door_filter=AudioServer.get_bus_effect(AudioServer.get_bus_index("DoorVoice"),0)
	speaker=AudioStreamPlayer.new()
	speaker.bus="Dialogue"
	add_child(speaker)
	for key in ["sigh","exertion"]:
		streams[key]=load("res://Audio/"+key+".ogg")
	lungs=AudioStreamPlayer.new()
	lungs.bus="Dialogue"
	add_child(lungs)
	# A journal replay must not replace or unpause the line in the world.
	recall=AudioStreamPlayer.new()
	recall.bus="Dialogue"
	recall.volume_db=-3.
	recall.stream=streams.vo_plea
	add_child(recall)

func speaking() -> bool:
	return not silent and (speaker.playing or (is_instance_valid(student) and student.playing))

func speak(id: String, origin: Variant=null) -> float:
	# Dialogue.dispatch already checked the channel. Never stomp the previous take.
	assert(not speaking())
	voice_id=id
	if lungs.playing:lungs.volume_db=-20.
	var stream: AudioStream = streams["vo_"+id]
	if origin is Vector3:
		var gain: float={"near":-5.,"far":-1.5,"teacher":-1.,"reply":-7.}.get(id,-3.)
		student=located("vo_"+id,origin,gain,1.,30.)
		student.unit_size=7.8 if id in ["teacher","far"] else 3.4
		if id in ["near","reply","inside"]:
			student.bus="Dialogue"
		elif id=="hold_door":
			student.bus="DoorVoice"
			door_filter.cutoff_hz=14500.
	else:
		speaker.bus="HallVoice" if id in PROJECTED else "Dialogue"
		speaker.stream=stream
		speaker.volume_db=-3. if id in ["plea","winded"] else -1.5
		if not silent:speaker.play()
	return stream.get_length()

func pause_speech(paused: bool) -> void:
	if speaker:speaker.stream_paused=paused
	if lungs:lungs.stream_paused=paused
	if is_instance_valid(student):student.stream_paused=paused
	if sources:
		for p in sources.get_children():
			if p is AudioStreamPlayer3D and p!=student and not p.stream.loop:p.stream_paused=paused

func end_speech() -> void:
	voice_id=""
	if lungs:lungs.stop()
	if speaker:
		speaker.stop()
		speaker.stream_paused=false
	if is_instance_valid(student):
		student.stop()
		student.queue_free()
	student=null

func reset_scene() -> void:
	motor.stream_paused=false
	stop_alarm()
	set_space("dorm")
	recall.stop()
	end_speech()
	duck_db=0.
	hush=0.
	storm_clock=-1.
	if sources:
		for p in sources.get_children():
			if p is AudioStreamPlayer3D and not p.stream.loop:
				p.stop()
				p.queue_free()

func freeze_car(value: bool) -> void:
	for node in get_children():
		if node is AudioStreamPlayer and node!=recall:
			node.stream_paused=value
	if sources:
		for node in sources.get_children():
			if node is AudioStreamPlayer3D:node.stream_paused=value
