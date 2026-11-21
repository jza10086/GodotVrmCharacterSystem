extends Node3D
## Orbit pivot follows the collision body. Only the local viewport owns a camera.
@export var eye_height: float = 1.35
@export var sensitivity: float = 0.003
@onready var arm: SpringArm3D = $SpringArm3D
var target: CharacterBody3D
var yaw: float = 0.0
var pitch: float = -0.26


func _ready() -> void:
	arm.add_excluded_object(target.get_rid())
	_process(0.0)


func _process(_delta: float) -> void:
	global_position = target.global_position + Vector3.UP * eye_height
	rotation = Vector3(pitch, yaw, 0.0)


func orbit(relative: Vector2) -> void:
	yaw -= relative.x * sensitivity
	pitch = clampf(pitch - relative.y * sensitivity, -1.2, 0.35)


func zoom(steps: float) -> void:
	arm.spring_length = clampf(arm.spring_length - steps * 0.5, 2.0, 8.0)
