class_name OrbitCamera
extends Camera3D

## Third-person camera orbiting `target`; idle until something sets it.

@export var distance: float = 5.0
@export var height_offset: float = 1.0
@export var mouse_sensitivity: float = 0.003
@export var min_pitch: float = -1.2         # negative = camera above target, looking down
@export var max_pitch: float = 0.4          # positive = camera below target, looking up

var target: Node3D = null:
	set(value):
		target = value
		if target != null:
			yaw = target.global_rotation.y

var yaw: float = 0.0
var pitch: float = -0.3


func _ready() -> void:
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


func _process(_delta: float) -> void:
	if target == null:
		return

	var pivot: Vector3 = target.global_position + Vector3.UP * height_offset
	var orbit_rotation := Basis.from_euler(Vector3(pitch, yaw, 0.0))
	var offset: Vector3 = orbit_rotation * Vector3(0.0, 0.0, distance)

	global_position = pivot + offset
	look_at(pivot)
