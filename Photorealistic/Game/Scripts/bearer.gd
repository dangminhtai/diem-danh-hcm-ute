extends Node3D
# Positive Z is the front of the imported robe. The feet, robe folds and
# bell swing share a distance clock, including when a turn slows him down.
const RELEASE := .56
var rig:Skeleton3D
var bones:Dictionary={}
var rest:Dictionary={}
var head:=Node3D.new()
var lamp:=Node3D.new()
var bell:=Node3D.new()
var time:=0.
var distance:=0.
var gait:=.0
var speed:=.0
var bend:=0.
var down:=0.
var limp:=false
var tending:=false
var fallen:=false
var marking:=false
var kneeling:=false
var bad_leg:=0.
var reach:=0.
var lean:=0.
var swing:=0.
var swing_rate:=0.
var previous_speed:=0.
var previous_yaw:=0.
var facing:=Vector3.ZERO
var footfalls:=0
var grab:=false
var nod:=0.
var gaze_yaw:=0.
var hem_lag:=0.
var audio

func setup(cast:Node3D,mix) -> void:
	audio=mix
	var bearer:=cast.get_node("Bearer")
	bearer.reparent(self,false)
	rig=bearer.get_node("Skeleton3D")
	for i in rig.get_bone_count():
		var key:=String(rig.get_bone_name(i))
		bones[key]=i
		rest[key]=rig.get_bone_global_rest(i).affine_inverse()
	for item in [[head,"Visage",Vector3(0,1.49,0)],[lamp,"Lantern",Vector3(.392,1.30,.36)],
			[bell,"HandBell",Vector3(-.392,.981,.36)]]:
		var pivot:Node3D=item[0]
		add_child(pivot)
		pivot.position=item[2]
		var mesh:Node3D=cast.get_node(item[1])
		mesh.reparent(pivot,false)
		mesh.position-=pivot.position

func spawn(at:Vector3,look:Vector3) -> void:
	# Called once, only on entry or when reconstructing a checkpoint.
	position=at
	facing=look
	rotation.y=atan2(look.x-at.x,look.z-at.z)
	previous_yaw=rotation.y

func joint(key:String,angles:Vector3) -> void:
	rig.set_bone_pose_rotation(bones[key],Quaternion.from_euler(angles))

func socket(key:String) -> Transform3D:
	return rig.get_bone_global_pose(bones[key])*rest[key]

func move(dt:float,target:Vector3,pace:float,focus:Vector3) -> void:
	var path:=(target-position)*Vector3(1,0,1)
	var gap:=path.length()
	var walking:=gap>.065 and pace>0. and not fallen
	facing=focus
	var dir:Vector3=path.normalized() if walking else (focus-position)*Vector3(1,0,1)
	var turn:=0.
	if dir.length_squared()>.005:
		turn=angle_difference(rotation.y,atan2(dir.x,dir.z))
		rotation.y+=clampf(turn*dt*6.2,-dt*3.93,dt*3.93)
	var goal_speed:=minf(pace,sqrt(6.8*maxf(0.,gap-.034))) if walking else 0.
	goal_speed*=smoothstep(-.04,.8,cos(turn))
	if limp:goal_speed*=.91+.09*cos(gait-.48)
	speed=move_toward(speed,goal_speed,dt*(9. if goal_speed<speed else 5.6))
	if walking and cos(turn)>.0:
		var length_m:=minf(speed*dt,gap)
		position+=path.normalized()*length_m
		distance+=length_m
		stride(length_m)
	else:speed=move_toward(speed,0.,dt*9.)
	position.y=move_toward(position.y,target.y,dt*.18)
	pose(dt)

func stride(metres:float) -> void:
	var step_length:=lerpf(.5,.86,smoothstep(.5,3.6,speed))*(.85 if limp else 1.)
	var last:=floori(gait/PI)
	gait+=PI*metres/step_length
	if floori(gait/PI)>last:
		footfalls+=1
		var wet:=position.z> -37.
		var soft:=limp and footfalls%2==0
		audio.located(("wet" if wet else "step")+str(footfalls%6),position+Vector3.UP*.15,-15. if soft else (-6. if speed>2.6 else -10.),.82 if soft else 1.03,23.)
		if footfalls%2==0:audio.located("carbon_rub",position+Vector3.UP,-23.,1.34,5.)
		if bell.visible and footfalls%3==1 and speed>2.6:audio.located("key",position+Vector3.UP,-17.,1.31,22.)

