extends Control

const Case=preload("res://Scripts/case.gd")
const Type=preload("res://Scripts/finishes.gd")
const PHOTO=preload("res://UI/keepsake.png")
const INK=Color("0c151e")
const TEXT=Color("f6f5ee")
const SOFT=Color("c6d3d4")
const CARD=Color("111c26ec")
const WIDTH=730
var callback:=false
var answered:=false
var messages:Array=[]

func label(s: String,p: Vector2,px: int,color:=TEXT,font: Font=Type.MEDIUM,width: float=-1.) -> void:
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,width,px,color)

func centred(s: String,y: float,px: int,face: Font=Type.MEDIUM) -> void:
	var w:=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var at:=Vector2((WIDTH-w)*.5,y)
	draw_string_outline(face,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,5,Color(INK,.18))
	label(s,at,px,TEXT,face)

func panel(frame: Rect2,color: Color,r: int) -> void:
	var shape:=StyleBoxFlat.new()
	shape.bg_color=color
	shape.set_corner_radius_all(r)
	draw_style_box(shape,frame)

func status():
	label("4G",Vector2(66,66),27,TEXT,Type.BOLD)
	for i in 4:draw_rect(Rect2(536+i*11,62-i*6,7,8+i*6),TEXT)
	draw_rect(Rect2(598,38,51,25),TEXT,false,3.)
	draw_rect(Rect2(653,44,5,12),TEXT)
	draw_rect(Rect2(603,43,18,15),TEXT)
	# A small closed lock. The contact is only identified by the nickname.
	draw_arc(Vector2(365,146),14,PI,TAU,18,TEXT,6.,true)
	panel(Rect2(343,144,44,32),TEXT,6)
	draw_circle(Vector2(365,157),4,INK)
	draw_line(Vector2(365,159),Vector2(365,166),INK,4.)

func _draw():
	# The umbrella on the pinboard appears a second time on the lock screen.
	draw_rect(Rect2(0,0,730,1520),Color("202a31"))
	draw_texture_rect(PHOTO,Rect2(-95,6,920,920),false)
	draw_rect(Rect2(0,0,730,927),Color("0d172043"))
	for i in 84:
		draw_rect(Rect2(0,i*5,730,5),Color(INK,lerpf(.63,.0,i/83.)))
	for i in 82:
		draw_rect(Rect2(0,589+i*5,730,5),Color("202a31",smoothstep(0.,.83,i/82.)))
	status()
	centred("21:59" if callback else "22:00",345,157)
	centred("Cuộc gọi đi  ·  D1-104" if callback else "Ngày 1 tháng 4",399,36)
	if callback:
		panel(Rect2(24,438,682,108),Color("102521ef"),39)
		draw_circle(Vector2(82,492),12.,Color("91d4be"))
		label("Đã ngắt máy" if answered else "Đang ghi âm",Vector2(118,507),37,TEXT,Type.BOLD)
		for i in 37:
			var hh:=4. if answered else 6.+22.*absf(sin(i*9.28)*cos(i*.28))
			draw_line(Vector2(401+i*7,492-hh),Vector2(401+i*7,492+hh),Color("95d0bc"),3.)
	panel(Rect2(24,580,682,177),CARD,43)
	draw_circle(Vector2(92,645),37.,Color("c04d47"))
	var a:=Vector2(92,646)
	draw_arc(a+Vector2(21,-22),39.,1.74,2.96,24,TEXT,12.,true)
	for pt in [a+Vector2(-16,-15),a+Vector2(14,15)]:
		draw_circle(pt,10.,TEXT)
	label("Điện thoại",Vector2(152,646),32,SOFT)
	label("14 cuộc gọi nhỡ",Vector2(151,708),46,TEXT,Type.BOLD)
	panel(Rect2(24,774,682,629),CARD,43)
	draw_circle(Vector2(91,849),37.,Color("3679f1"))
	draw_colored_polygon(PackedVector2Array([Vector2(66,857),Vector2(87,837),Vector2(97,846),
			Vector2(116,838),Vector2(96,861),Vector2(84,851)]),TEXT)
	label("Messenger",Vector2(151,835),30,SOFT)
	label("Kẻ phiền phức",Vector2(150,891),45,TEXT,Type.BOLD)
	draw_line(Vector2(66,928),Vector2(658,928),Color(SOFT,.28),2.)
	var y:=990.
	for message in (messages if callback else Case.MESSAGES):
		var height:=Type.MEDIUM.get_multiline_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,610.,35).y
		draw_multiline_string(Type.MEDIUM,Vector2(66,y),message,HORIZONTAL_ALIGNMENT_LEFT,610.,35,-1,TEXT)
		y+=height+17.
	panel(Rect2(246,1462,238,10),TEXT,5)
