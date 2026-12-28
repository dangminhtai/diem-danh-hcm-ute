extends RefCounted
# One-off, non-combat encounters on the optional paths. Sounds stay in 3D,
# and only the lights at the current location fade. No inventory/save writes.
# Origin, radius, sound, pitch, apparition (or no figure).
const SCENES = {
	"canteen":[Vector3(-94.7,.24,-31),14.,"caster",.69,null],
	"library":[Vector3(0,.16,-164),22.,"page",.56,Vector3(0,.015,-162.5)],
	"carpark":[Vector3(155,.1,45),21.,"key",.65,Vector3(157,0,45)],
	"clinic":[Vector3(52,0,-246),15.,"caster",.86,null],
	"court":[Vector3(-133,.1,85),12.,"three",.67,Vector3(-133,.11,76.5)],
	"workshop":[Vector3(102,.2,-126),16.,"slam",.69,null],
	"field":[Vector3(106,.1,37),24.,"bell",.55,Vector3(106,.1,26)],
	"auditorium":[Vector3(0,.7,-41),17.,"knock",.78,null],
	"east":[Vector3(101,.1,-47),15.,"static",.81,Vector3(98,.1,-47)],
	"west":[Vector3(-161,.1,-19),19.,"breaker",.79,null],
	"dorm":[Vector3(49,.1,-286),18.,"whisper",.83,Vector3(43,0,-286)],
	"corridor":[Vector3(-41,.25,-234),20.,"knock",.52,null],
	"lab":[Vector3(-41,.25,-133),19.,"three",.89,null]
}
var visited := {}
var active := ""
var elapsed := 0.
var step_number := 0
var accent: Array = []
var chair: Node3D
var trolley: Node3D
var chair_start: Vector3
var trolley_start := Vector3(48,.01,-245.)
var footsteps := Vector3.ZERO
var behind := Vector3.ZERO

func install(level,scene: Node3D) -> void:
	chair=scene.get_node_or_null("GheNhua_blue_037")
	if chair:chair_start=chair.position
	trolley=Node3D.new()
	level.add_child(trolley)
	level.set_dressing(trolley,"wheelchair")
	trolley.rotation.y=PI*.5
	trolley.position=trolley_start
	for key in SCENES:
		var p: Vector3=SCENES[key][0]
		var tint := "red" if key in ["clinic","carpark","workshop","dorm"] else "sick"
		var h := 2.76 if key=="carpark" else 3.65
		var lamp := Vector3(p.x,h,p.z)
		if key=="field":continue
		level.create_light([lamp.x,h,lamp.z,tint,3.9,8.4,"steady",false,0,0,0])
		if key in ["carpark","canteen","workshop","clinic","library","east"]:
			# Suspended fixtures or lamps on the facade, attached at the roof.
			var z: float={"carpark":45.,"canteen":-31.,"workshop":-126.9,"clinic":-248.2,"library":-164.,"east":-49.95}[key]
			var top: float={"carpark":4.1,"canteen":6.1,"workshop":4.6,"clinic":4.,"library":3.95,"east":7.37}[key]
			h=minf(h,top-.5)
			for side in [-1,1]:
				level.box(level,Vector3(p.x+side*.61,(h+top)*.5,z),Vector3(.021,top-h,.021),"iron")
			level.box(level,Vector3(p.x,h,z),Vector3(1.66,.11,.21),"metal")
			level.box(level,Vector3(p.x,h-.071,z),Vector3(1.5,.047,.117),"lit_red" if tint=="red" else "lampcold")
			level.room_sources.append(["buzz",Vector3(p.x,h,z)])
	# An overturned row at the closed counter, put aside from the walking lanes.
	for name in ["GheNhua_blue_040","GheNhua_blue_048","GheNhua_blue_056"]:
		var stool: Node3D=scene.get_node_or_null(name)
		if stool:
			stool.rotation.z=1.47
			stool.position+=Vector3(.43,.17,-.94)
	for j in 3:
		var x := -103.+j*7.
		level.box(level,Vector3(x,2.86,-45.71),Vector3(4.68,1.28,.1),"board")
		level.paint.sign(level,[["CƠM PHẦN","BÚN BÒ","NƯỚC UỐNG"][j],x,3.1,-45.64,.26,"chalk",0,0,"bold",false])
		level.paint.sign(level,["ĐÃ ĐÓNG CỬA",x,2.65,-45.64,.16,"ivory",0,0,"bold",false])
	level.create_light([-96,2.45,-44,"red",3.6,8.,"pulse",false,0,0,0])
	level.box(level,Vector3(-96,2.08,-45.72),Vector3(1.55,.04,.13),"lit_red")
	# Old sodium lights glow through the fog at the far end of the dorm galleries.
	for w in [[48,-286.9],[174.9,35],[-88.9,71],[100,-126.8]]:
		level.create_light([w[0],2.36,w[1],"amber",2.9,8.5,"blink",false,0,0,0])
	# A trail of damp forms just under the bridge and a row of abandoned bags.
	for i in 11:
		var sheet=level.box(level,Vector3(5.6+sin(i*1.66)*.8,.083,-150.-i*.63),Vector3(.21,.006,.297),"oldpaper")
		sheet.rotation.y=i*2.39
	for row in [[-106,-41],[111,-48],[50,-247],[92,-126],[144,46]]:
		level.create_prop(["bag",row[0],.24 if row[0]==-106 else .01,row[1],float(row[0])])

