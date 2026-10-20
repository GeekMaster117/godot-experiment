class_name PlatformFactory

signal next_requested(platform: PhysicsBody3D, data: PlatformData)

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
		body = _build_mover(data)
	else:
		body = StaticBody3D.new()
		if data.has_exit():
			_add_exit_item(body, data)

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

# The move item starts each trip and comes back after it.
# The exit item only works while the platform is parked at its destination, next to the exit.
func _build_mover(data: PlatformData) -> MovingPlatform:
	var mover := MovingPlatform.new()
	var waypoints := PackedVector3Array()
	for cell in data.route:
		waypoints.append(_grid.cell_to_world(cell) + data.offset)
	mover.setup(waypoints, _settings.moving_speed)

	var move := _add_item(mover, data.move_item_offset)
	move.triggered.connect(mover.travel)
	mover.trip_finished.connect(move.rearm)
	if data.has_exit():
		var exit := _add_exit_item(mover, data)
		exit.disable()
		mover.trip_started.connect(exit.disable)
		mover.trip_finished.connect(func() -> void:
			if mover.at_destination:
				exit.rearm())
	return mover

func _add_exit_item(platform: PhysicsBody3D, data: PlatformData) -> ActionItem:
	var item := _add_item(platform, data.exit_item_offset)
	item.one_shot = true
	item.triggered.connect(func() -> void: next_requested.emit(platform, data))
	return item

static func _add_item(platform: PhysicsBody3D, offset: Vector3) -> ActionItem:
	var item := ActionItem.new()
	item.position = offset
	platform.add_child(item)
	return item
