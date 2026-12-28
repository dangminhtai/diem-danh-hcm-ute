extends RefCounted
# Locations and the map use the A1 tangent plane. All distances are in metres.
# Geometry, masks, and collision data are compiled together by Tools/field_site.py.
var OUTLINE := PackedVector2Array()
var roads := []
const PLACES = [
	["Cổng A · Võ Văn Ngân","Cổng A",Vector2(-30.6,120),Vector2(20,141)],
	["Sảnh chính · A1","A1",Vector2(0,31),Vector2(0,0)],
	["Hội trường lớn","Hội trường",Vector2(3,-39),Vector2(-6,-59)],
	["Sân trong · Khu A","Sân A",Vector2(4,-132),Vector2(4,-134)],
	["Thư viện","Thư viện",Vector2(1.8,-158.8),Vector2(4,-181)],
	["Khu B · Trạm y tế","Y tế",Vector2(54,-274),Vector2(43,-272)],
	["Khu C · Giảng đường","C",Vector2(-61,-235),Vector2(-48,-239)],
	["Khu D · Thực hành điện","D",Vector2(-61,-137),Vector2(-48,-137)],
	["Khu E · Cơ khí chế tạo máy","E1",Vector2(-166,-6),Vector2(-163,-22)],
	["Sân tròn · Khu E","Sân tròn",Vector2(-140,122.5),Vector2(-140,122)],
	["Căn tin · Khu E","Căn tin",Vector2(-102,-9),Vector2(-103,-22)],
	["Cổng E · Võ Văn Ngân","Cổng E",Vector2(-198,151),Vector2(-210,152)],
	["Khu F · Tòa nhà F1","F1",Vector2(112,-87),Vector2(112,-107)],
	["Xưởng cơ động","Xưởng",Vector2(106,-125),Vector2(107,-141)],
	["Cổng F · Lê Văn Chí","Cổng F",Vector2(225,-27),Vector2(236,-26)],
	["Sân bóng đá","Sân bóng",Vector2(119,38),Vector2(117,39)],
	["Nhà xe sinh viên","Nhà xe",Vector2(166,37),Vector2(186,35)],
	["Cổng B · Lê Văn Chí","Cổng B",Vector2(84,-313),Vector2(104,-319)],
	["Cổng Kỹ Xưởng · Lê Văn Chí","Kỹ Xưởng",Vector2(110,-271),Vector2(135,-275)],
	["Ký túc xá D","KTX D",Vector2(34,-297),Vector2(30,-311)],
]
var haunting = preload("res://Scripts/haunting.gd").new()
var shapes: Array = []
var solids: Array = []

func nearest(p: Vector2) -> int:
	var best := INF
	var index := 0
	for i in PLACES.size():
		var d := p.distance_squared_to(PLACES[i][2])
		if d<best:
			index=i
			best=d
	return index

func block(p: Vector2,w: float,d: float,yaw:=0.,height:=3.) -> void:
	solids.append([p.x,height*.5,p.y,w,height,d,yaw])

func poly(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:out.append(Vector2(p[0],p[1]))
	return out

func build(level) -> void:
	var scene: Node3D = load("res://Models/Grounds.glb").instantiate()
	level.add_child(scene)
	level.paint.coat(scene)
	var model: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://Models/Grounds.json"))
	OUTLINE=poly(model.border)
	for entry in model.shapes:shapes.append([poly(entry[0]),entry[1]])
	level.weather.install_roofs(model.cover)
	for entry in model.roads:roads.append([poly(entry[0]),entry[1]])
	solids=model.solid
	for kind in ["sign","light","prop"]:level.data[kind].append_array(model[kind])
	wayfinding(level)
	haunting.install(level,scene)
	level.solids.append_array(solids)

func wayfinding(level) -> void:
	# Two-sided enamel markers at junctions. Each local +Z face looks down
	# the avenue towards the main gate, so reverse the arrows on the back.
	for entry in [
		[-13,72,"←  E   /   Căn tin","Sân bóng   /   Nhà xe  →"],
		[-66,21,"←  E1   /   Sân tròn","A2   /   A3  →"],
		[66,21,"←  A4   /   A5","Sân bóng   /   Cổng F  →"],
		[-28,-32,"←  Căn tin","Hội trường  →"],
		[66,-34,"←  Hội trường","Việt Đức  →"],
		[4,-80,"←  Khu D","Nhà vòm  →"],
		[30,-166,"←  Thư viện","Khu F  →"],
		[-27,-192,"←  Khu C","Khu B   /   Y tế  →"],
		[67,-266,"←  Y tế","Kỹ Xưởng  →"],
		[-124,20,"←  E1   /   Xưởng","A1   /   Căn tin  →"],
		[-186,20,"←  Khu E","E1   /   Căn tin  →"],
		[-211,129,"←  Khu L","Cổng E  →"],
		[133,-21,"←  F1   /   Việt Đức","Cổng F  →"],
		[79,-303,"←  KTX D","Cổng B  →"]]:
		var x: float = entry[0]
		var z: float = entry[1]
		block(Vector2(x,z),3.65,.2)
		level.box(level,Vector3(x,1,z),Vector3(.11,2,.11),"iron")
		level.box(level,Vector3(x,1.88,z),Vector3(3.65,.93,.15),"file")
		level.box(level,Vector3(x,2.38,z),Vector3(3.69,.05,.22),"lampcold")
		for side in [-1,1]:
			var label: String = entry[2]+"\n"+entry[3]
			if side<0:
				label=entry[2].trim_prefix("←  ")+"  →\n←  "+entry[3].trim_suffix("  →")
			var sign = level.paint.sign(level,[label,x,1.88,z+.08*side,.207,"ivory",0 if side>0 else PI,0,"bold",true])
			sign.visibility_range_end=46.
		level.create_light([x,2.6,z,"teal",1.8,6.,"steady",false,0,0,0])
	for i in PLACES.size():
		if i<2:continue
		var p: Vector2=PLACES[i][2]
		level.create_light([p.x,4.7,p.y,"warm" if i%2 else "moon",4.6,13.,"steady",false,0,0,0])
