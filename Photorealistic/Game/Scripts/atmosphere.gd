extends Node3D

const SkyProgram = preload("res://Shaders/sky.gdshader")
const RainProgram = preload("res://Shaders/rain.gdshader")
var env: Environment
var moon: DirectionalLight3D
var rain: Array[MultiMeshInstance3D] = []
var outdoor := true
var timer := 0.0
var lightning := 0.0
var next_strike := 8.3
var soft_fx := false
var quality := 1
var exposure := 1.0
signal thunder

func build(is_outside: bool) -> void:
	outdoor = is_outside
	var world_env := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ShaderMaterial.new()
	sky_material.shader = SkyProgram
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9db5cd") if outdoor else Color("a6b5c2")
	env.ambient_light_energy = .255 if outdoor else .157
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.3
	env.fog_enabled = true
	env.fog_light_color = Color("567487") if outdoor else Color("42545b")
	env.fog_light_energy = .42 if outdoor else .25
	env.fog_sky_affect = .72 if outdoor else .36
	env.fog_density = .014 if outdoor else .0097
	env.fog_aerial_perspective = .28
	env.volumetric_fog_density = .023 if outdoor else .019
	env.volumetric_fog_albedo = Color("8ba1a8")
	env.volumetric_fog_length = 54 if outdoor else 26
	env.volumetric_fog_ambient_inject = .25
	env.volumetric_fog_detail_spread = 2.25
	env.volumetric_fog_temporal_reprojection_enabled = true
	env.volumetric_fog_temporal_reprojection_amount = .81
	env.glow_intensity = .81
	env.glow_strength = .92
	env.glow_bloom = .045
	env.glow_hdr_threshold = 1.08
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.ssao_radius = .64
	env.ssao_intensity = 2.66
	env.ssao_power = 1.49
	env.ssao_detail = .75
	env.ssao_light_affect = .61
	env.ssr_max_steps = 52
	env.ssr_fade_in = .12
	env.ssr_fade_out = 2.1
	env.adjustment_enabled = true
	env.adjustment_saturation = .89
	env.adjustment_contrast = 1.034
	world_env.environment = env
	add_child(world_env)
	moon = DirectionalLight3D.new()
	moon.light_color = Color("a0c8f7")
	moon.rotation_degrees = Vector3(-39,-148,0) if outdoor else Vector3(-29,-89,0)
	moon.directional_shadow_max_distance = 55.0 if outdoor else 29.0
	moon.shadow_bias = .045
	moon.shadow_normal_bias = 1.61
	moon.light_angular_distance = .5
	moon.light_volumetric_fog_energy = .37
	add_child(moon)
	if outdoor:
		add_rain(Vector3.ZERO,23,23,3400)
	else:
		for side in [-1,1]:
			add_rain(Vector3(side*16.5,0,0),8.3,44,2650)
	set_quality(quality,exposure)
	tick(0,Vector3.ZERO)

func set_quality(detail: int, brightness: float) -> void:
	quality = detail
	exposure = brightness
	if not env:
		return
	var advanced := RenderingServer.get_current_rendering_method() == "forward_plus"
	env.tonemap_exposure = (1.14 if outdoor else 1.23)*exposure
	env.ssao_enabled = advanced and quality>0
	env.volumetric_fog_enabled = advanced and quality>0
	env.ssr_enabled = advanced and quality>0
	env.glow_enabled = advanced
	env.ssr_max_steps = 38 if quality==1 else 64
	moon.shadow_enabled = outdoor and quality>0
	for drops in rain:
		drops.multimesh.visible_instance_count = int(drops.multimesh.instance_count*[.38,.74,1.][quality])

func add_rain(center: Vector3, width: float, depth: float, count: int) -> void:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(.013,.231)
	var paint := ShaderMaterial.new()
	paint.shader = RainProgram
	paint.set_shader_parameter("courtyard",outdoor)
	mesh.material = paint
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = count
	var gen := RandomNumberGenerator.new()
	gen.seed = 27127
	for i in range(count):
		var p := Vector3(gen.randf_range(-width*.5,width*.5),gen.randf_range(.01,12.),gen.randf_range(-depth*.5,depth*.5))
		multi.set_instance_transform(i,Transform3D(Basis(),p))
	var drops := MultiMeshInstance3D.new()
	drops.multimesh = multi
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drops.position = center
	drops.extra_cull_margin = 16
	add_child(drops)
	rain.append(drops)

# Rasterize the roof footprints once. Both the map and rain use the compiled
# geometry. The outdoor shelters are axis-aligned in the A1 coordinate frame.
func install_roofs(roofs: Array) -> void:
	var mask := Image.create(1152,1152,false,Image.FORMAT_R8)
	mask.fill(Color.BLACK)
	var fixed := [Rect2(-8,20,16,7.5),Rect2(-37,124.75,16,4.5),Rect2(-20,120,4,4),
		Rect2(-172,-14,12,8),Rect2(-6,-47,19,6),Rect2(66,-327,18,12)]
	for points in roofs:
		var bounds := Rect2(points[0][0],points[0][1],0,0)
		for p in points:bounds=bounds.expand(Vector2(p[0],p[1]))
		fixed.append(bounds)
	for area in fixed:
		var origin := Vector2i(((area.position+Vector2(310,380))*2.).floor())
		var size := Vector2i((area.size*2.).ceil())
		mask.fill_rect(Rect2i(origin,size),Color.WHITE)
	var tex := ImageTexture.create_from_image(mask)
	for drops in rain:
		drops.multimesh.mesh.material.set_shader_parameter("roofs",tex)

func tick(dt: float, eye: Vector3) -> void:
	# The shader wraps drops every 23 m. Keep the CPU bounds in the same tile.
	if outdoor and not rain.is_empty():
		rain[0].position = Vector3(snappedf(eye.x,23.),0,snappedf(eye.z,23.))
	timer += dt
	if timer>next_strike:
		next_strike = timer+randf_range(19,42)
		lightning = .6
		thunder.emit()
	lightning = maxf(0,lightning-dt)
	var flash := pow(lightning/.6,3.)*(.18 if soft_fx else 1.)
	moon.light_energy = (.48 if outdoor else .083) + flash*(2.72 if outdoor else .382)
	env.fog_light_energy = (.42 if outdoor else .25)+flash*(.54 if outdoor else .1)