func reset() -> void:
	visited.clear()
	active=""
	elapsed=0.
	for light in accent:light[0][1]=light[1]
	accent.clear()
	if chair:chair.position=chair_start
	trolley.position=trolley_start

func tick(game,dt: float) -> void:
	var p: Vector3=game.player.position
	if active=="":
		for key in SCENES:
			if visited.has(key):continue
			var event: Array=SCENES[key]
			var source: Vector3=event[0]
			if p.distance_to(source)>event[1]:continue
			if not game.world.clear_between(p+Vector3.UP*1.35,source+Vector3.UP*1.18):continue
			active=key
			visited[key]=true
			elapsed=0.
			step_number=0
			behind=game.player.basis.z
			footsteps=p+behind*6.5
			game.audio.located(event[2],source+Vector3.UP,-7. if not game.settings.reduced else -13.,event[3],31.)
			if event[4]!=null and not game.enemy.visible and p.distance_to(event[4])>4.:
				game.enemy.apparate(event[4],p,2.35)
			for row in game.world.fixtures:
				if row[0].position.distance_squared_to(source)<400.:
					accent.append([row,row[1]])
			break
		return
	elapsed+=dt
	# A single slow dip, followed by a return of the light. No strobing.
	var fade:=smoothstep(.8,2.35,elapsed)*(1.-smoothstep(3.4,5.8,elapsed))
	for light in accent:
		light[0][1]=light[1]*(1.-fade*(.22 if game.settings.reduced else .96))
	match active:
		"canteen":
			if chair:chair.position=chair_start+Vector3(-.92,0,.72)*smoothstep(.32,1.68,elapsed)
		"clinic":
			trolley.position=trolley_start+Vector3.RIGHT*5.4*smoothstep(.2,3.87,elapsed)
		"workshop","auditorium","corridor","lab":
			if step_number<3 and elapsed>1.31+step_number*.71:
				game.audio.located("knock",SCENES[active][0]+Vector3(step_number*2-2,1.7,0),-9.,.77-step_number*.08,25.)
				step_number+=1
		_:
			if step_number<4 and elapsed>2.27+step_number*.57:
				game.audio.located("wet"+str(step_number),footsteps-behind*step_number*1.42,-9.,.78,13.)
				step_number+=1
	if elapsed>=6.:
		accent.clear()
		active=""
