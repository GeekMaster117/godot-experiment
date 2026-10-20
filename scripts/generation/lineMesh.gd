class_name LineMesh

# Unshaded lines; `points` are consecutive pairs (start, end).
static func build(points: PackedVector3Array, color: Color) -> MeshInstance3D:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	for p in points:
		mesh.surface_add_vertex(p)
	mesh.surface_end()

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mesh.surface_set_material(0, mat)

	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	return instance

static func box_outline(size: Vector3, color: Color) -> MeshInstance3D:
	var h := size / 2.0
	var points := PackedVector3Array()
	for axis: int in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for su in [-1, 1]:
			for sv in [-1, 1]:
				var p := Vector3()
				p[u] = su * h[u]
				p[v] = sv * h[v]
				p[axis] = -h[axis]
				points.append(p)
				p[axis] = h[axis]
				points.append(p)
	return build(points, color)
