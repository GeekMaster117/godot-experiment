class_name PlatformData
extends RefCounted

var id: int
var cells: Array[Vector2i]   ## every cell reserved by this platform
var route: Array[Vector2i]   ## cells travelled start -> destination; empty for still platforms
var offset: Vector3          ## position inside each cell it occupies
var size: Vector3
var color: Color
var exit: Dictionary         ## { cell, dir } or empty on a dead end
var exit_id: int             ## id claimed for the platform that will spawn on the exit cell
var exit_item_offset: Vector3
var move_item_offset: Vector3

func is_moving() -> bool:
	return not route.is_empty()

func has_exit() -> bool:
	return not exit.is_empty()
