extends Node
# The desk and the close-up use the same geometry and screen. The lock screen
# is rendered once; the independent 3D view updates only during inspection.
const PHONE=preload("res://Models/D104Phone.glb")
const LockScreen=preload("res://Scripts/phone_screen.gd")
const DESK=Vector3(18.669,.851,-307.654)

var model: Node3D
var desk: Node3D
var portrait: SubViewport
var screen: SubViewport
var picture: Texture2D
var active:=false
var callback_active:=false
var dark:=StandardMaterial3D.new()
var display:=StandardMaterial3D.new()

func install(world: Node3D) -> void:
	desk=PHONE.instantiate()
	world.add_child(desk)
	desk.position=DESK
	desk.rotation=Vector3(-PI/2,1.45,0.)
	for child in desk.get_children():child.visibility_range_end=14.
	dark.albedo_color=Color("09121a")
	dark.roughness=.17
	if DisplayServer.get_name()=="headless":return
	screen=SubViewport.new()
	screen.size=Vector2i(730,1520)
	screen.disable_3d=true
	screen.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(screen)
	var ui:=LockScreen.new()
	ui.size=Vector2(730,1520)
	screen.add_child(ui)
	display.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	display.albedo_texture=screen.get_texture()
	display.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	display.cull_mode=BaseMaterial3D.CULL_DISABLED
	desk.get_node("Display").material_override=display
	portrait=SubViewport.new()
	portrait.size=Vector2i(960,1440)
	portrait.own_world_3d=true
	portrait.transparent_bg=true
	portrait.msaa_3d=Viewport.MSAA_2X
	portrait.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(portrait)
	model=PHONE.instantiate()
	portrait.add_child(model)
	model.get_node("Display").material_override=display
	var camera:=Camera3D.new()
	portrait.add_child(camera)
	camera.fov=32.
	camera.position=Vector3(0.,0.,.313)
	camera.near=.018
	camera.far=1.
	camera.current=true
	add_light(Vector3(-.27,-.52,0.),Color("d3edff"),2.2)
	add_light(Vector3(.27,1.29,0.),Color("ebaa71"),3.1)
	add_light(Vector3(-.38,-2.1,0.),Color("86b8cb"),2.9)
	picture=portrait.get_texture()

func add_light(angles: Vector3,color: Color,energy: float) -> void:
	var light:=DirectionalLight3D.new()
	light.light_color=color
	light.light_energy=energy
	light.rotation=angles
	portrait.add_child(light)

func set_callback(enabled:bool,answered:=false,messages:Array=[]) -> void:
	callback_active=enabled
	if not screen:return
	var ui=screen.get_child(0)
	ui.callback=enabled
	ui.answered=answered
	if not messages.is_empty():ui.messages=messages
	ui.queue_redraw()
	screen.render_target_update_mode=SubViewport.UPDATE_ONCE

func set_screen(lit: bool) -> void:
	desk.get_node("Display").material_override=display if lit else dark

func inspect(on: bool,t: float,gentle: bool) -> void:
	if not portrait:return
	if active!=on:
		active=on
		desk.visible=not on
		portrait.render_target_update_mode=SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if not on:return
	var raise:=0. if gentle else 1.-smoothstep(0.,.4,t)
	var motion:=0. if gentle else .016*sin(t*1.43)
	model.position=Vector3(.005*raise,-.019*raise,.001*motion)
	model.rotation=Vector3(.032-.28*raise,.198+.38*raise+motion,-.04-.092*raise+motion*.41)