func pose(dt:float) -> void:
	time+=dt
	var rate:=1.-exp(-dt*8.)
	var pace:=smoothstep(.04,1.25,speed)
	var run:=smoothstep(1.5,3.4,speed)
	var delta_yaw:=angle_difference(previous_yaw,rotation.y)
	previous_yaw=rotation.y
	var turn_rate:=clampf(delta_yaw/maxf(.001,dt),-4.,4.)
	lean=lerpf(lean,-turn_rate*pace*.042,rate)
	bend=lerpf(bend,1. if tending or kneeling else 0.,rate*.68)
	down=lerpf(down,1. if fallen else 0.,rate*(.77 if fallen else .42))
	reach=lerpf(reach,1. if marking or grab else 0.,rate*.75)
	bad_leg=lerpf(bad_leg,1. if limp else 0.,rate)
	var drag:=bad_leg*pace*maxf(0.,sin(gait))
	hem_lag=lerpf(hem_lag,turn_rate*.055,1.-exp(-dt*4.))
	var draw:=sin(gait*2.-.4)
	var lower:=.022*pace+(.013+.023*run)*pace*(1.-draw)+.052*drag+.71*down+.29*bend*(1.-down)
	var xshift:=.035*pace*cos(gait-.3)-.055*drag
	var pelvis:=Vector3(xshift,.84-lower,.032*pace-.13*down)
	rig.set_bone_pose_position(bones.Hips,pelvis)
	var torso:=.032+run*.18+pace*.039+.61*bend-.68*down+.015*sin(time*2.7)+.075*drag
	var twist:=.12*sin(gait)*pace-.14*reach
	joint("Spine",Vector3(torso,twist,lean+.21*down+.08*drag))
	for i in 2:
		var side:=1. if i else -1.
		var suffix:="R" if i else "L"
		var u:=fposmod(gait/TAU+.5*i,1.)
		var stance:=lerpf(RELEASE,.39,run)
		var v:=clampf((u-stance)/(1.-stance),0.,1.)
		# Constant ground speed in support; smooth toe clearance and heel strike
		# in recovery. Solve thigh and shin angles for the planted ankle.
		var reach_m:=(.315+.073*run)*pace
		var z:=(1.-2.*u/stance if u<stance else -1.+2.*smoothstep(0.,1.,v))*reach_m
		var lift:=(.111+.109*run)*pow(sin(v*PI),2.)*pace
		if i==1:
			lift*=1.-.72*bad_leg
			z*=1.-.29*bad_leg
		z=lerpf(z,.57+.116*i,down)
		var dy:=maxf(.01,pelvis.y-.075-lift)
		var d:=clampf(Vector2(z,dy).length(),.09,.764)
		var ankle:=atan2(z,dy)
		var hip:=acos(clampf((d*d+.011475)/(.78*d),-1.,1.))
		var knee:=acos(clampf((d*d-.011475)/(.75*d),-1.,1.))
		var thigh:=-ankle-hip+.054
		var shin:=hip+knee-.11
		joint("Thigh"+suffix,Vector3(thigh,0,side*.105*down))
		joint("Shin"+suffix,Vector3(shin,0.,0.))
		joint("Shoe"+suffix,Vector3(-thigh-shin+.26*sin(v*TAU)*pace-.64*down,0.,0.))
		var cloth:=(-z*.77+.065*pace*sin(gait-.81)*side)*(1.-down)-1.35*down-.28*bend
		joint("Fold"+suffix,Vector3(cloth,-.038*pace*side-hem_lag,side*(.046*pace+.013*sin(time*2.3+side))))
		var arm:=-side*pace*sin(gait+.24)*(.27+.32*run)
		var elbow:=-.18*run+.051*sin(gait-.76)*pace*side-.022*sin(time*2.7)
		if i==1:
			arm=arm*.48-.12+.36*down+.34*bend
			elbow+=.13*bend
		else:
			arm-=.97*reach*(1.-down)+(.25+.31*reach+.10*sin(time*5.))*down
			elbow-=.25*reach+.16*down
		joint("Arm"+suffix,Vector3(arm,.06*side,side*(.056+.11*run+.11*down)))
		joint("Elbow"+suffix,Vector3(elbow,.04*side,0.))
	var neck:=socket("Spine")
	head.position=neck*Vector3(0.,1.49,0.)
	var focus:Vector3=facing-position
	var look:=angle_difference(rotation.y,atan2(focus.x,focus.z))
	var pitch:=atan2(1.51-focus.y,maxf(1.,Vector2(focus.x,focus.z).length()))
	nod=lerpf(nod,clampf(pitch,-.43,.37),rate*.62)
	gaze_yaw=lerp_angle(gaze_yaw,clampf(look,-.48,.48),1.-exp(-dt*6.))
	head.rotation=Vector3(torso*.44+nod+.021*sin(time*2.2),gaze_yaw+twist*.3,.04*sin(time*1.46)+lean*.45)
	var accel:=clampf((speed-previous_speed)/maxf(dt,.001),-7.,7.)
	previous_speed=speed
	swing_rate+=dt*(-27.*swing-4.9*swing_rate+.61*accel+3.1*pace*sin(gait))
	swing=clampf(swing+dt*swing_rate,-.46,.46)
	lamp.position=socket("ElbowR")*Vector3(.392,1.30,.36)
	lamp.rotation=Vector3(swing+.027*sin(time*1.7),0.,clampf(lean*1.47,-.32,.32))
	bell.position=socket("ElbowL")*Vector3(-.392,.981,.36)
	bell.rotation=Vector3(-.34*pace*sin(gait-.38),0.,lean*1.3)
