class_name GridDebug

# Lines along every cell border within `radius` cells of the origin.
static func lines(cell_size: float, radius: int, color: Color) -> MeshInstance3D:
	var lo := (-radius - 0.5) * cell_size
	var hi := (radius + 0.5) * cell_size
	var points := PackedVector3Array()
	for i in range(-radius, radius + 2):
		var p := (i - 0.5) * cell_size
		points.append_array([Vector3(p, 0, lo), Vector3(p, 0, hi), Vector3(lo, 0, p), Vector3(hi, 0, p)])
	return LineMesh.build(points, color)
