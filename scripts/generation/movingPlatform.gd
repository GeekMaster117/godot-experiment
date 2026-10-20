class_name MovingPlatform
extends AnimatableBody3D

## Travels to the other end of its route each time `travel` is called while idle.

signal trip_started
signal trip_finished

var at_destination := false
var _waypoints: PackedVector3Array
var _speed: float
var _tween: Tween

func setup(waypoints: PackedVector3Array, speed: float) -> void:
	_waypoints = waypoints
	_speed = speed

func travel() -> void:
	if _tween and _tween.is_running():
		return
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in range(1, _waypoints.size()):
		var step := _waypoints[i - 1].distance_to(_waypoints[i]) / _speed
		_tween.tween_property(self, "position", _waypoints[i], step)
	_tween.finished.connect(_on_trip_done)
	trip_started.emit()

func _on_trip_done() -> void:
	_waypoints.reverse()
	at_destination = not at_destination
	trip_finished.emit()
