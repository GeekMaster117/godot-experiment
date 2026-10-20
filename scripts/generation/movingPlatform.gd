class_name MovingPlatform
extends AnimatableBody3D

## Shuttles along its waypoints each time the player lands on it while it's idle.

signal trip_finished

const RIDER_ZONE_HEIGHT := 0.5

var _waypoints: PackedVector3Array
var _speed: float
var _tween: Tween

func setup(waypoints: PackedVector3Array, speed: float, size: Vector3) -> void:
	_waypoints = waypoints
	_speed = speed
	var rider_zone := Area3D.new()
	rider_zone.position.y = (size.y + RIDER_ZONE_HEIGHT) / 2.0
	rider_zone.add_child(PlatformFactory.box_collider(Vector3(size.x, RIDER_ZONE_HEIGHT, size.z)))
	rider_zone.body_entered.connect(_on_rider_entered)
	add_child(rider_zone)

func _on_rider_entered(body: Node3D) -> void:
	if not body.is_in_group("player") or (_tween and _tween.is_running()):
		return
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in range(1, _waypoints.size()):
		var step := _waypoints[i - 1].distance_to(_waypoints[i]) / _speed
		_tween.tween_property(self, "position", _waypoints[i], step)
	_tween.finished.connect(_on_trip_done)

func _on_trip_done() -> void:
	_waypoints.reverse()
	trip_finished.emit()
