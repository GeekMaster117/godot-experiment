extends Node3D

@export var world_seed := -1   ## -1 picks a random seed
@export var debug_grid := true
@export var debug_grid_radius := 10
@export var settings := GenerationSettings.new()

var _layout: PlatformLayout
var _factory: PlatformFactory

func _ready() -> void:
	if world_seed == -1:
		world_seed = randi_range(0, 100000)

	var grid := WorldGrid.new(world_seed, settings.cell_size)
	if debug_grid:
		add_child(GridDebug.lines(settings.cell_size, debug_grid_radius, Color.RED))
	_layout = PlatformLayout.new(grid, settings)
	_factory = PlatformFactory.new(grid, settings)
	_factory.gateway_entered.connect(_on_gateway_entered)

	var start := _layout.plan(Vector2i.ZERO, grid.new_id(), Color.ANTIQUE_WHITE)
	var platform := _factory.build(start)
	add_child.call_deferred(platform)

	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player:
		player.position = platform.position + Vector3.UP * (start.size.y / 2.0 + 1.5)

func _on_gateway_entered(platform: PhysicsBody3D, data: PlatformData) -> void:
	var next := _layout.plan(data.exit.cell, data.exit_id, Color.CORNFLOWER_BLUE, data.exit.dir)
	add_child.call_deferred(_factory.build(next))
	PlatformFactory.set_color(platform, Color.ANTIQUE_WHITE)
