class_name GenerationSettings
extends Resource

@export var cell_size := 16.0
@export var min_platform_side := 3.0
@export var min_edge_distance := 1.0   ## clearance between a platform and its cell border
@export var min_link_distance := 0.0   ## same, on gateway/entry sides; 0 lets platforms touch
@export var max_edge_distance := 2.25  ## gap cap on gateway/entry sides: half the player's jump (~4.6)

@export_range(0.0, 1.0) var moving_chance := 0.2
@export var moving_radius := 2         ## destination within a (2r+1) x (2r+1) square, 2 = 5x5
@export var moving_speed := 4.0
