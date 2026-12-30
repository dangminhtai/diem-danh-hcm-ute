extends RefCounted

const Routes = preload("res://Scripts/routes.gd")
const TOP := 12.75
# Midpoints in the pedestrian paths. The real collision grid supplies detours.
const STOPS = [
	Vector2(13.1,-285.8), Vector2(13.0,-258.8), Vector2(13.36,-247),
	Vector2(13.4,-228), Vector2(13.3,-202.6), Vector2(29.83,-200.46),
	Vector2(29.68,-156.4), Vector2(30.1,-109.2), Vector2(23.88,-105.4),
	Vector2(26.41,-79.3), Vector2(26.72,-30.4), Vector2(65.76,-27.29),
	Vector2(66.4,-1.4), Vector2(59.1,-1.35)
]

var pathfinder = Routes.new()
var goal := Vector3.ZERO
var pin := -1
var trail := PackedVector2Array()
var trail_end := Vector3.INF
var site
var player_step := 0
var street_stop := 0
var stage_goal := Vector3.ZERO
var stair_marks: Array[Vector3] = []
var next_step := 0
var ground = Routes.new()
var fourth = Routes.new()

func select_place(index: int) -> void:
	pin = index
	trail.clear()

func start(level) -> void:
	site = level
	pathfinder.prepare(level)
	build_grid(ground,0.)
	build_grid(fourth,TOP)
	# No exterior A* route can encode a stack of landings above the same cell.
	stair_marks.append(Vector3(55.98,0,-7.21))
	for i in 3:
		var y:=4.25*i
		stair_marks.append(Vector3(55.98,y,-9.01))
		stair_marks.append(Vector3(55.98,y+2.125,-14.91))
		stair_marks.append(Vector3(58.014,y+2.125,-14.91))
		stair_marks.append(Vector3(58.014,y+4.25,-8.37))
		if i<2:stair_marks.append(Vector3(55.98,y+4.25,-8.011))
	stair_marks.append(Vector3(58.014,TOP,-6.64))

func reset(at: Vector3) -> void:
	select_place(-1)
	street_stop = 0
	next_step = 0
	trail_end = Vector3.INF
	var best := INF
	for i in stair_marks.size():
		var d:=stair_marks[i].distance_to(at)
		if best>d:
			best=d
			next_step=i
	if at.z> -20 and at.x>64:street_stop=12
	else:
		while street_stop<10 and at.z>STOPS[street_stop].y+2.2:street_stop+=1

func outdoor_goal(_level,_stage: int) -> Vector3:
	return stage_goal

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

func outdoor(at: Vector3) -> Vector3:
	var p:=Vector2(at.x,at.z)
	while street_stop<STOPS.size()-1:
		if p.distance_to(STOPS[street_stop])<3.04 or (street_stop<10 and p.y>STOPS[street_stop].y+3.0) or (street_stop==11 and p.x>64 and p.y> -26):
			street_stop+=1
		else:break
	var dest: Vector2=STOPS[street_stop]
	stage_goal=Vector3(dest.x,1.12,dest.y)
	goal=stage_goal
	return outside_direction(site,2,at)

func build_grid(nav,base: float) -> void:
	nav.origin=Vector2(17.,-20.)
	nav.step=.16
	nav.extent=Vector2i(289,232)
	nav.grid=AStarGrid2D.new()
	nav.grid.region=Rect2i(Vector2i.ZERO,nav.extent)
	nav.grid.cell_size=Vector2.ONE*nav.step
	nav.grid.offset=nav.origin
	nav.grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.grid.update()
	for box in site.solids:
		if box[1]+box[4]*.5<=base+.067 or box[1]-box[4]*.5>base+1.73:continue
		if box[0]<9 or box[0]>68 or box[2]< -26 or box[2]>21:continue
		nav.block(box,.33,true)
	nav.block([20.52,0,-1.19,.13,2.8,2.1,0],.33,true)
	# The gaps between the two pedestrian bridges are open to the ground.
	if base>0.:
		for gap in [[37.62,27.79],[58.32,7.48]]:nav.block([gap[0],0,-1.2,gap[1],8.,8.,0],.31,true)

