extends RefCounted
# Use close, visible waypoints around walls, plus the marked route along the avenue.
const Story = preload("res://Scripts/story.gd")
const Routes = preload("res://Scripts/routes.gd")
var pathfinder = Routes.new()
var last_key := ""
var last_at := Vector3(999,999,999)
var cached := Vector3.ZERO
var current_target := ""
var story_target := ""
var goal := Vector3.ZERO

# A pin is session-only. It never becomes a story target or a save field.
var pin := -1
var trail := PackedVector2Array()
var trail_end := Vector3.INF

func select_place(index: int) -> void:
	pin=index
	last_key=""
	trail.clear()

func outdoor_goal(level,stage: int) -> Vector3:
	if pin>=0 and stage<2:
		var p: Vector2=level.campus.PLACES[pin][2]
		return Vector3(p.x,1.35,p.y)
	if story_target!="" and level.interact.has(story_target):
		if story_target=="window":return Vector3(1.8,1.4,-158.)
		if story_target=="library":return Vector3(1.8,1.35,-158.8)
		return approach(story_target,level.interact[story_target])
	if stage==1:return Vector3(0,1.4,31)
	if stage==8:return level.interact.exit.p
	return approach("guard",level.interact.guard)

func route_from(at: Vector3,finish: Vector3) -> PackedVector2Array:
	var pos := Vector2(at.x,at.z)
	if finish==trail_end and not trail.is_empty():
		var closest := 0
		for i in mini(48,trail.size()):
			if pos.distance_squared_to(trail[i])<pos.distance_squared_to(trail[closest]):
				closest=i
		if pos.distance_squared_to(trail[closest])<1.:
			if closest>0:trail=trail.slice(closest)
			return trail
	trail=pathfinder.path(at,finish)
	trail_end=finish
	return trail

func outside_direction(level,stage: int,at: Vector3) -> Vector3:
	var finish := outdoor_goal(level,stage)
	if (pin>=0 or story_target!="") and stage<2:
		current_target="pin" if pin>=0 else story_target
		goal=finish
	else:
		# Preserve the illuminated route for the original gate and A1 sequence.
		if stage==0 and at.z>127.73 and absf(at.x+28.)<9.:return Vector3(-30.55,1.46,124.11)
		if stage==0 and at.distance_to(goal)<9. and level.clear_between(at+Vector3.UP*1.3,goal):return goal
		if stage==1 and at.z>93.25 and absf(at.x)>5.1 and absf(at.x+22)<4. and at.z<125.:
			return Vector3(.07,1.33,95.44)
		if stage==1 and absf(at.x)<5.1 and at.z>=20. and at.z<=95.5:return goal
		if stage==8 and at.z>=20. and at.z<93.6 and absf(at.x)<5.1:
			return Vector3(-.38,1.38,97.11)
		if stage==8 and at.z>=122. and absf(at.x+30.64)<2.1:return goal
	var route := route_from(at,finish)
	if route.size()<3:return goal
	# Keep the pointer on this side of walls even on a long cross-campus trip.
	var start := Vector3(at.x,.68,at.z)
	for j in range(mini(60,route.size()-1),0,-1):
		var end := Vector3(route[j].x,.68,route[j].y)
		var dir := (end-start).normalized()
		var margin := Vector3(dir.z,0,-dir.x)*.27
		if level.clear_between(start,end) and level.clear_between(start+margin,end+margin) and level.clear_between(start-margin,end-margin):
			return Vector3(end.x,1.4,end.z)
	return Vector3(route[1].x,1.4,route[1].y)

func install(level) -> void:
	select_place(-1)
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
	var token := str(stage)+"|"+str(tapes.keys())+story_target
	if last_key==token and last_at.distance_squared_to(at)<.32*.32:return cached
	last_at=at
	last_key=token
	var eye:=at+Vector3.UP*1.3
	var dist:=INF
	var here:=room(at)
	current_target=""
	for key in ([story_target] if story_target!="" else Story.targets(stage,tapes)):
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
		cached=outside_direction(level,stage,at)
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
