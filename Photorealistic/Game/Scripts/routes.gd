extends RefCounted
# Walkable cells are derived from the same rotated boxes as collision.
var grid: AStarGrid2D
var origin: Vector2
var step: float
var extent: Vector2i
var barriers: Array
var outside := false
var has_door := true

func prepare(level, clearance: float = .264) -> void:
	outside = level.outdoor
	origin = Vector2(-308,-380) if outside else Vector2(-12,-22)
	step = .5 if outside else .19
	extent = Vector2i(1130,1110) if outside else Vector2i(127,233)
	barriers = level.solids
	# The exterior has no changing doors. Share a single immutable grid, using
	# the larger clearance of the player and the pursuer.
	if outside:
		if level.outside_grid:
			grid = level.outside_grid
			return
		grid = AStarGrid2D.new()
		level.outside_grid = grid
		clearance = .36
	else:
		grid = AStarGrid2D.new()
	grid.region = Rect2i(Vector2i.ZERO,extent)
	grid.cell_size = Vector2(step,step)
	grid.offset = origin
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for desc in barriers:
		if desc[1]+desc[4]*.5 < .053 or desc[1]-desc[4]*.5>1.72:
			continue
		if outside and is_equal_approx(desc[1],.725) and desc[2]==23.:
			continue
		block(desc,clearance,true)
	if not outside:
		door(level.door_open)

func index(pos: Vector3) -> Vector2i:
	var p := Vector2(pos.x,pos.z)
	return Vector2i(((p-origin)/step).round()).clamp(Vector2i.ZERO,extent-Vector2i.ONE)

func block(d: Array, margin: float, solid: bool) -> void:
	var center := Vector2(float(d[0]),float(d[2]))
	var dim := Vector2(float(d[3]),float(d[5]))*.5
	var rot := float(d[6])
	var radius := dim+Vector2(margin,margin)
	var bounds := Vector2(absf(cos(rot))*radius.x+absf(sin(rot))*radius.y,absf(sin(rot))*radius.x+absf(cos(rot))*radius.y)
	var low := Vector2i(((center-bounds-origin)/step).floor()).max(Vector2i.ZERO)
	var high := Vector2i(((center+bounds-origin)/step).ceil()).min(extent-Vector2i.ONE)
	for x in range(low.x,high.x+1):
		for y in range(low.y,high.y+1):
			var p := (Vector2(x,y)*step+origin-center).rotated(rot).abs()
			var near := (p-dim).max(Vector2.ZERO)
			if near.length_squared()<=margin*margin:
				grid.set_point_solid(Vector2i(x,y),solid)

func door(is_open: bool) -> void:
	if outside:
		return
	has_door = not is_open
	block([-2.24,1.23,-12.6,.15,2.47,1.51,0],.249,has_door)
	if is_open:
		for d in barriers:
			if absf(float(d[0])+2.24)<.08 and absf(float(d[2])+12.6)<4.5:
				block(d,.265,true)

func closest(id: Vector2i) -> Vector2i:
	if not grid.is_point_solid(id):
		return id
	for k in range(1,19):
		var nearest := id
		var best := INF
		for i in range(-k,k+1):
			for side in [-1,1]:
				for shift in [Vector2i(i,side*k),Vector2i(side*k,i)]:
					var cell: Vector2i = id+shift
					if grid.is_in_boundsv(cell) and not grid.is_point_solid(cell) and shift.length_squared()<best:
						best = shift.length_squared()
						nearest = cell
		if best<INF:
			return nearest
	return id

func path(a: Vector3,b: Vector3) -> PackedVector2Array:
	var start := closest(index(a))
	var finish := closest(index(b))
	if grid.is_point_solid(start) or grid.is_point_solid(finish):
		return PackedVector2Array()
	return grid.get_point_path(start,finish)
