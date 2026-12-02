extends CharacterBody3D
## A collision-driven VRM actor. The caller supplies horizontal input in world space.
## Call apply_replica_pose on remote actors with their physics processing disabled.
const VrmCharacter = preload("res://games/assets/TGP_vrm_character_system/vrm_character.gd")
const LOCOMOTION: AnimationLibrary = preload("res://games/assets/TGP_vrm_character_system/animations/locomotion.tres")
signal respawned

@export var run_speed: float = 4.8
@export var sprint_speed: float = 6.2
@export var jump_height: float = 2.2
@export var gravity: float = 32.0
@export var ground_acceleration: float = 36.0
@export var ground_braking: float = 60.0
@export var air_acceleration: float = 22.0
@export var fall_limit: float = -25.0
@onready var character: VrmCharacter = %Character

var spawn_position: Vector3
var paused: bool = false
var move_input: Vector2
var sprinting: bool = false
var jump_buffer: float = 0.0
var coyote_time: float = 0.0
var support_lost: bool = false
var motion_velocity: Vector3


func _ready() -> void:
	spawn_position = global_position
	var result: Error = character.body.add_animation_library(&"locomotion", LOCOMOTION)
	if result != OK:
		push_error("Failed to attach VRM locomotion: %s" % error_string(result))
		set_physics_process(false)


func set_motion_input(world_direction: Vector2, sprint: bool, jump_pressed: bool) -> void:
	move_input = world_direction.limit_length()
	sprinting = sprint
	if jump_pressed:
		jump_buffer = 0.12


func set_paused(value: bool) -> void:
	paused = value
	if paused:
		move_input = Vector2.ZERO
		jump_buffer = 0.0
		velocity = Vector3.ZERO
		motion_velocity = Vector3.ZERO
		_update_motion(Vector3.ZERO, true)


func lose_ground_support() -> void:
	support_lost = true
	coyote_time = 0.0
	jump_buffer = 0.0


func respawn() -> void:
	global_position = spawn_position
	reset_physics_interpolation()
	velocity = Vector3.ZERO
	motion_velocity = Vector3.ZERO
	lose_ground_support()
	respawned.emit()


func _physics_process(delta: float) -> void:
	if paused:
		return
	var grounded: bool = is_on_floor() and not support_lost
	support_lost = false
	var speed: float = sprint_speed if sprinting else run_speed
	var target: Vector2 = move_input * speed
	var horizontal: Vector2 = Vector2(velocity.x, velocity.z)
	var acceleration: float = ground_acceleration if grounded else air_acceleration
	if target.is_zero_approx():
		acceleration = ground_braking if grounded else 0.0
	horizontal = horizontal.move_toward(target, acceleration * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	coyote_time = 0.09 if grounded else maxf(coyote_time - delta, 0.0)
	if jump_buffer > 0.0 and coyote_time > 0.0:
		velocity.y = sqrt(2.0 * gravity * jump_height)
		coyote_time = 0.0
		jump_buffer = 0.0
	jump_buffer = maxf(jump_buffer - delta, 0.0)
	# Midpoint integration preserves the configured jump apex between physics ticks.
	var airborne: bool = not grounded or velocity.y > 0.0
	if airborne:
		velocity.y -= gravity * delta * 0.5
	move_and_slide()
	motion_velocity = get_real_velocity()
	if airborne and not is_on_floor() and not is_on_ceiling():
		velocity.y -= gravity * delta * 0.5
	if not move_input.is_zero_approx():
		var heading: float = atan2(move_input.x, move_input.y)
		character.rotation.y = lerp_angle(character.rotation.y, heading, 1.0 - exp(-16.0 * delta))
	if global_position.y < fall_limit:
		respawn()
		return
	_update_motion(motion_velocity, is_on_floor())


## Smooth ordinary network corrections; large discontinuities are respawns.
func apply_replica_pose(target: Vector3, heading: float, speed: Vector3, grounded: bool, delta: float) -> void:
	var blend: float = 1.0 - exp(-24.0 * delta)
	if position.distance_squared_to(target) > 9.0:
		position = target
		reset_physics_interpolation()
	else:
		position = position.lerp(target, blend)
	character.rotation.y = lerp_angle(character.rotation.y, heading, blend)
	motion_velocity = speed
	_update_motion(speed if not paused else Vector3.ZERO, grounded or paused)


func _update_motion(speed: Vector3, grounded: bool) -> void:
	var motion: StringName = &"locomotion/idle"
	var horizontal_speed: float = Vector2(speed.x, speed.z).length()
	if not grounded:
		motion = &"locomotion/jump" if speed.y > 0.2 else &"locomotion/fall"
	elif horizontal_speed > 0.18:
		motion = &"locomotion/sprint" if horizontal_speed > run_speed + 0.15 else &"locomotion/run"
	if character.body.current_animation != motion:
		character.play_motion(motion, 0.12)
