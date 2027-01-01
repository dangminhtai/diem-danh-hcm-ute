extends RefCounted

const Surface = preload("res://Shaders/surface.gdshader")
const Face = preload("res://Shaders/face.gdshader")
const Canopy = preload("res://Shaders/leaves.gdshader")
const Glass = preload("res://Shaders/glass.gdshader")
const BOLD = preload("res://Typography/BeVietnamPro-Bold.ttf")
const MEDIUM = preload("res://Typography/BeVietnamPro-Medium.ttf")
const SERIF = preload("res://Typography/Literata[opsz,wght].ttf")
const CONDENSED = preload("res://Typography/Oswald[wght].ttf")
const INKED = preload("res://Typography/VangMat401.ttf")
const HAND = preload("res://Typography/PatrickHand-Regular.ttf")
const TINTS = {
	"ink":"161816","blood":"881e15","ivory":"fff4da","chalk":"c7c8ad",
	"mint":"8dffe3","signal":"ff3524","warm":"ffc590","amber":"ffab5d",
	"moon":"a0caff","sick":"b0e3da","teal":"53ccca","red":"ff3821",
}
const PAINT = {
	"black":"090c10","ink":"111615","rubber":"161817","file":"1d434c","binder":"293539",
	"keyboard":"a39e87","trim":"3c4c43","skirt":"32312b","chrome":"999887","redink":"ad261a","outlet":"969387",
	"paper":"ceccba","chalk":"cfcdb6","sheet":"e0ddc8","oldpaper":"cbbf9c","manila":"998260",
	"mint":"75c5b7","flaked":"796951","linen":"9f9d8b","deadleaf":"624623","blind":"878d7f",
	"leaf1":"2a402c","leaf2":"374832","leaf3":"435638","glass":"182a30","window":"778176",
	"lit":"ffd494","lampwarm":"ffd8a0","lampcold":"c8eeed","lit_red":"ff3322",
	"terminal":"154b43","exitlight":"066355","ghost_eye":"e6e3db","ghost_void":"080406",
	"ghost_mouth":"2b0807","ghost_hair":"120f0e","tooth":"968767","bone":"b8afa0",
	"master_lip":"884c3e","girl_skin":"dfd4ce","girl_lip":"a87c7a","girl_hair":"0c0b0f",
}
const GLOW = {"lit":3.6,"lit_red":3.3,"lampwarm":4.2,"lampcold":4.35,
	"terminal":1.14,"window":1.63,"exitlight":1.81,"ghost_eye":2.15}
