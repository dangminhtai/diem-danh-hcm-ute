@tool
extends EditorScenePostImport

# Only the ground surface and the street are global. Mesh vertices have
# site coordinates, so culling uses mesh AABBs and not the node origin.
func _post_import(scene: Node) -> Object:
	for item in scene.get_children():
		if item is MeshInstance3D and item.name not in ["Terrain","Roads","Road","MovingChair"]:
			item.visibility_range_end = 92. if item.get_aabb().size.length()<28. else 158.
			item.visibility_range_end_margin = 8.
	return scene