func floor_path(p: Vector3,end: Vector3) -> Vector3:
	var nav=fourth if p.y>11. else ground
	var route: PackedVector2Array=nav.path(p,end)
	if route.size()<3:return end
	var start:=p+Vector3.UP*.53
	var best:=route[1]
	for i in range(route.size()-1,0,-1):
		var to:=Vector3(route[i].x,start.y,route[i].y)
		var v:=(to-start).normalized()
		var margin:=Vector3(v.z,0,-v.x)*.29
		if site.clear_between(start,to) and site.clear_between(start+margin,to+margin) and site.clear_between(start-margin,to-margin):
			best=route[i]
			break
	if best.distance_to(Vector2(end.x,end.z))<.321:return end
	return Vector3(best.x,p.y+1.189,best.y)

func staircase(at: Vector3,up: bool) -> Vector3:
	# Project onto the closest *flight*, not the nearest landing. The latter
	# can be one storey above the player in the middle of a switchback.
	var best:=INF
	var target:=0
	for i in range(stair_marks.size()-1):
		var pos:=Geometry3D.get_closest_point_to_segment(at,stair_marks[i],stair_marks[i+1])
		var d:=pos.distance_squared_to(at)
		if d<best:
			target=i+1 if up else i
			best=d
	if at.distance_to(stair_marks[target])<.57:
		target=clampi(target+(1 if up else -1),0,stair_marks.size()-1)
	next_step=target
	return stair_marks[target]+Vector3.UP*1.162

func aim(game) -> Vector3:
	var p: Vector3=game.player.position
	player_step=game.stage
	var key: String=game.target_key()
	if key!="":stage_goal=game.world.interact[key].p
	goal=stage_goal
	match player_step:
		0,1,15:return goal
		2:return outdoor(p)
		3:
			if p.y<.31 and (p.z> -7.19 or p.x<54. or p.x>59.5):return floor_path(p,Vector3(55.98,1.212,-7.67))
			if p.y<TOP-.26 or p.z< -8. and p.x>53.:return staircase(p,true)
			return floor_path(p,Vector3(34.67,TOP+1.22,-9.193))
		4:return floor_path(p,Vector3(25.38,TOP+1.09,-13.19)) if p.z> -11.91 or p.x>26.3 else goal
		5:
			if key in ["papers","register"]:return floor_path(p,Vector3(25.38,TOP+1.09,-13.34)) if p.distance_to(goal)>2.35 else goal
			return floor_path(p,Vector3(31.314,TOP+1.06,-12.282)) if p.distance_to(goal)>2.33 else goal
		6:
			if key=="search":return floor_path(p,Vector3(28.92,TOP+1.04,-14.52)) if p.distance_to(goal)>2.58 else goal
			if key=="diagram" and p.z> -8.05:return floor_path(p,Vector3(29.98,TOP+1.44,-6.73)) if absf(p.x-29.98)>1.9 else goal
			if p.z< -8.05:return floor_path(p,Vector3(25.4,TOP+1.21,-6.68))
			return floor_path(p,goal)
		7:return floor_path(p,Vector3(25.33,TOP+1.41,-12.711)) if p.z> -10.46 or p.x>27. else goal
		8:
			if p.y>TOP-.26 and (p.z> -7.32 or p.x<53.64 or p.x>59.5):return floor_path(p,Vector3(58.014,TOP+1.12,-7.724))
			if p.y>2.66 or p.z> -13. and p.y>2.2:return staircase(p,false)
			if p.y<.31 and (p.z> -7.19 or p.x<54. or p.x>59.5):
				return floor_path(p,Vector3(55.98,1.212,-7.67))
			if p.y<1.65:return staircase(p,true)
			return goal
		9:
			if p.y>.36:return staircase(p,false)
			if p.z< -7.77:return Vector3(55.98,1.21,-6.661)
			return floor_path(p,Vector3(23.31,1.092,-3.289)) if p.x>25.2 else goal
		10:return floor_path(p,goal)
		11:return floor_path(p,Vector3(21.162,1.154,-2.028)) if p.x>22.67 else goal
		12:
			if key=="repeat":return goal
			return floor_path(p,Vector3(21.746,TOP+1.13,-6.603)) if p.z> -6.18 else goal
		13:return Vector3(39.98,TOP+1.27,-6.548) if p.x<37.5 else goal
		14:
			if p.z> -7.895:return Vector3(50.34,TOP+1.234,-8.11)
	return floor_path(p,goal)
