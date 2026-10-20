class_name PlatformLayout

var _grid: WorldGrid
var _settings: GenerationSettings

func _init(grid: WorldGrid, settings: GenerationSettings) -> void:
	_grid = grid
	_settings = settings

# All random choices come from the cell's rng, so the same seed always plans the same platform.
# `entry_dir` is the direction the player travelled to get here (ZERO for the first platform).
func plan(cell: Vector2i, id: int, color: Color, entry_dir := Vector2i.ZERO) -> PlatformData:
	var rng := _grid.rng_for(cell)
	var data := PlatformData.new()
	data.id = id
	data.color = color
	data.cells.append(cell)
	if rng.randf() < _settings.moving_chance:
		data.route = _grid.find_route(cell, _settings.moving_radius, rng)
		if data.is_moving():
			data.cells = data.route

	var exits := _grid.free_neighbors([data.cells.back()], data.cells)
	if not exits.is_empty():
		data.exit = exits[rng.randi_range(0, exits.size() - 1)]
		data.exit_id = _grid.new_id()

	var pinned: Array[Vector2i] = []
	if data.has_exit():
		pinned.append(data.exit.dir)
	if entry_dir != Vector2i.ZERO:
		pinned.append(-entry_dir)
	var fit_x := _fit_axis(rng, pinned.has(Vector2i.RIGHT), pinned.has(Vector2i.LEFT))
	var fit_z := _fit_axis(rng, pinned.has(Vector2i.DOWN), pinned.has(Vector2i.UP))

	data.size = Vector3(fit_x.x, 1, fit_z.x)
	data.offset = Vector3(fit_x.y, rng.randf_range(-0.6, 0.6), fit_z.y)
	if data.has_exit():
		data.exit_item_offset = _edge_spot(data.size, data.exit.dir, rng)
	if data.is_moving():
		data.move_item_offset = _edge_spot(data.size, _move_item_side(data, entry_dir), rng)
	return data

# Side length and centre offset along one axis. Pinned sides (exit/entry) stay
# within max_edge_distance of the border. Returns Vector2(size, offset).
func _fit_axis(rng: RandomNumberGenerator, pin_pos: bool, pin_neg: bool) -> Vector2:
	var s := _settings
	var half := s.cell_size / 2.0
	var min_pos := s.min_link_distance if pin_pos else s.min_edge_distance
	var min_neg := s.min_link_distance if pin_neg else s.min_edge_distance
	var max_side := s.cell_size - min_pos - min_neg
	var min_side := minf(s.min_platform_side, max_side)
	if pin_pos and pin_neg:
		min_side = minf(maxf(min_side, s.cell_size - 2.0 * s.max_edge_distance), max_side)

	var size := rng.randf_range(min_side, max_side)
	var h := size / 2.0
	var lo := -(half - min_neg - h)
	var hi := half - min_pos - h
	var reach := half - h - s.max_edge_distance
	if pin_pos:
		lo = maxf(lo, reach)
	if pin_neg:
		hi = minf(hi, -reach)
	if lo > hi:
		lo = (lo + hi) / 2.0
		hi = lo

	# Skew toward a single pinned border: short walks are common, full jumps rarer.
	var t := rng.randf()
	if pin_pos and not pin_neg:
		t = 1.0 - t * t
	elif pin_neg and not pin_pos:
		t = t * t
	return Vector2(size, lerpf(lo, hi, t))

# Faces the first route step so it looks like an exit. If the exit item already uses that side,
# turn 90 degrees, away from the side the player arrives on.
func _move_item_side(data: PlatformData, entry_dir: Vector2i) -> Vector2i:
	var side := data.route[1] - data.route[0]
	if data.has_exit() and side == data.exit.dir:
		side = Vector2i(-side.y, side.x)
		if side == -entry_dir:
			side = -side
	return side

# Random spot for an action item on the platform edge facing `dir`.
func _edge_spot(platform_size: Vector3, dir: Vector2i, rng: RandomNumberGenerator) -> Vector3:
	var room := (platform_size - ActionItem.SIZE) / 2.0
	var normal := Vector3(dir.x, 0, dir.y)
	var tangent := Vector3.UP.cross(normal)
	var slide_limit := maxf(tangent.abs().dot(room), 0.0)
	return normal * normal.abs().dot(room) \
		+ tangent * rng.randf_range(-slide_limit, slide_limit) \
		+ Vector3.UP * (platform_size.y + ActionItem.SIZE.y) / 2.0
