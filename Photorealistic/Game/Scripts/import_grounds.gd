@tool
extends EditorScenePostImport
# The original diorama shares the night scene's coordinate system. Keep only
# the missing pieces and release the embedded daylight texture maps on import.
func _post_import(scene: Node) -> Object:
	if scene.has_node("Road"):
		strip_old_fences(scene.get_node("Road"))
		return scene
	for item in scene.get_children():
		if not item is MeshInstance3D:
			continue
		var key: String = item.name
		if key.length()>4 and key.right(3).is_valid_int() and key[-4]=="_":
			key = key.left(-4)
		item.set_meta("master",key)
		if not needed(key,item.position):
			item.free()
			continue
		# These three facades intersect the southern fence in the diorama.
		if key in ["E10","E11","E15"]:
			item.position.z -= 5.0
		for i in item.mesh.get_surface_count():
			var m = item.mesh.surface_get_material(i)
			if m is StandardMaterial3D:
				m.albedo_texture = null
				m.normal_texture = null
		item.visibility_range_end = 65. if item.get_aabb().size.length()<16. else 148.
		item.visibility_range_end_margin = 5.
		if key.begins_with("Site_"):
			item.visibility_range_end = 0.
	return scene

func needed(key: String,p: Vector3) -> bool:
	if key in ["Gate_Main_01","Gate_Belt","A1_ThapTrungTam","A2_CanhGiangDuong",
			"A4_CanhGiangDuong","Site_QuangTruong60","Site_VoVanNgan","TramXeBuyt","XeBuyt"]:
		return false
	if p.z>116 or (key=="TramBaoVe" and p.x> -30 and p.x<0):
		return false
	if key=="BienChiDuong" and p.z>90:
		return false
	if key.begins_with("CayTanRong"):
		return not (-51<p.x and p.x<36 and 28<p.z and p.z<113)
	if key in ["DenVuon","DenDuong_Co","CauVua","GheDa","ThungRac","BanInox"] or key.begins_with("CoSan") or key.begins_with("XeMay"):
		return not (-72<p.x and p.x<54 and p.z>18)
	return true

# Campus.glb v1 batches the temporary roadworks and the street barricades
# into a single mesh. Keep the latter. The current compiler omits roadworks.
func strip_old_fences(road: MeshInstance3D) -> void:
	var replacement := ArrayMesh.new()
	for i in road.mesh.get_surface_count():
		var mat := road.mesh.surface_get_material(i)
		if mat.resource_name in ["asphalt","cement","brick","metal"]:
			continue
		var arrays := road.mesh.surface_get_arrays(i)
		if mat.resource_name in ["iron","rust"]:
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var street := PackedInt32Array()
			for j in range(0,indices.size(),3):
				if points[indices[j]].z>116.:
					street.append_array(indices.slice(j,j+3))
			if street.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = street
		replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		replacement.surface_set_material(replacement.get_surface_count()-1,mat)
	road.mesh = replacement