# texture family, tint, value, desaturation, puddles, roughness, bump, metallic, repeat, grime
const SCANS = {
	"wall":["plaster","e7e9e0",1.39,.73,0,.96,.53,0,.75,true],
	"paint":["paint","79a39a",1.96,.84,.08,.95,.81,0,1,true],
	"ceiling":["grit","c9cfc6",.91,.92,0,.91,.51,0,.68,false],
	"stucco":["stucco","e6e4df",1.43,.79,0,.91,.48,0,.7,false],
	"tile":["tile","cbd8d4",3.29,.84,.87,.72,.57,.03,1,false],
	"damp":["damp","e0e0ce",1.24,.48,.3,.77,.78,0,1,true],
	"cement":["cement","d5dcd9",1.22,.66,.48,.91,.77,0,1,false],
	"brick":["brick","ead6c2",1.91,.11,.13,.94,1.1,0,1,false],
	"asphalt":["road","a7bbbe",1.24,.61,1.0,.54,.85,.12,1,false],
	"ground":["ground","5b7949",.93,.44,.15,.91,1,0,1,false],
	"bark":["bark","ccbba1",1.4,.4,.23,.93,1.3,0,.72,false],
	"metal":["metal","8c9998",1.37,.67,.04,.73,.68,.54,1,false],
	"rust":["metal","bf8c70",1.28,.38,0,.84,.87,.46,.69,false],
	"iron":["glass","687576",1.15,.67,0,.59,.37,.62,.78,false],
	"locker":["metal","75a791",2.01,.89,0,.71,.78,.35,.61,true],
	"enamel":["glass","abb4af",1.54,.81,0,.75,.52,.31,.79,false],
	"table":["oak","ffe3bd",2.23,.21,.12,.69,.88,0,.91,false],
	"door":["oak","99ad93",1.31,.79,.21,.82,.56,.02,.94,true],
	"wood":["oak","f1c494",1.73,.44,.18,.84,.75,0,.86,false],
	"frame":["oak","996d52",1.49,.58,.03,.73,.57,.05,1,false],
	"edge":["oak","583d34",1.28,.45,.09,.93,.87,0,1,false],
	"board":["glass","486d5d",.85,.92,0,.83,.46,0,.76,false],
	"lift":["glass","9da9a7",1.55,.95,0,.53,.29,.65,.86,false],
	"blind":["fabric","b2aea2",1.94,.89,0,1,.9,0,2,false],
	"fabric":["fabric","323530",.87,.84,0,.9,.92,0,2.7,false],
	"shroud":["fabric","8e8c82",1.32,.91,0,.72,.71,0,3.25,false],
	"plastic":["stucco","cfc9a7",1.12,.77,0,.91,.155,.024,.79,false],
	"flesh":["plaster","a09982",1.21,.66,.11,.78,.35,0,1.05,false],
	"blouse":["glass","d4d4c9",1.04,.72,0,.87,.4,0,1,false],
	"robe_silk":["fabric","ba802d",1.38,.12,.16,.64,.82,0,2.8,false],
	"robe_gilt":["fabric","cfa556",1.45,.15,.08,.38,.65,.42,3.2,false],
	"master_skin":["plaster","be8360",1.15,.24,.12,.72,.28,0,1.1,false],
	"girl_blouse":["fabric","dae2e6",1.38,.35,.32,.62,.58,0,3.2,false],
	"girl_skirt":["fabric","1d242e",.82,.30,.28,.72,.78,0,3.0,false],
	"M_pave":["pave","c2c4bd",1.06,.47,.99,.62,.77,.097,.62,false],
	"M_clay":["pave","c8aa91",1.17,.41,1,.43,.54,.125,.65,false],
	"M_floor":["tile","cecdc8",2.68,.8,.85,.54,.66,0,.83,false],
	"M_field":["ground","375637",1.02,.57,.21,.89,.64,0,1,false],
	"M_lawn":["ground","537948",.97,.58,.21,.89,.64,0,1,false],
	"M_basalt":["cement","626868",1.17,.91,.93,.53,.61,.14,.63,false],
}
const ALIASES = {
	"M_chalk":"stucco","M_cement":"cement","M_road":"asphalt","M_brick":"brick",
	"M_oak":"table","M_lamp":"lit","M_rail":"iron","M_rust":"rust","M_bark":"bark",
	"M_branch":"bark","M_grass":"ground","M_green":"leaf1","M_fern":"leaf1","M_sage":"leaf2",
	"M_spring":"leaf2","M_lime":"leaf3","M_leaf":"leaf3","M_steel":"iron","M_silver":"chrome",
	"M_panel":"enamel","M_snow":"linen","M_linen":"linen","M_ash":"iron","M_paper":"sheet",
}
var cache: Dictionary = {}
var source_maps: Dictionary = {}
var night_out := false

func color(name: String) -> Color:
	return Color(TINTS.get(name,name))

func scan(key: String, suffix: String) -> Texture2D:
	var path := "res://Materials/"+key+"_"+suffix+".jpg"
	if not source_maps.has(path):
		source_maps[path] = load(path)
	return source_maps[path]

