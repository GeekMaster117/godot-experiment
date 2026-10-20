class_name PlatformFactory

signal gateway_entered(platform: PhysicsBody3D, data: PlatformData)

var _grid: WorldGrid
var _settings: GenerationSettings

func _init(grid: WorldGrid, settings: GenerationSettings) -> void:
	_grid = grid
	_settings = settings

func build(data: PlatformData) -> PhysicsBody3D:
	_grid.reserve(data.cells, data.id)
	if data.has_exit():
		_grid.reserve([data.exit.cell], data.exit_id)

	var body: PhysicsBody3D
	if data.is_moving():
		var mover := MovingPlatform.new()
		var waypoints := PackedVector3Array()
		for cell in data.route:
			waypoints.append(_grid.cell_to_world(cell) + data.offset)
		mover.setup(waypoints, _settings.moving_speed, data.size)
		if data.has_exit():
			mover.trip_finished.connect(_add_gateway.bind(mover, data), CONNECT_ONE_SHOT)
		body = mover
	else:
		body = StaticBody3D.new()
		if data.has_exit():
			_add_gateway(body, data)

	body.position = _grid.cell_to_world(data.cells[0]) + data.offset
	body.add_child(box_collider(data.size))
	body.add_child(_box_mesh(data.size, data.color))
	return body

static func set_color(platform: PhysicsBody3D, color: Color) -> void:
	var mesh := platform.find_children("*", "MeshInstance3D", false, false)[0] as MeshInstance3D
	mesh.get_active_material(0).albedo_color = color

static func box_collider(size: Vector3) -> CollisionShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	return collider

static func _box_mesh(size: Vector3, color: Color) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	return instance

func _add_gateway(platform: PhysicsBody3D, data: PlatformData) -> void:
	var area := Area3D.new()
	area.position = data.gateway_offset
	area.add_child(box_collider(PlatformLayout.GATEWAY_SIZE))
	area.add_child(LineMesh.box_outline(PlatformLayout.GATEWAY_SIZE, Color.YELLOW))
	area.body_entered.connect(_on_gateway_body_entered.bind(area, platform, data))
	platform.add_child(area)

func _on_gateway_body_entered(body: Node3D, area: Area3D, platform: PhysicsBody3D, data: PlatformData) -> void:
	if not body.is_in_group("player"):
		return
	area.set_deferred("monitoring", false)
	area.hide()
	gateway_entered.emit(platform, data)
