extends CharacterBody3D

## WASD mover. With follow_camera set, the camera follows this body and input is camera-relative.

@export var follow_camera: Camera3D
@export var move_speed: float = 5.0
@export var turn_speed: float = 10.0
@export var jump_velocity: float = 4.5

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	if follow_camera != null and "target" in follow_camera:
		follow_camera.target = self


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = jump_velocity

	var direction := _get_move_direction(_read_wasd())

	if direction != Vector3.ZERO:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		_face_direction(direction, delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	move_and_slide()


## x = right(+), y = back(+), matching Godot's -Z forward
func _read_wasd() -> Vector2:
	var input := Vector2.ZERO
	input.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	input.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	return input.normalized()


func _get_move_direction(input: Vector2) -> Vector3:
	if input == Vector2.ZERO:
		return Vector3.ZERO

	var forward := Vector3.FORWARD
	var right := Vector3.RIGHT

	if follow_camera != null:
		# Flattened so looking up/down doesn't push into the ground.
		forward = -follow_camera.global_basis.z
		forward.y = 0.0
		forward = forward.normalized()
		right = follow_camera.global_basis.x
		right.y = 0.0
		right = right.normalized()

	return (right * input.x - forward * input.y).normalized()


func _face_direction(direction: Vector3, delta: float) -> void:
	var target_yaw := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, turn_speed * delta)
