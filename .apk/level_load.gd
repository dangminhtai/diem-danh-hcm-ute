extends RefCounted

# Hold PackedScenes until all instances are built. Otherwise the last reference
# to the tree scene can vanish between two consecutive trees in the same yard.
var scenes := {}
var step := 0
var message := ""
var started := 0
var error := ""
var tree: SceneTree
const TOTAL := 6

func begin(scene_tree: SceneTree) -> void:
	tree = scene_tree
	started = Time.get_ticks_msec()
	error = ""
	scenes.clear()

func elapsed() -> int:
	return Time.get_ticks_msec() - started

func phase(number: int, label: String) -> void:
	step = number
	message = label
	print("DD_LOAD ", elapsed(), " ms ", number, "/", TOTAL, " ", label)
	await tree.process_frame

func prepare(data: Dictionary, level: String, dressing: Dictionary) -> bool:
	var paths := ["res://Models/" + level + ".glb", "res://Models/Caller.glb"]
	if level == "Campus":
		paths.append("res://Models/Grounds.glb")
		for key in ["wheelchair", "bag"]:
			var id: String = dressing[key][0]
			paths.append("res://Props/" + id + "/" + id + ".gltf")
	for item in data.prop:
		var key: String = item[0]
		var path := ""
		if key == "tree":
			path = "res://Models/RainTree.glb"
		elif dressing.has(key):
			var id: String = dressing[key][0]
			path = "res://Props/" + id + "/" + id + ".gltf"
		if path != "" and not paths.has(path):
			paths.append(path)
	await phase(2, "Nạp mô hình")
	for path in paths:
		if ResourceLoader.load_threaded_request(path, "PackedScene") != OK:
			error = path.get_file()
			return false
	for path in paths:
		message = "Nạp mô hình  ·  %d / %d" % [scenes.size() + 1, paths.size()]
		var status := ResourceLoader.load_threaded_get_status(path)
		while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await tree.process_frame
			status = ResourceLoader.load_threaded_get_status(path)
		if status != ResourceLoader.THREAD_LOAD_LOADED:
			error = path.get_file()
			return false
		scenes[path] = ResourceLoader.load_threaded_get(path)
		print("DD_ASSET ", elapsed(), " ms ", path.get_file())
		if not scenes[path] is PackedScene:
			error = path.get_file()
			return false
	return true
