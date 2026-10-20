class_name ActionItem
extends Area3D

## A trigger on a platform. It knows nothing about what it does; whoever creates it connects `triggered`.

signal triggered

const SIZE := Vector3.ONE

var one_shot := false   ## once triggered, it never comes back
var _armed := true
var _spent := false

func _init() -> void:
	add_child(PlatformFactory.box_collider(SIZE))
	add_child(LineMesh.box_outline(SIZE, Color.YELLOW))
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

# Shows the item again. If the player is still inside, it waits until they step out.
func rearm() -> void:
	if _spent:
		return
	show()
	_armed = not get_overlapping_bodies().any(_is_player)

func disable() -> void:
	_armed = false
	hide()

func _on_body_entered(body: Node3D) -> void:
	if _armed and _is_player(body):
		_spent = one_shot
		disable()
		triggered.emit()

func _on_body_exited(body: Node3D) -> void:
	if visible and _is_player(body):
		_armed = true

static func _is_player(body: Node3D) -> bool:
	return body.is_in_group("player")
