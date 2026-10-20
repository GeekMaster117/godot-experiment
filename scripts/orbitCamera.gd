class_name OrbitCamera
extends Camera3D

## Third-person camera orbiting `target`; idle until something sets it.

@export var distance: float = 5.0
@export var height_offset: float = 1.0
@export var mouse_sensitivity: float = 0.003
@export var min_pitch: float = -1.2         # negative = camera above target, looking down
@export var max_pitch: float = 0.4          # positive = camera below target, looking up
@export var follow_stiffness: float = 5.0   # horizontal catch-up; trailing lag ≈ 2 × speed / stiffness
@export var vertical_stiffness: float = 10.0
@export var max_drift: float = 3.0          # furthest the player can slide from screen center

var target: Node3D = null:
	set(value):
		target = value
		if target != null:
			yaw = target.global_rotation.y
			_pivot = _goal()
			_pivot_velocity = Vector3.ZERO

var yaw: float = 0.0
var pitch: float = -0.3
var _pivot := Vector3.ZERO
var _pivot_velocity := Vector3.ZERO


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # moved every frame in _process
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, min_pitch, max_pitch)

	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	if target == null:
		return

	_follow(_goal(), delta)
	var orbit_rotation := Basis.from_euler(Vector3(pitch, yaw, 0.0))
	var offset: Vector3 = orbit_rotation * Vector3(0.0, 0.0, distance)

	global_position = _pivot + offset
	look_at(_pivot)


func _goal() -> Vector3:
	return target.get_global_transform_interpolated().origin + Vector3.UP * height_offset


## Critically damped spring: eases in and out with no overshoot, stable at any delta.
func _follow(goal: Vector3, delta: float) -> void:
	var omega := Vector3(follow_stiffness, vertical_stiffness, follow_stiffness)
	var decay := Vector3(exp(-omega.x * delta), exp(-omega.y * delta), exp(-omega.z * delta))
	var change := _pivot - goal
	var temp := (_pivot_velocity + omega * change) * delta
	_pivot_velocity = (_pivot_velocity - omega * temp) * decay
	_pivot = goal + ((change + temp) * decay).limit_length(max_drift)
