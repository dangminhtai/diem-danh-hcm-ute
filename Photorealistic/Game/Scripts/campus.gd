extends RefCounted
# Horizontal coordinates in metres, +Z faces Võ Văn Ngân. Matches Source/build.py.
# The street bay outside gate A is the arrival and escape area.
const OUTLINE = [
	Vector2(-307,111),Vector2(-307,58),Vector2(-283,-55),Vector2(-68,-55),
	Vector2(-68,-298),Vector2(5,-341),Vector2(85,-324),Vector2(208,-130),
	Vector2(223,-95),Vector2(223,26),Vector2(193,89),Vector2(151,111),
	Vector2(-20.8,111),Vector2(-20.8,118),Vector2(-19,118),Vector2(-19,128),
	Vector2(-37.15,128),Vector2(-37.15,118),Vector2(-37.12,111)
]
# Landmark name, short map label, walkable destination, label position.
const PLACES = [
	["Cổng A · Võ Văn Ngân","Cổng A",Vector2(-30.6,105),Vector2(8,118)],
	["Sảnh chính · A1","A1",Vector2(0,31),Vector2(0,0)],
	["Hội trường lớn · A6","A6",Vector2(0,-39),Vector2(0,-57)],
	["Sân trong · A11","A11",Vector2(0,-130),Vector2(0,-130)],
	["Thư viện · A12","Thư viện",Vector2(0,-163),Vector2(0,-176)],
	["Khu B · Trạm y tế","Y tế",Vector2(52,-244),Vector2(52,-259)],
	["Khu C · Giảng đường","C",Vector2(-41,-235),Vector2(-51,-235)],
	["Khu D · Thực hành điện","D",Vector2(-41,-130),Vector2(-51,-133)],
	["Khu E · Công nghệ cao","E1",Vector2(-161,-18),Vector2(-161,-32)],
	["Sân tròn · E9","E9",Vector2(-133,85),Vector2(-133,85)],
	["Căn tin A · E14","Căn tin",Vector2(-94,-26),Vector2(-96,-35)],
	["Cổng B · Khu E","Cổng B",Vector2(-210,103),Vector2(-210,114)],
	["Khu F · Việt Đức","F1",Vector2(101,-44),Vector2(101,-61)],
	["Xưởng thực hành · F3","F3",Vector2(102,-123),Vector2(102,-137)],
	["Cổng F","Cổng F",Vector2(216,-13),Vector2(212,-13)],
	["Sân vận động · G1","G1",Vector2(106,37),Vector2(106,37)],
	["Nhà xe · Sân G1","Nhà xe",Vector2(155,45),Vector2(154,61)],
	["Ký túc xá B","KB",Vector2(172,35),Vector2(182,35)],
	["Ký túc xá C","KC",Vector2(-86,71),Vector2(-96,71)],
	["Ký túc xá D","KD",Vector2(49,-282),Vector2(49,-294)],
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

func footprint(p: Vector2,w: float,d: float,yaw:=0.,kind:="building") -> void:
	var points := PackedVector2Array()
	for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		points.append(p+(corner*Vector2(w,d)*.5).rotated(-yaw))
	shapes.append([points,kind])

func building(p: Vector2,w: float,d: float,yaw:=0.) -> void:
	block(p,w,d,yaw,7.)
	footprint(p,w,d,yaw)

func perimeter(level) -> void:
	for i in OUTLINE.size():
		# Leave gate A open. Its street barricades are in Campus.json.
		if i>=12 and i<=17:continue
		var a: Vector2 = OUTLINE[i]
		var b: Vector2 = OUTLINE[(i+1)%OUTLINE.size()]
		block((a+b)*.5,a.distance_to(b)+.16,.45,-(b-a).angle(),2.4)
	for x in [-37.15,-20.8]:
		block(Vector2(x,114.5),.31,7.5)
		for y in [.48,1.18]:
			level.box(level,Vector3(x,y,114.5),Vector3(.14,.18,7.45),"redink")
		for z in [111,114.5,118]:
			level.box(level,Vector3(x,.75,z),Vector3(.15,1.5,.15),"iron")
	block(Vector2(-19.9,118),1.9,.22)
	for y in [.48,1.18]:level.box(level,Vector3(-19.9,y,118),Vector3(1.9,.18,.14),"redink")
	# Secondary gates are closed at night, visible from the campus side.
	for gate in [[-210,111,PI,"CỔNG B"],[223,-13,-PI*.5,"CỔNG F"]]:
		var pivot:=Node3D.new()
		level.add_child(pivot)
		pivot.position=Vector3(gate[0],0,gate[1])
		pivot.rotation.y=gate[2]
		for y in [.22,1.17,2.13]:
			level.box(pivot,Vector3(0,y,0),Vector3(16,.13,.14),"iron")
		for j in range(-30,31):
			level.box(pivot,Vector3(j*.25,1.16,0),Vector3(.055,2.26,.06),"iron")
		level.box(pivot,Vector3(0,1.46,.12),Vector3(4.8,.84,.09),"file")
		level.paint.sign(pivot,[gate[3]+"   /   ĐÃ ĐÓNG",0,1.47,.18,.29,"ivory",0,0,"bold",true])
		level.create_light([gate[0],3.5,gate[1],"red",2.7,7.,"steady",false,0,0,0])

func build(level) -> void:
	var scene: Node3D = load("res://Models/Grounds.glb").instantiate()
	level.add_child(scene)
	level.paint.coat(scene)
	perimeter(level)
	# The original night scene already contains these facades.
	building(Vector2(0,-1),28.1,38)
	for side in [-1,1]:
		for z in [10.73,-11.81]:
			building(Vector2(side*36.46,z),44.5,14.48)
		building(Vector2(side*56.26,-.48),4.45,11.1)
	for item in scene.get_children():
		if item is MeshInstance3D:
			place(level,item)
	wayfinding(level)
	haunting.install(level,scene)
	level.solids.append_array(solids)

func place(level,item: MeshInstance3D) -> void:
	var key: String = item.get_meta("master",item.name)
	var p := Vector2(item.position.x,item.position.z)
	var yaw := item.rotation.y
	var size := item.get_aabb().size
	match key:
		"A6_HoiTruongLon":
			building(p,34.6,23.4)
			block(p+Vector2(0,13.36),29,3.6)
		"MaiVom":
			footprint(p,29,32,0,"roof")
			for i in 7:
				for s in [-1,1]:
					block(p+Vector2(-14.5+i*29./6.,s*16),.3,.3)
		"A7","A8","A9","A10","A13","A11_Tay","A11_Dong","B1_Tay","B1_Dong","B1_CauNgang","B2","B3","B4","B5","C_Dien","D_Dien","E2","E8","E10","E11","E12","E15","KB_KTX","KC_KTX","KD_KTX","KD_Canh_KTX":
			# The school() prefabs have a two-metre covered gallery on +Z.
			var w := roundf(size.x-1.)
			var d := roundf(size.z-2.18)
			building(p+Vector2(0,-.8).rotated(-yaw),w+.25,d-1.25,yaw)
			var n := maxi(2,roundi(w/4.4))
			for i in n+1:
				block(p+Vector2((w-.6)*(float(i)/n-.5),d*.5-.17).rotated(-yaw),.39,.53,yaw)
			# The exterior classroom is scenery. Story rooms remain behind the A1 lift.
			if key=="A11_Tay":
				level.box(level,Vector3(-10.98,1.43,-125.33),Vector3(.12,2.86,1.84),"door")
		"A12_ThuVien":
			building(p,38.35,21.7)
			for s in [-1,1]:block(p+Vector2(s*6.34,11.2),.7,1.7)
		"E1_CongNgheCao":
			building(p,53.35,18.4)
			for s in [-1,1]:
				block(p+Vector2(s*21.5,10),9.5,2.6)
				block(p+Vector2(s*7,9.7),.55,2)
		"E9_SanTron":
			for s in [-1,1]:
				for k in range(-3,4):
					var a := k*.179
					building(p+Vector2(0,s*16.55).rotated(-a),3.96,12.1,a)
		"E13_SieuThi","E14_CanTin":
			footprint(p,28,22,0,"roof")
			block(p+Vector2(0,-11),28,.4)
			for s in [-1,1]:
				block(p+Vector2(s*13.93,0),.33,22)
			for i in range(-3,4):block(p+Vector2(i*13.88/3.,10.87),.4,.4)
			if key=="E13_SieuThi":
				for s in [-1,1]:block(p+Vector2(s*8,10.91),11.94,.24)
				for x in range(-10,11,4):block(p+Vector2(x,-1),1.76,12.2)
			else:
				block(p+Vector2(0,-8),24.4,4.4)
		"E3","E4","E5","E6","E7":
			building(p,size.x-.48,size.z-.61,yaw)
		"F1_VietDuc":
			building(p,46.3,21.7)
			for s in [-1,1]:block(p+Vector2(s*17,12.2),1.4,3.3)
		"F_KhoiCaoTang":
			building(p+Vector2(0,.8),46,17.8)
		"TramBaoVe":building(p,3.8,3.8)
		"SanTennis":
			footprint(p,19,35,0,"park")
			block(p,12,.15,0,1.24)
		"SanBongRo":
			footprint(p,18,32,0,"park")
			for s in [-1,1]:block(p+Vector2(0,s*14.67),.2,.2)
		"G1_SanBong":
			footprint(p,62,90,0,"park")
			for x in [-29,29]:
				for z in [-43,43]:
					block(p+Vector2(x,z),.46,.46)
					level.create_light([p.x+x,15,p.y+z,"moon",6.,29.,"steady",false,51,-78,0])
		"KhungThanh":block(p+Vector2(0,-.92).rotated(-yaw),7.5,1.99,yaw)
		"KhanDai":block(p-Vector2(0,1.16),12,3)
		"ChoiTuHoc":
			block(p,1.8,1.8,0,1.1)
			for i in 8:block(p+Vector2(2.36,0).rotated(i*PI/4),.2,.2)
		"NhaXe_MaiDoi":
			footprint(p,8.25,18,0,"roof")
			for x in [-3.7,3.7]:
				for z in [-8,8]:block(p+Vector2(x,z),.2,.2)
		"DenVuon","DenDuong_Co","ThungRac","CauVua":
			block(p,.47,.47)
			if key=="DenVuon":
				level.create_light([p.x,5.12,p.y,"amber" if p.x<0 else "moon",3.7,11.5,"steady",false,0,0,0])
		"GheDa","BanInox":block(p,1.93,.75,yaw,1.)
		"BienChiDuong","BangGiuXe":block(p,2.8,.22,yaw)
		_:
			if key.ends_with("_Xuong"):building(p,size.x-.48,size.z-.61,yaw)
			elif key.ends_with("_SanVuon") or key=="A11_VuonTrong":footprint(p,size.x,size.z,0,"park")
			elif key.begins_with("XeMay"):block(p,.69,1.94,yaw,1.3)
			elif key.begins_with("CayTanRong"):
				# Use the same leaf cutouts as the original avenue, with distance culling.
				var scale_factor := item.scale.x
				block(p,.8*scale_factor,.8*scale_factor)
				level.create_prop(["tree",p.x,scale_factor,p.y,yaw])
				item.free()

func wayfinding(level) -> void:
	# Two-sided enamel markers at junctions. Each local +Z face looks down
	# the avenue towards the main gate, so reverse the arrows on the back.
	for entry in [
		[-13,72,"←  E   /   Căn tin","G1   /   KTX B  →"],
		[-63,16,"←  E1   /   E9","A2   /   A3  →"],
		[63,16,"←  A4   /   A5","G1   /   Cổng F  →"],
		[-28,-32,"←  Căn tin","Hội trường  →"],
		[66,-34,"←  A6   /   D","Việt Đức  →"],
		[9,-76,"←  A11   /   D","Nhà vòm  →"],
		[28,-166,"←  Thư viện","Khu F  →"],
		[-27,-191,"←  Khu C","B1   /   Y tế  →"],
		[66,-278,"←  KTX D","Khu B  →"],
		[-115,16,"←  E1   /   E3","A1   /   Căn tin  →"],
		[-187,18,"←  E4   /   E6","E1   /   E14  →"],
		[-243,86,"←  E12","Cổng B  →"],
		[133,-26,"←  F1   /   F3","Cổng F  →"]]:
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
