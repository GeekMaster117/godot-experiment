@tool
extends Node3D

func _ready() -> void:
	var size := _get_parent_size()
	if size == Vector3.ZERO:
		push_warning("%s: parent has no size to match" % name)
		return

	transform = Transform3D.IDENTITY

	var me: Node = self
	if "shape" in me:            # CollisionShape3D
		var box := BoxShape3D.new()
		box.size = size
		me.shape = box
	elif "mesh" in me:           # MeshInstance3D
		var box := BoxMesh.new()
		box.size = size
		me.mesh = box
	else:
		scale = size             # assumes 1x1x1 content

func _get_parent_size() -> Vector3:
	var parent := get_parent()
	if "size" in parent and parent.size is Vector3:  # CSGBox3D
		return parent.size
	if parent is VisualInstance3D:                   # MeshInstance3D, etc.
		return parent.get_aabb().size
	return Vector3.ZERO
