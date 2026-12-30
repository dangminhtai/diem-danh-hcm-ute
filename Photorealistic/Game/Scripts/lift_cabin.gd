extends Node3D

# The landings in the campus mesh are separate rooms. Only the travelling
# car is visible between them, so the camera never crosses a concrete slab.
const CAR := 1 << 3
var doors: Array[MeshInstance3D]=[]
var display: Label3D
var warning: Label3D
var ceiling:=OmniLight3D.new()
var look:=Vector2.ZERO
var button_one:Label3D
var normal_mask:=0

func install(level) -> void:
	hide()
	# The doors face +X. Coordinates are relative to the centre of the ride.
	level.box(self,Vector3(.17,.139,0),Vector3(2.35,.058,2.53),"rubber")
	level.box(self,Vector3(.17,2.71,0),Vector3(2.35,.056,2.53),"iron")
	level.box(self,Vector3(-.958,1.42,0),Vector3(.059,2.59,2.53),"lift")
	for side in [-1.,1.]:
		level.box(self,Vector3(.17,1.42,side*1.232),Vector3(2.35,2.59,.061),"lift")
		for i in [-.49,.28,1.05]:
			level.box(self,Vector3(i,1.42,side*1.197),Vector3(.013,2.52,.014),"rubber")
		level.box(self,Vector3(.12,.97,side*1.131),Vector3(1.94,.041,.042),"chrome")
		level.box(self,Vector3(.1,2.665,side*.72),Vector3(1.86,.022,.11),"lampcold")
		level.box(self,Vector3(1.228,1.419,side*1.069),Vector3(.17,2.6,.481),"iron")
		level.box(self,Vector3(1.132,1.42,side*.843),Vector3(.032,2.54,.027),"chrome")
		var leaf:MeshInstance3D=level.box(self,Vector3(1.344,1.21,side*.43),Vector3(.045,2.19,.86),"lift")
		if side>0.:leaf.rotation.x=PI
		level.box(leaf,Vector3(-.024,0,.424),Vector3(.009,2.19,.012),"rubber")
		doors.append(leaf)
	level.box(self,Vector3(-.863,.97,0),Vector3(.045,.042,2.29),"chrome")
	level.box(self,Vector3(1.224,2.482,0),Vector3(.164,.389,1.74),"iron")
	var panel:MeshInstance3D=level.box(self,Vector3(1.13,2.449,0),Vector3(.041,.319,.628),"rubber")
	var glass:=StandardMaterial3D.new()
	glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color=Color("0d1314")
	panel.material_override=glass
	display=level.paint.sign(self,["01",1.098,2.46,0,.17,"ff5632",-PI/2,0,"bold",true])
	warning=level.paint.sign(self,["QUÁ TẢI",1.097,2.35,0,.043,"ff5632",-PI/2,0,"bold",true])
	level.box(self,Vector3(1.126,1.381,1.005),Vector3(.037,.882,.211),"metal")
	for i in 4:
		var y:=1.611-i*.143
		level.box(self,Vector3(1.096,y,1.005),Vector3(.028,.092,.092),"rubber")
		var button=level.paint.sign(self,[str(4-i),1.079,y,1.005,.057,"ffd594",-PI/2,0,"bold",true])
		if i==3:button_one=button
	for child in find_children("*","GeometryInstance3D",true,false):child.layers=CAR
	add_child(ceiling)
	ceiling.position=Vector3(.22,2.354,-.14)
	ceiling.light_color=Color("c1e4dd")
	ceiling.omni_range=3.56
	ceiling.layers=CAR
	ceiling.light_cull_mask=CAR

func board(eye: Camera3D,start: int) -> void:
	button_one.modulate=Color("fff6b4") if start else Color("ffd594")
	normal_mask=eye.cull_mask
	look=Vector2.ZERO
	position=Vector3(19.041,start*4.25,-1.19)
	display.text="01" if start==0 else "04"
	warning.hide()
	show()

func aim(delta: Vector2,sense: float) -> void:
	look-=delta*.00208*sense
	look.x=clampf(look.x,-PI,PI)
	look.y=clampf(look.y,-1.05,1.17)

func ride(eye: Camera3D,t: float,height: float,opening: float,number: int,overload: bool,reduced: bool) -> void:
	position.y=height
	eye.cull_mask=CAR if t>=2.68 and t<5.49 else normal_mask|CAR
	doors[0].position.z=-.43-.85*opening
	doors[1].position.z=.43+.85*opening
	display.text="%02d"%number
	warning.visible=overload
	ceiling.light_energy=1.35 if overload and not reduced else 2.3

func leave(eye: Camera3D) -> void:
	eye.cull_mask=normal_mask
	hide()
