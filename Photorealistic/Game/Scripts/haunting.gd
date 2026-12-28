extends RefCounted
# One-off, non-combat encounters on the optional paths. Sounds stay in 3D,
# and only the lights at the current location fade. No inventory/save writes.
# Origin, radius, sound, pitch, apparition (or no figure).
const SCENES = {
	"canteen":[Vector3(-100.4,.05,-13),13.,"caster",.69,null],
	"library":[Vector3(7,.16,-160),21.,"page",.56,Vector3(7,.09,-161.6)],
	"carpark":[Vector3(166,.1,36),17.,"key",.65,Vector3(166,.01,32)],
	"clinic":[Vector3(53,0,-274),15.,"caster",.86,null],
	"court":[Vector3(-140,.1,122),12.,"three",.67,Vector3(-140,.13,115)],
	"workshop":[Vector3(106,.2,-125),12.,"slam",.69,null],
	"field":[Vector3(119,.1,38),24.,"bell",.55,Vector3(119,.1,28)],
	"auditorium":[Vector3(3,.7,-40),17.,"knock",.78,null],
	"east":[Vector3(112,.1,-87),10.,"static",.81,Vector3(109,.1,-89)],
	"west":[Vector3(-166,.1,-6),19.,"breaker",.79,null],
	"dorm":[Vector3(34,.1,-297),16.,"whisper",.83,Vector3(28,0,-298)],
	"corridor":[Vector3(-61,.25,-235),20.,"knock",.52,null],
	"lab":[Vector3(-61,.25,-137),19.,"three",.89,null]
}
var visited := {}
var active := ""
var elapsed := 0.
var step_number := 0
var accent: Array = []
var chair: Node3D
var trolley: Node3D
var chair_start: Vector3
var trolley_start := Vector3(49,.01,-275.)
var footsteps := Vector3.ZERO
var behind := Vector3.ZERO

func install(level,scene: Node3D) -> void:
	chair=scene.get_node_or_null("MovingChair")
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
			level.room_sources.append(["buzz",Vector3(p.x,h,p.z)])
	for j in 3:
		var x := -109.4+j*7.
		level.box(level,Vector3(x,2.76,-33.47),Vector3(4.68,1.28,.1),"board")
		level.paint.sign(level,[["CƠM PHẦN","BÚN BÒ","NƯỚC UỐNG"][j],x,3.01,-33.4,.26,"chalk",0,0,"bold",false])
		level.paint.sign(level,["ĐÃ ĐÓNG CỬA",x,2.55,-33.4,.16,"ivory",0,0,"bold",false])
	level.create_light([-102.4,2.45,-32,"red",3.6,8.,"pulse",false,0,0,0])
	level.box(level,Vector3(-102.4,2.08,-33.37),Vector3(1.55,.04,.13),"lit_red")
	for w in [[34,-301.3],[50,-273],[112,-92],[106,-129]]:
		level.create_light([w[0],2.36,w[1],"amber",2.9,8.5,"blink",false,0,0,0])
	for i in 11:
		var sheet=level.box(level,Vector3(7.2+sin(i*1.66)*.8,.083,-150.-i*.63),Vector3(.21,.006,.297),"oldpaper")
		sheet.rotation.y=i*2.39
	for row in [[-106,-29],[111,-91],[51,-272],[92,-126],[163,36]]:
		level.create_prop(["bag",row[0],.05 if row[0]==-106 else .01,row[1],float(row[0])])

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
