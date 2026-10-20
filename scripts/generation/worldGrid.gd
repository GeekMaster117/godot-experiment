class_name WorldGrid

const DIRS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]

var world_seed: int
var cell_size: float
var _occupied := {}   # Vector2i -> platform id
var _next_id := 0

func _init(seed_value: int, cell_size_value: float) -> void:
	world_seed = seed_value
	cell_size = cell_size_value

# Cell (x, y) maps to world (x, _, z).
func cell_to_world(cell: Vector2i) -> Vector3:
	return Vector3(cell.x, 0, cell.y) * cell_size

func new_id() -> int:
	_next_id += 1
	return _next_id

func is_free(cell: Vector2i) -> bool:
	return not _occupied.has(cell)

func reserve(cells: Array, id: int) -> void:
	for c in cells:
		_occupied[c] = id

# Free cells next to `around`, excluding `footprint`: [{ "cell", "dir" }]
func free_neighbors(around: Array, footprint: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for c in around:
		for d in DIRS:
			var n: Vector2i = c + d
			if is_free(n) and not footprint.has(n):
				result.append({ "cell": n, "dir": d })
	return result

# Same seed + same cell always gives the same stream, whatever order cells are visited in.
func rng_for(cell: Vector2i) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, cell])
	return rng

# BFS through free cells within `radius` of start, then the shortest path to a random reachable cell.
# Returns start -> destination, or [] when nothing is reachable.
func find_route(start: Vector2i, radius: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var came_from := { start: start }
	var frontier: Array[Vector2i] = [start]
	var i := 0
	while i < frontier.size():
		var c := frontier[i]
		i += 1
		for d in DIRS:
			var n := c + d
			if came_from.has(n) or not is_free(n) or absi(n.x - start.x) > radius or absi(n.y - start.y) > radius:
				continue
			came_from[n] = c
			frontier.append(n)

	var route: Array[Vector2i] = []
	if frontier.size() < 2:
		return route
	var cell := frontier[rng.randi_range(1, frontier.size() - 1)]
	while cell != start:
		route.append(cell)
		cell = came_from[cell]
	route.append(start)
	route.reverse()
	return route
