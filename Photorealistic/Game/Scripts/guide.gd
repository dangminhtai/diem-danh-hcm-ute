extends RefCounted
# Use close, visible waypoints around walls, plus the marked route along the avenue.
const Story = preload("res://Scripts/story.gd")
const Routes = preload("res://Scripts/routes.gd")
var pathfinder = Routes.new()
var last_key := ""
var last_at := Vector3(999,999,999)
var cached := Vector3.ZERO
var current_target := ""
var goal := Vector3.ZERO

func install(level) -> void:
	last_key=""
	last_at=Vector3(999,999,999)
	pathfinder.prepare(level,.326)

func room(at: Vector3) -> int:
	if absf(at.x)<2.238 or absf(at.z)>20.:return 0
	return 101+2*clampi(roundi((15.-at.z)*.1),0,3)+(1 if at.x>0. else 0)

func approach(key: String,info: Dictionary) -> Vector3:
	var dist:=.984
	if key in ["keypad","panel","lift"]:dist=.714
	elif key=="deck":dist=1.065
	elif key=="exit":dist=0.
	return info.p+Vector3(sin(info.yaw),0,cos(info.yaw))*dist

func destination(level,stage: int,tapes: Dictionary,at: Vector3) -> Vector3:
	var token := str(stage)+"|"+str(tapes.keys())
	if last_key==token and last_at.distance_squared_to(at)<.32*.32:return cached
	last_at=at
	last_key=token
	var eye:=at+Vector3.UP*1.3
	var dist:=INF
	var here:=room(at)
	current_target=""
	for key in Story.targets(stage,tapes):
		if not level.interact.has(key):continue
		var info:Dictionary=level.interact[key]
		var p:Vector3=info.p
		var d:=eye.distance_to(p)
		if not level.outdoor and here!=0 and room(p)==here:d-=12.
		if d<dist:
			current_target=key
			goal=p
			dist=d
	if current_target.is_empty():
		cached=at
		return cached
	if level.outdoor:
		# An explicit route keeps the tower or the lit exit visible as the next landmark.
		cached=goal
		if stage==0 and at.z>111.73:cached=Vector3(-30.55,1.46,108.11)
		elif stage==1:
			if at.z>93.25 and absf(at.x)>5.1:cached=Vector3(.07,1.33,95.44)
			elif absf(at.x)>6.7 and at.z<37.:cached=Vector3(.09,1.41,31.72)
		elif stage==8:
			if at.z<93.6:cached=Vector3(-.38,1.38,97.11)
			elif at.x> -25.98:cached=Vector3(-29.71,1.39,104.86)
			elif at.z<110. and absf(at.x+30.64)>2.1:cached=Vector3(-30.64,1.39,108.11)
		return cached
	if pathfinder.has_door!=(stage<6):pathfinder.door(stage>=6)
	if (here==room(goal) or dist<3.24) and level.clear_between(eye,goal):
		cached=goal
		return cached
	var path:PackedVector2Array=pathfinder.path(at,approach(current_target,level.interact[current_target]))
	if path.size()<3:
		cached=goal
		return cached
	# Cut grid corners only if there is clearance for both shoulders at waist level.
	var start:=Vector3(at.x,.612,at.z)
	var point:=Vector3(path[1].x,1.46,path[1].y)
	for j in range(path.size()-1,0,-2):
		var end:=Vector3(path[j].x,.612,path[j].y)
		var dir:=(end-start).normalized()
		var offset:=Vector3(dir.z,0,-dir.x)*.236
		if not level.clear_between(start,end):continue
		if not level.clear_between(start+offset,end+offset):continue
		if not level.clear_between(start-offset,end-offset):continue
		point=Vector3(end.x,1.44,end.z)
		break
	if at.distance_squared_to(point)<3.36 and path.size()>6:
		point=Vector3(path[6].x,1.44,path[6].y)
	cached=goal if point.distance_squared_to(goal)<1.58 and level.clear_between(eye,goal) else point
	return cached