func material(raw: String, fallback: Color = Color.WHITE) -> Material:
	var key: String = ALIASES.get(raw,raw)
	if key.begins_with("M_g") and key.length() == 4:
		key = "glass"
	if cache.has(key):
		return cache[key]
	if key=="mask":
		var skin := ShaderMaterial.new()
		skin.shader = Face
		skin.set_shader_parameter("pores",scan("stucco","diff"))
		skin.set_shader_parameter("creases",scan("plaster","nor"))
		cache[key]=skin
		return skin
	if key == "canopy":
		var foliage := ShaderMaterial.new()
		foliage.shader = Canopy
		foliage.set_shader_parameter("leaves_tex",scan("leaves","diff"))
		foliage.set_shader_parameter("normals",scan("leaves","nor_gl"))
		foliage.set_shader_parameter("cutout",scan("leaves","alpha"))
		cache[key] = foliage
		return foliage
	if key == "rainpane":
		var pane := ShaderMaterial.new()
		pane.shader = Glass
		pane.set_shader_parameter("grime",scan("glass","diff"))
		cache[key] = pane
		return pane
	if SCANS.has(key):
		var data: Array = SCANS[key]
		var paint := ShaderMaterial.new()
		paint.shader = Surface
		paint.set_shader_parameter("base_map",scan(data[0],"diff"))
		paint.set_shader_parameter("normal_map_tex",scan(data[0],"nor"))
		paint.set_shader_parameter("orm_map",scan(data[0],"arm"))
		paint.set_shader_parameter("tint",Color(data[1]))
		var keys = ["gain","desat","wetness","rough","bump","steel","tiling"]
		for i in range(keys.size()):
			paint.set_shader_parameter(keys[i],float(data[i+2]))
		paint.set_shader_parameter("age",data[9] and not night_out)
		paint.set_shader_parameter("storm",night_out and float(data[4])>.51)
		cache[key] = paint
		return paint
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(PAINT[key]) if PAINT.has(key) else fallback.lerp(Color(fallback.v,fallback.v,fallback.v),.16).darkened(.19)
	mat.roughness = .39 if key=="girl_skin" else (.44 if key=="girl_lip" else .77)
	if key=="girl_skin":
		mat.metallic_specular = .26
	if key in ["glass","chrome","M_letters","ghost_hair","girl_hair","ghost_mouth","tooth"]:
		mat.metallic = .54 if key in ["chrome","M_letters","glass"] else .05
		mat.roughness = .31 if key=="girl_hair" else (.36 if key!="ghost_hair" else .685)
		if key in ["ghost_hair","girl_hair"]:mat.metallic_specular=.29 if key=="girl_hair" else .148
		if key == "glass":
			mat.metallic = .21
			mat.metallic_specular = .23
	if GLOW.has(key):
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = GLOW[key]
	cache[key] = mat
	return mat

func coat(node: Node) -> void:
	if node is MeshInstance3D:
		var item := node as MeshInstance3D
		if item.mesh:
			for i in range(item.mesh.get_surface_count()):
				var m := item.mesh.surface_get_material(i)
				if m is StandardMaterial3D:
					# Keep the front and back prints baked into Nhân's shirt.
					if m.resource_name=="HCMUTE_Polo" and m.albedo_texture:
						if not cache.has("PoloCloth"):
							var cloth=m.duplicate()
							cloth.albedo_color=Color("c7cbd0")
							cloth.roughness=.85
							cache["PoloCloth"]=cloth
						item.set_surface_override_material(i,cache.PoloCloth)
						continue
					item.set_surface_override_material(i,material(m.resource_name,m.albedo_color))
			if item.name.begins_with("Street") or item.name.begins_with("Pho_"):
				item.visibility_range_end = 85.0
				item.visibility_range_end_margin = 9.0
	for child in node.get_children():
		coat(child)

func sign(parent: Node3D,d: Array) -> Label3D:
	var label := Label3D.new()
	label.text = d[0]
	label.font = SERIF if d[8]=="serif" else BOLD
	if d[5]=="chalk" and "log" not in label.text:
		label.font=HAND
	label.font_size = 72
	label.pixel_size = float(d[4])/72.0
	label.outline_size = 0
	label.modulate = color(d[5])
	label.shaded = not d[9]
	label.double_sided = false
	label.position = Vector3(d[1],d[2],d[3])
	label.rotation = Vector3(d[7],d[6],0)
	if d[5]=="chalk":
		label.rotation.z=-.015 if d[0]=="Machine Learning" else .009
		label.pixel_size*=1.24 if d[0]=="Machine Learning" else 1.13
	label.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	if night_out:label.visibility_range_end=59.
	parent.add_child(label)
	return label
