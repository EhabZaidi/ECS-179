@tool
extends Node3D

func _ready() -> void:
	var model := get_node_or_null("ImportedModel") as Node3D
	if model == null:
		return
	# Reset before measuring, so repeated editor loads do not accumulate scaling.
	model.transform = Transform3D.IDENTITY
	var bounds := AABB()
	var found := false
	for child in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := child as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var local_box := (global_transform.affine_inverse() * mesh_node.global_transform) * mesh_node.get_aabb()
		bounds = bounds.merge(local_box) if found else local_box
		found = true
	if not found or bounds.size.x <= 0.001 or bounds.size.y <= 0.001 or bounds.size.z <= 0.001:
		return
	var target := Vector3(0.85, 0.76, 0.85)
	model.scale = target / bounds.size
	model.position = -Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * model.scale
